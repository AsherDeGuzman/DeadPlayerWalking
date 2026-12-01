extends Area2D
class_name CrossbowProjectile

const IMPACT_DURATION := 0.2
const BOSS_RIFT_BOLT_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Rift Bolt VFX Sheet.png")

var direction := Vector2.RIGHT
var damage := 1
var speed := 720.0
var maximum_distance := 520.0
var target_group: StringName = &"enemies"
var _distance_travelled := 0.0
var _resolved := false
var _trail_positions: Array[Vector2] = []
var _flight_time := 0.0
var _projectile_base_scale := Vector2.ONE
var _glow_base_scale := Vector2.ONE
var _pierce_remaining := 0
var _hit_target_ids: Dictionary = {}
var _shadow_visuals := false
var _phantom_visuals := false
var _boss_rift_visuals := false
var _custom_impact_color := Color.TRANSPARENT
var _boss_rift_sprite: AnimatedSprite2D
var _shadow_trail_gradient: Gradient
var _phantom_trail_gradient: Gradient
var _boss_rift_trail_gradient: Gradient
static var _boss_rift_frames: SpriteFrames
static var _trail_gradients: Dictionary = {}

@onready var _projectile_sprite := $ProjectileSprite as Sprite2D
@onready var _glow_sprite := $ArrowGlow as Sprite2D
@onready var _impact_sprite := $ImpactSprite as Sprite2D
@onready var _trail := $Trail as Line2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_impact_sprite.visible = false
	_projectile_base_scale = _projectile_sprite.scale
	_glow_base_scale = _glow_sprite.scale
	_projectile_sprite.rotation = direction.angle()
	var trail_color := Color("ff526e") if target_group == &"player" else Color("8cecff")
	_trail.default_color = trail_color
	if not _trail_gradients.has(target_group):
		var trail_gradient := Gradient.new()
		var tail_color := trail_color
		tail_color.a = 0.08
		trail_gradient.set_color(0, tail_color)
		trail_gradient.set_color(1, trail_color)
		_trail_gradients[target_group] = trail_gradient
	_trail.gradient = _trail_gradients[target_group] as Gradient
	_trail.visible = true


func configure(
	projectile_direction: Vector2,
	projectile_damage: int,
	projectile_speed: float,
	projectile_range: float,
	project_group: StringName = &"enemies",
	pierce_count: int = 0
) -> void:
	direction = projectile_direction.normalized()
	if direction.length_squared() < 0.01:
		direction = Vector2.DOWN
	damage = maxi(1, projectile_damage)
	speed = maxf(1.0, projectile_speed)
	maximum_distance = maxf(1.0, projectile_range)
	target_group = project_group
	_pierce_remaining = maxi(0, pierce_count)
	_hit_target_ids.clear()
	set_collision_mask_value(1, target_group == &"player")
	set_collision_mask_value(2, target_group == &"enemies")
	set_collision_mask_value(3, true)


func reinitialize(
	projectile_direction: Vector2,
	projectile_damage: int,
	projectile_speed: float,
	projectile_range: float,
	projectile_group: StringName,
	pierce_count: int = 0
) -> void:
	_resolved = false
	_distance_travelled = 0.0
	_flight_time = 0.0
	_shadow_visuals = false
	_phantom_visuals = false
	_boss_rift_visuals = false
	_custom_impact_color = Color.TRANSPARENT
	if is_instance_valid(_boss_rift_sprite):
		_boss_rift_sprite.visible = false
	_trail_positions.clear()
	_projectile_sprite.visible = true
	_glow_sprite.visible = true
	_projectile_sprite.modulate = Color.WHITE
	_glow_sprite.modulate = Color.WHITE
	_trail.visible = true
	_impact_sprite.visible = false
	_impact_sprite.modulate = Color.WHITE
	configure(
		projectile_direction,
		projectile_damage,
		projectile_speed,
		projectile_range,
		projectile_group,
		pierce_count
	)
	_projectile_sprite.rotation = direction.angle()
	_projectile_sprite.scale = _projectile_base_scale
	_glow_sprite.scale = _glow_base_scale
	var trail_color := Color("ff526e") if target_group == &"player" else Color("8cecff")
	_trail.default_color = trail_color
	if not _trail_gradients.has(target_group):
		var trail_gradient := Gradient.new()
		var tail_color := trail_color
		tail_color.a = 0.08
		trail_gradient.set_color(0, tail_color)
		trail_gradient.set_color(1, trail_color)
		_trail_gradients[target_group] = trail_gradient
	_trail.gradient = _trail_gradients[target_group] as Gradient


func set_shadow_visuals() -> void:
	_shadow_visuals = true
	_projectile_sprite.modulate = Color("ff6c82")
	_glow_sprite.modulate = Color("ff174a")
	_trail.default_color = Color("f52c55")
	if _shadow_trail_gradient == null:
		_shadow_trail_gradient = Gradient.new()
		_shadow_trail_gradient.set_color(0, Color(0.96, 0.04, 0.17, 0.08))
		_shadow_trail_gradient.set_color(1, Color("f52c55"))
	_trail.gradient = _shadow_trail_gradient


func set_phantom_visuals() -> void:
	_phantom_visuals = true
	_projectile_sprite.modulate = Color("b6ffec")
	_glow_sprite.modulate = Color("4ef5c8")
	_trail.default_color = Color("6cf2ce")
	if _phantom_trail_gradient == null:
		_phantom_trail_gradient = Gradient.new()
		_phantom_trail_gradient.set_color(0, Color(0.24, 0.92, 0.78, 0.06))
		_phantom_trail_gradient.set_color(1, Color("72f6d4"))
	_trail.gradient = _phantom_trail_gradient


func set_tinted_visuals(body_color: Color, glow_color: Color, trail_color: Color, scale_mult: float = 1.0) -> void:
	_custom_impact_color = glow_color
	_projectile_sprite.visible = true
	_projectile_sprite.modulate = body_color
	_glow_sprite.modulate = glow_color
	_projectile_sprite.scale = _projectile_base_scale * scale_mult
	_glow_sprite.scale = _glow_base_scale * scale_mult
	_trail.default_color = trail_color
	var grad := Gradient.new()
	var tail := trail_color
	tail.a = 0.08
	grad.set_color(0, tail)
	grad.set_color(1, trail_color)
	_trail.gradient = grad


func set_boss_rift_visuals() -> void:
	_boss_rift_visuals = true
	_projectile_sprite.visible = false
	_glow_sprite.modulate = Color("ff2854")
	_trail.default_color = Color("ff3b66")
	if _boss_rift_trail_gradient == null:
		_boss_rift_trail_gradient = Gradient.new()
		_boss_rift_trail_gradient.set_color(0, Color(0.75, 0.06, 0.24, 0.08))
		_boss_rift_trail_gradient.set_color(1, Color("ff4c74"))
	_trail.gradient = _boss_rift_trail_gradient
	if _boss_rift_frames == null:
		_boss_rift_frames = SpriteFrames.new()
		if _boss_rift_frames.has_animation("default"):
			_boss_rift_frames.remove_animation("default")
		_boss_rift_frames.add_animation("fly")
		_boss_rift_frames.set_animation_speed("fly", 18.0)
		_boss_rift_frames.set_animation_loop("fly", true)
		for i in range(8):
			var atlas := AtlasTexture.new()
			atlas.atlas = BOSS_RIFT_BOLT_SHEET
			atlas.region = Rect2(float(i) * 128.0, 0.0, 128.0, 128.0)
			_boss_rift_frames.add_frame("fly", atlas)
	if _boss_rift_sprite == null:
		_boss_rift_sprite = AnimatedSprite2D.new()
		_boss_rift_sprite.name = "BossRiftBoltVfx"
		_boss_rift_sprite.sprite_frames = _boss_rift_frames
		_boss_rift_sprite.scale = Vector2.ONE * 0.42
		_boss_rift_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_boss_rift_sprite)
	_boss_rift_sprite.visible = true
	_boss_rift_sprite.rotation = direction.angle()
	_boss_rift_sprite.play("fly")


func _physics_process(delta: float) -> void:
	if _resolved:
		return
	_flight_time += delta
	var pulse := 1.0 + 0.1 * (0.5 + 0.5 * sin(_flight_time * TAU * 7.0))
	_projectile_sprite.scale = _projectile_base_scale * pulse
	_glow_sprite.scale = _glow_base_scale * (pulse + 0.12)
	var step_distance := speed * delta
	global_position += direction * step_distance
	_distance_travelled += step_distance
	_trail_positions.append(global_position)
	if _trail_positions.size() > 7:
		_trail_positions.pop_front()
	var trail_points := PackedVector2Array()
	for trail_position in _trail_positions:
		trail_points.append(to_local(trail_position))
	trail_points.append(Vector2.ZERO)
	_trail.points = trail_points
	if _distance_travelled >= maximum_distance:
		_release()


func _on_body_entered(body: Node2D) -> void:
	if _resolved:
		return
	var body_id := body.get_instance_id()
	var did_hit_target := (
		body.is_in_group(target_group)
		and body.has_method("take_damage")
		and not _hit_target_ids.has(body_id)
	)
	if did_hit_target:
		_hit_target_ids[body_id] = true
		body.call("take_damage", damage)
		if _pierce_remaining > 0:
			_pierce_remaining -= 1
			if _shadow_visuals:
				(get_node("/root/AudioManager") as GameAudioManager).play_sfx("skill_shadow_impact")
			return
	(get_node("/root/AudioManager") as GameAudioManager).play_sfx(
		"skill_shadow_impact" if _shadow_visuals else "projectile_impact"
	)
	_resolved = true
	set_deferred("monitoring", false)
	_projectile_sprite.visible = false
	_glow_sprite.visible = false
	if is_instance_valid(_boss_rift_sprite):
		_boss_rift_sprite.visible = false
	_trail.visible = false
	_impact_sprite.visible = true
	_impact_sprite.scale = Vector2.ONE * 0.035
	_impact_sprite.modulate = (
		_custom_impact_color
		if _custom_impact_color.a > 0.01
		else Color("ff5c7c")
		if _boss_rift_visuals
		else Color("ffb0bd")
		if target_group == &"player"
		else Color("72f8d6")
		if _phantom_visuals
		else Color("ff3b64")
		if _shadow_visuals
		else Color("c7f7ff")
	)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_impact_sprite, "scale", Vector2.ONE * 0.14, IMPACT_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_impact_sprite, "modulate:a", 0.0, IMPACT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_impact_sprite, "rotation", direction.angle() + 0.45, IMPACT_DURATION)
	tween.chain()
	tween.tween_callback(_release)


func _release() -> void:
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool != null:
		pool.release(self)
	else:
		queue_free()
