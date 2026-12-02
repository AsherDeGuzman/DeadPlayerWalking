extends Area2D
class_name SoulPickup

signal collected(amount: int, pickup_position: Vector2)

const SOUL_DROP_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Soul Currency/Soul — Drop Animation Sheet.png")
const SOUL_IDLE_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Soul Currency/Soul — Idle Loop Sheet.png")
const SOUL_PICKUP_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Soul Currency/Soul — Pickup Animation Sheet.png")
const SOUL_FRAME_SIZE := Vector2(128.0, 128.0)
const BASE_ART_SCALE := Vector2(0.46, 0.46)
const PICKUP_VFX_SCALE := Vector2(0.76, 0.76)
const MAGNET_RADIUS := 152.0
const COLLECT_DISTANCE := 30.0
const DROP_SETTLE_DELAY := 0.34

static var _shared_frames: SpriteFrames

var soul_value: int = 1
var target_player: RunnerController

var _art: AnimatedSprite2D
var _collision: CollisionShape2D
var _is_collected := false
var _age := 0.0
var _drop_velocity := Vector2.ZERO
var _magnet_speed := 0.0
var _force_magnet := false


func force_magnetize() -> void:
	_force_magnet = true


func _ready() -> void:
	_art = $Art as AnimatedSprite2D
	_collision = $CollisionShape2D as CollisionShape2D
	if _art != null:
		_art.sprite_frames = _get_sprite_frames()
		_art.scale = BASE_ART_SCALE
		_art.animation_finished.connect(_on_art_animation_finished)
		_art.play("drop")
	body_entered.connect(_on_body_entered)
	queue_redraw()


func launch_drop(origin: Vector2, scatter_velocity: Vector2, amount: int, player_ref: RunnerController) -> void:
	position = origin
	soul_value = maxi(1, amount)
	target_player = player_ref
	_age = 0.0
	_is_collected = false
	_drop_velocity = scatter_velocity
	_magnet_speed = 0.0
	if _art != null:
		_art.position = Vector2(0.0, -10.0)
		_art.scale = BASE_ART_SCALE
		_art.modulate = Color.WHITE
		_art.frame = 0
		_art.play("drop")
	queue_redraw()


func _on_art_animation_finished() -> void:
	if _art == null:
		return
	if _art.animation == "drop" and not _is_collected:
		_art.play("idle")
	elif _art.animation == "pickup":
		queue_free()


func _physics_process(delta: float) -> void:
	if _is_collected:
		if is_instance_valid(target_player):
			global_position = global_position.lerp(target_player.global_position + Vector2(0.0, -28.0), minf(1.0, delta * 18.0))
		return
	_age += delta

	# Smoothly ease horizontal scatter drift during soul release
	if _drop_velocity.length_squared() > 4.0:
		position += _drop_velocity * delta
		_drop_velocity = _drop_velocity.move_toward(Vector2.ZERO, 220.0 * delta)
		var parent_room := get_parent().get_parent() as DungeonRoom if get_parent() != null else null
		if parent_room != null:
			position = parent_room.clamp_point_to_playable_area(position, 34.0)

	# Magnetic glide toward nearby player after drop release settles (or room-wide once room is cleared)
	if (_age >= DROP_SETTLE_DELAY or _force_magnet) and is_instance_valid(target_player) and target_player.is_alive:
		var to_player := target_player.global_position - global_position
		var dist := to_player.length()
		if dist <= COLLECT_DISTANCE:
			_collect(target_player)
			return
		if _force_magnet or dist <= MAGNET_RADIUS:
			var max_pull := 940.0 if _force_magnet else 720.0
			_magnet_speed = minf(max_pull, maxf(300.0 if _force_magnet else 240.0, _magnet_speed + 1500.0 * delta))
			global_position += to_player.normalized() * _magnet_speed * delta

	if _art != null and _art.animation == "idle":
		_art.position.y = -12.0 + sin(_age * 4.6) * 3.0
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _is_collected:
		return
	var player := body as RunnerController
	if player != null and player.is_alive:
		_collect(player)


func _collect(player: RunnerController) -> void:
	if _is_collected:
		return
	_is_collected = true
	if _collision != null:
		_collision.set_deferred("disabled", true)
	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	if audio_manager != null:
		audio_manager.play_sfx("soul_pickup")
	var label_text := "+%d SOUL" % soul_value if soul_value == 1 else "+%d SOULS" % soul_value
	player.play_pickup_animation(&"soul", label_text)
	collected.emit(soul_value, global_position)

	# Play the dedicated 8-frame spiraling soul absorption VFX over the player before freeing
	if _art != null:
		global_position = player.global_position + Vector2(0.0, -28.0)
		_art.position = Vector2.ZERO
		_art.scale = PICKUP_VFX_SCALE
		_art.z_index = 6
		_art.frame = 0
		_art.play("pickup")
	else:
		queue_free()
	queue_redraw()


func _draw() -> void:
	if _is_collected:
		return
	draw_circle(Vector2(0.0, 8.0), 11.0, Color(0.02, 0.04, 0.09, 0.42))
	var glow_alpha := 0.22 + (sin(_age * 5.2) * 0.5 + 0.5) * 0.16
	draw_circle(Vector2(0.0, -10.0), 22.0, Color(0.45, 0.78, 1.0, glow_alpha))


static func _get_sprite_frames() -> SpriteFrames:
	if _shared_frames != null:
		return _shared_frames
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var specs := [
		{"name": "drop", "sheet": SOUL_DROP_SHEET, "fps": 14.0, "loop": false},
		{"name": "idle", "sheet": SOUL_IDLE_SHEET, "fps": 10.0, "loop": true},
		{"name": "pickup", "sheet": SOUL_PICKUP_SHEET, "fps": 18.0, "loop": false},
	]
	for spec in specs:
		var anim_name := str(spec["name"])
		var sheet := spec["sheet"] as Texture2D
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(spec["fps"]))
		frames.set_animation_loop(anim_name, bool(spec["loop"]))
		for i in range(8):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(Vector2(float(i) * SOUL_FRAME_SIZE.x, 0.0), SOUL_FRAME_SIZE)
			frames.add_frame(anim_name, atlas)
	_shared_frames = frames
	return _shared_frames
