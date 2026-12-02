extends Area2D
class_name GoldScrapPickup

signal collected(amount: int, pickup_position: Vector2)

const SCRAP_ANIMATION_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 56 — Gold scrap animation.png")
const SCRAP_FRAME_SIZE := Vector2(192.0, 192.0)
const BASE_ART_SCALE := Vector2(0.21, 0.21)
const MAGNET_RADIUS := 128.0
const COLLECT_DISTANCE := 28.0
const DROP_SETTLE_DELAY := 0.24

static var _shared_frames: SpriteFrames

var scrap_value: int = 5
var target_player: RunnerController

var _art: AnimatedSprite2D
var _collision: CollisionShape2D
var _is_collected := false
var _age := 0.0
var _drop_height := 0.0
var _drop_velocity_z := 0.0
var _drop_horizontal_velocity := Vector2.ZERO
var _bounces_remaining := 2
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
		_art.play("gleam")
	body_entered.connect(_on_body_entered)
	queue_redraw()


func launch_drop(origin: Vector2, scatter_velocity: Vector2, amount: int, player_ref: RunnerController) -> void:
	position = origin
	scrap_value = maxi(1, amount)
	target_player = player_ref
	_age = 0.0
	_is_collected = false
	_drop_height = 8.0
	_drop_velocity_z = 210.0
	_drop_horizontal_velocity = scatter_velocity
	_bounces_remaining = 2
	_magnet_speed = 0.0
	if _art != null:
		_art.position = Vector2(0.0, -_drop_height)
		_art.scale = BASE_ART_SCALE * 0.45
		var pop := create_tween()
		pop.tween_property(_art, "scale", BASE_ART_SCALE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _is_collected:
		return
	_age += delta

	# Parabolic bounce physics on drop
	if _drop_height > 0.0 or _drop_velocity_z > 0.0:
		_drop_velocity_z -= 720.0 * delta
		_drop_height += _drop_velocity_z * delta
		position += _drop_horizontal_velocity * delta
		var parent_room := get_parent().get_parent() as DungeonRoom if get_parent() != null else null
		if parent_room != null:
			position = parent_room.clamp_point_to_playable_area(position, 34.0)
		else:
			position.x = clampf(position.x, 56.0, DungeonRoom.ROOM_SIZE.x - 56.0)
			position.y = clampf(position.y, 118.0, DungeonRoom.ROOM_SIZE.y - 56.0)
		if _drop_height <= 0.0:
			_drop_height = 0.0
			if _bounces_remaining > 0 and absf(_drop_velocity_z) > 65.0:
				_bounces_remaining -= 1
				_drop_velocity_z = absf(_drop_velocity_z) * 0.44
				_drop_horizontal_velocity *= 0.45
				if _art != null:
					_art.scale = Vector2(BASE_ART_SCALE.x * 1.22, BASE_ART_SCALE.y * 0.78)
					var squash := create_tween()
					squash.tween_property(_art, "scale", BASE_ART_SCALE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			else:
				_drop_velocity_z = 0.0
				_drop_horizontal_velocity = Vector2.ZERO

	# Magnetic pull toward nearby player after drop pop settles (or room-wide once room is cleared)
	if (_age >= DROP_SETTLE_DELAY or _force_magnet) and is_instance_valid(target_player) and target_player.is_alive:
		var to_player := target_player.global_position - global_position
		var dist := to_player.length()
		if dist <= COLLECT_DISTANCE:
			_collect(target_player)
			return
		if _force_magnet or dist <= MAGNET_RADIUS:
			var max_pull := 920.0 if _force_magnet else 680.0
			_magnet_speed = minf(max_pull, maxf(300.0 if _force_magnet else 240.0, _magnet_speed + 1450.0 * delta))
			global_position += to_player.normalized() * _magnet_speed * delta
			_drop_height = lerpf(_drop_height, 14.0, minf(1.0, delta * 10.0))

	if _art != null:
		var idle_hover := sin(_age * 5.2) * 2.5 if _drop_height <= 0.5 else 0.0
		_art.position.y = -_drop_height - 4.0 + idle_hover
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
		audio_manager.play_sfx("scrap_pickup")
	player.play_pickup_animation(&"scrap", "+%d SCRAP" % scrap_value)
	collected.emit(scrap_value, global_position)

	# Quick zip-and-pop fade into player before freeing
	if _art != null:
		var collect_tween := create_tween()
		collect_tween.set_parallel(true)
		collect_tween.tween_property(self, "global_position", player.global_position + Vector2(0.0, -24.0), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		collect_tween.tween_property(_art, "scale", BASE_ART_SCALE * 1.45, 0.14)
		collect_tween.tween_property(_art, "modulate:a", 0.0, 0.14)
		collect_tween.chain().tween_callback(queue_free)
	else:
		queue_free()


func _draw() -> void:
	if _is_collected:
		return
	var shadow_scale := clampf(1.0 - _drop_height / 110.0, 0.45, 1.0)
	draw_circle(Vector2(0.0, 7.0), 11.0 * shadow_scale, Color(0.01, 0.008, 0.015, 0.46))
	var glow_alpha := 0.18 + (sin(_age * 6.0) * 0.5 + 0.5) * 0.16
	draw_circle(Vector2(0.0, -_drop_height - 4.0), 16.0, Color(1.0, 0.80, 0.30, glow_alpha))


static func _get_sprite_frames() -> SpriteFrames:
	if _shared_frames != null:
		return _shared_frames
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("gleam")
	frames.set_animation_speed("gleam", 10.0)
	frames.set_animation_loop("gleam", true)
	for frame_index in 6:
		var frame := AtlasTexture.new()
		frame.atlas = SCRAP_ANIMATION_SHEET
		frame.region = Rect2(
			Vector2(float(frame_index) * SCRAP_FRAME_SIZE.x, 0.0),
			SCRAP_FRAME_SIZE
		)
		frames.add_frame("gleam", frame)
	_shared_frames = frames
	return _shared_frames
