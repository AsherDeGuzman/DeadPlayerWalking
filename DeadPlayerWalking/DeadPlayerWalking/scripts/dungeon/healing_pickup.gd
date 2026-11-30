extends Area2D
class_name HealingPickup

signal collected(amount: int)

const HEALING_ANIMATION_SHEET := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 35 — Healing pickup animation.png")
const HEALING_FRAME_SIZE := Vector2(362.0, 724.0)
const BASE_ART_SCALE := Vector2(0.065, 0.065)

var _art: AnimatedSprite2D
var _collision: CollisionShape2D
var _is_collected := false
var _pop_tween: Tween


func _ready() -> void:
	_art = $Art as AnimatedSprite2D
	_collision = get_node_or_null("CollisionShape2D") as CollisionShape2D
	_art.sprite_frames = _build_sprite_frames()
	_art.scale = BASE_ART_SCALE
	_art.play("idle")
	body_entered.connect(_on_body_entered)
	queue_redraw()


func pop_from_chest(origin: Vector2, landing: Vector2) -> void:
	_is_collected = false
	if _pop_tween != null and _pop_tween.is_running():
		_pop_tween.kill()
	position = origin
	visible = true
	if _art != null:
		_art.visible = true
		_art.position = Vector2(0.0, -8.0)
		_art.scale = BASE_ART_SCALE * 0.35
		_art.modulate = Color("ffdce2")
		_art.play("idle")
	if _collision != null:
		_collision.set_deferred("disabled", true)

	var mid := origin.lerp(landing, 0.5) + Vector2(0.0, -52.0)
	_pop_tween = create_tween()
	_pop_tween.tween_property(self, "position", mid, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _art != null:
		_pop_tween.parallel().tween_property(_art, "scale", BASE_ART_SCALE * 1.18, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_pop_tween.parallel().tween_property(_art, "modulate", Color.WHITE, 0.18)
	_pop_tween.tween_property(self, "position", landing, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if _art != null:
		_pop_tween.parallel().tween_property(_art, "scale", BASE_ART_SCALE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_pop_tween.parallel().tween_property(_art, "position", Vector2.ZERO, 0.18)
	_pop_tween.tween_callback(func() -> void:
		if not _is_collected and is_instance_valid(_collision):
			_collision.set_deferred("disabled", false)
	)


func _on_body_entered(body: Node2D) -> void:
	if _is_collected or not visible:
		return
	var player := body as RunnerController
	if player == null or not player.is_alive:
		return

	if not player.add_potion():
		return

	_is_collected = true
	if _pop_tween != null and _pop_tween.is_running():
		_pop_tween.kill()
	if _collision != null:
		_collision.set_deferred("disabled", true)
	player.play_pickup_animation(&"potion", "+1 POTION")
	(get_node("/root/AudioManager") as GameAudioManager).play_sfx("healing")
	collected.emit(player.potion_count)
	queue_free()


func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 8.0)
	frames.set_animation_loop("idle", true)
	for frame_index in 6:
		var frame := AtlasTexture.new()
		frame.atlas = HEALING_ANIMATION_SHEET
		frame.region = Rect2(
			Vector2(frame_index * HEALING_FRAME_SIZE.x, 0.0),
			HEALING_FRAME_SIZE
		)
		frames.add_frame("idle", frame)
	return frames
