extends Area2D
class_name RewardChest

signal chest_spawned
signal chest_opened(chest_position: Vector2, collector: RunnerController)

const CHEST_ANIMATION_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 54 — Dungeon chest animation.png")
const CHEST_FRAME_SIZE := Vector2(256.0, 256.0)
const BASE_ART_SCALE := Vector2(0.27, 0.27)

var _art: AnimatedSprite2D
var _collision: CollisionShape2D
var _prompt_label: Label
var _is_spawned := false
var _is_opened := false
var _is_spawning := false
var _idle_time := 0.0
var _aura_alpha := 0.0
var _spawn_ring_radius := 0.0
var _spawn_ring_alpha := 0.0
var _spawn_tween: Tween
var _open_tween: Tween
var _ring_tween: Tween


func _ready() -> void:
	_art = $Art as AnimatedSprite2D
	_collision = $CollisionShape2D as CollisionShape2D
	_prompt_label = get_node_or_null("PromptLabel") as Label
	if _art != null:
		_art.sprite_frames = _build_sprite_frames()
		_art.animation = "closed"
		_art.frame = 0
		_art.scale = BASE_ART_SCALE
	if _prompt_label != null:
		_prompt_label.visible = false
	body_entered.connect(_on_body_entered)
	reset_hidden()


func reset_hidden() -> void:
	_kill_tweens()
	_is_spawned = false
	_is_opened = false
	_is_spawning = false
	_idle_time = 0.0
	_aura_alpha = 0.0
	_spawn_ring_alpha = 0.0
	visible = false
	if _collision != null:
		_collision.set_deferred("disabled", true)
	if _art != null:
		_art.stop()
		_art.animation = "closed"
		_art.frame = 0
		_art.position = Vector2.ZERO
		_art.scale = BASE_ART_SCALE
		_art.modulate = Color.WHITE
	if _prompt_label != null:
		_prompt_label.visible = false
	queue_redraw()


func is_spawned() -> bool:
	return _is_spawned


func is_opened() -> bool:
	return _is_opened


func spawn_at(local_pos: Vector2) -> void:
	if _is_spawned:
		return
	_kill_tweens()
	position = local_pos
	visible = true
	_is_spawned = true
	_is_opened = false
	_is_spawning = true
	_idle_time = 0.0
	_aura_alpha = 0.85
	_spawn_ring_radius = 12.0
	_spawn_ring_alpha = 0.95

	if _art != null:
		_art.animation = "closed"
		_art.frame = 0
		_art.position = Vector2(0.0, -34.0)
		_art.scale = Vector2(BASE_ART_SCALE.x * 0.18, BASE_ART_SCALE.y * 0.12)
		_art.modulate = Color("fff0c4")
	if _collision != null:
		_collision.set_deferred("disabled", false)
	if _prompt_label != null:
		_prompt_label.visible = false

	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	if audio_manager != null:
		audio_manager.play_sfx("chest_spawn")

	# Expanding summoning ring pulse
	_ring_tween = create_tween()
	_ring_tween.set_parallel(true)
	_ring_tween.tween_property(self, "_spawn_ring_radius", 72.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_ring_tween.tween_property(self, "_spawn_ring_alpha", 0.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Pop-up drop-in with elastic squash-and-stretch landing
	if _art != null:
		_spawn_tween = create_tween()
		_spawn_tween.tween_property(_art, "scale", Vector2(BASE_ART_SCALE.x * 0.85, BASE_ART_SCALE.y * 1.18), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_spawn_tween.parallel().tween_property(_art, "position:y", -44.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_spawn_tween.tween_property(_art, "position:y", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_spawn_tween.parallel().tween_property(_art, "scale", Vector2(BASE_ART_SCALE.x * 1.24, BASE_ART_SCALE.y * 0.78), 0.14)
		_spawn_tween.parallel().tween_property(_art, "modulate", Color.WHITE, 0.16)
		_spawn_tween.tween_property(_art, "scale", Vector2(BASE_ART_SCALE.x * 0.94, BASE_ART_SCALE.y * 1.08), 0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_spawn_tween.tween_property(_art, "scale", BASE_ART_SCALE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_spawn_tween.tween_callback(_on_spawn_animation_finished)
	else:
		_on_spawn_animation_finished()

	chest_spawned.emit()
	queue_redraw()


func _on_spawn_animation_finished() -> void:
	_is_spawning = false
	if _prompt_label != null and not _is_opened:
		_prompt_label.visible = true
	queue_redraw()


func open(collector: RunnerController) -> bool:
	if not _is_spawned or _is_opened or collector == null or not collector.is_alive:
		return false
	_is_opened = true
	_is_spawning = false
	if _spawn_tween != null and _spawn_tween.is_running():
		_spawn_tween.kill()
	if _collision != null:
		_collision.set_deferred("disabled", true)
	if _prompt_label != null:
		_prompt_label.visible = false

	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	if audio_manager != null:
		audio_manager.play_sfx("chest_open")

	_spawn_ring_radius = 16.0
	_spawn_ring_alpha = 0.95
	if _ring_tween != null and _ring_tween.is_running():
		_ring_tween.kill()
	_ring_tween = create_tween()
	_ring_tween.set_parallel(true)
	_ring_tween.tween_property(self, "_spawn_ring_radius", 88.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_ring_tween.tween_property(self, "_spawn_ring_alpha", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	if _art != null:
		_art.position = Vector2.ZERO
		_art.scale = Vector2(BASE_ART_SCALE.x * 1.18, BASE_ART_SCALE.y * 0.84)
		_art.modulate = Color("fff2c2")
		_art.play("open")
		_open_tween = create_tween()
		_open_tween.set_parallel(true)
		_open_tween.tween_property(_art, "scale", BASE_ART_SCALE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_open_tween.tween_property(_art, "modulate", Color.WHITE, 0.34)
		_open_tween.tween_property(self, "_aura_alpha", 0.18, 0.55)

	chest_opened.emit(position, collector)
	queue_redraw()
	return true


func _on_body_entered(body: Node2D) -> void:
	var player := body as RunnerController
	if player != null:
		open(player)


func _physics_process(_delta: float) -> void:
	if not _is_spawned or _is_opened:
		return
	for body in get_overlapping_bodies():
		var overlapping_player := body as RunnerController
		if overlapping_player != null:
			open(overlapping_player)
			return
	var room := get_parent() as DungeonRoom
	if room != null and is_instance_valid(room.player) and room.player.is_alive:
		if room.player.global_position.distance_to(global_position) <= 44.0:
			open(room.player)


func _process(delta: float) -> void:
	if not visible:
		return
	_idle_time += delta
	if _is_spawned and not _is_opened and not _is_spawning and _art != null:
		_art.position.y = sin(_idle_time * 3.8) * 2.2
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	# Ground shadow
	draw_circle(Vector2(0.0, 20.0), 26.0, Color(0.01, 0.008, 0.015, 0.55))
	# Warm treasure aura pulse under/behind chest
	if _aura_alpha > 0.01:
		var pulse := 1.0 + sin(_idle_time * 4.5) * 0.12 if not _is_opened else 1.0
		var glow_a := _aura_alpha * (0.28 if not _is_opened else 0.16)
		draw_circle(Vector2(0.0, 4.0), 34.0 * pulse, Color(1.0, 0.78, 0.32, glow_a))
		if not _is_opened:
			draw_arc(Vector2(0.0, 18.0), 30.0 * pulse, 0.0, TAU, 32, Color(1.0, 0.84, 0.42, glow_a * 1.4), 2.0, true)
	# Expanding summoning / opening burst ring
	if _spawn_ring_alpha > 0.01:
		draw_arc(
			Vector2(0.0, 6.0),
			_spawn_ring_radius,
			0.0,
			TAU,
			36,
			Color(1.0, 0.82, 0.38, _spawn_ring_alpha),
			3.0,
			true
		)


func _kill_tweens() -> void:
	for tween in [_spawn_tween, _open_tween, _ring_tween]:
		if tween != null and tween.is_running():
			tween.kill()
	_spawn_tween = null
	_open_tween = null
	_ring_tween = null


func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")

	frames.add_animation("closed")
	frames.set_animation_speed("closed", 1.0)
	frames.set_animation_loop("closed", false)
	var closed_frame := AtlasTexture.new()
	closed_frame.atlas = CHEST_ANIMATION_SHEET
	closed_frame.region = Rect2(Vector2.ZERO, CHEST_FRAME_SIZE)
	frames.add_frame("closed", closed_frame)

	frames.add_animation("open")
	frames.set_animation_speed("open", 10.0)
	frames.set_animation_loop("open", false)
	var open_durations := [0.65, 1.05, 0.95, 1.35]
	for frame_index in 4:
		var frame := AtlasTexture.new()
		frame.atlas = CHEST_ANIMATION_SHEET
		frame.region = Rect2(
			Vector2(float(frame_index) * CHEST_FRAME_SIZE.x, 0.0),
			CHEST_FRAME_SIZE
		)
		frames.add_frame("open", frame, open_durations[frame_index])
	return frames
