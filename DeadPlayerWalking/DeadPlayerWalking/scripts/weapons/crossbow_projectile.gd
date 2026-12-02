extends Area2D
class_name CrossbowProjectile

const IMPACT_DURATION := 0.2
const BOSS_RIFT_BOLT_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Rift Bolt VFX Sheet.png")
const PROJECTILE_VFX_DIR := "res://ASSETS/VISUAL EFFECTS ASSETS/Projectiles"
const FLY_FRAME_COUNT := 8
const FLY_CELL_SIZE := 128.0
const IMPACT_FRAME_COUNT := 8
const IMPACT_CELL_SIZE := 160.0

const STYLE_CONFIGS := {
	"arcane_orb": {
		"fly_fps": 18.0,
		"impact_fps": 28.0,
		"scale": 0.48,
		"impact_scale": 0.56,
		"trail_color": Color("9b66ff"),
		"trail_width": 11.0,
		"glow_color": Color("74e8ff"),
	},
	"arcane_lance": {
		"fly_fps": 20.0,
		"impact_fps": 30.0,
		"scale": 0.56,
		"impact_scale": 0.64,
		"trail_color": Color("b868ff"),
		"trail_width": 12.0,
		"glow_color": Color("74f4ff"),
	},
	"prism_shard": {
		"fly_fps": 18.0,
		"impact_fps": 28.0,
		"scale": 0.46,
		"impact_scale": 0.54,
		"trail_color": Color("e074ff"),
		"trail_width": 9.0,
		"glow_color": Color("78f8ff"),
	},
	"astral_star": {
		"fly_fps": 18.0,
		"impact_fps": 28.0,
		"scale": 0.50,
		"impact_scale": 0.62,
		"trail_color": Color("ffd858"),
		"trail_width": 11.0,
		"glow_color": Color("d868ff"),
	},
	"crimson_wave": {
		"fly_fps": 20.0,
		"impact_fps": 28.0,
		"scale": 0.64,
		"impact_scale": 0.72,
		"trail_color": Color("ff3050"),
		"trail_width": 14.0,
		"glow_color": Color("ff8c60"),
	},
	"iron_anvil": {
		"fly_fps": 18.0,
		"impact_fps": 26.0,
		"scale": 0.58,
		"impact_scale": 0.76,
		"trail_color": Color("ffaa42"),
		"trail_width": 12.0,
		"glow_color": Color("ffd068"),
	},
	"ranger_bolt": {
		"fly_fps": 18.0,
		"impact_fps": 30.0,
		"scale": 0.48,
		"impact_scale": 0.52,
		"trail_color": Color("4ef5bc"),
		"trail_width": 9.0,
		"glow_color": Color("c8ffe8"),
	},
	"piercing_rail": {
		"fly_fps": 22.0,
		"impact_fps": 30.0,
		"scale": 0.58,
		"impact_scale": 0.66,
		"trail_color": Color("48dcff"),
		"trail_width": 12.0,
		"glow_color": Color("d8f8ff"),
	},
	"shadow_bolt": {
		"fly_fps": 20.0,
		"impact_fps": 28.0,
		"scale": 0.56,
		"impact_scale": 0.68,
		"trail_color": Color("f52c55"),
		"trail_width": 12.0,
		"glow_color": Color("a842ff"),
	},
	"venom_dart": {
		"fly_fps": 18.0,
		"impact_fps": 28.0,
		"scale": 0.48,
		"impact_scale": 0.58,
		"trail_color": Color("78e830"),
		"trail_width": 10.0,
		"glow_color": Color("d8ff88"),
	},
	"soul_wisp": {
		"fly_fps": 18.0,
		"impact_fps": 26.0,
		"scale": 0.50,
		"impact_scale": 0.58,
		"trail_color": Color("46f2c8"),
		"trail_width": 10.0,
		"glow_color": Color("c8fff4"),
	},
	"frost_shard": {
		"fly_fps": 18.0,
		"impact_fps": 28.0,
		"scale": 0.52,
		"impact_scale": 0.60,
		"trail_color": Color("64d8ff"),
		"trail_width": 10.0,
		"glow_color": Color("e4faff"),
	},
	"ember_bolt": {
		"fly_fps": 20.0,
		"impact_fps": 28.0,
		"scale": 0.52,
		"impact_scale": 0.62,
		"trail_color": Color("ff6c2c"),
		"trail_width": 11.0,
		"glow_color": Color("ffd458"),
	},
	"crimson_orb": {
		"fly_fps": 18.0,
		"impact_fps": 26.0,
		"scale": 0.52,
		"impact_scale": 0.64,
		"trail_color": Color("ff2850"),
		"trail_width": 12.0,
		"glow_color": Color("ffb65c"),
	},
}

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
var _trail_base_width := 10.0
var _scale_mult := 1.0
var _pierce_remaining := 0
var _hit_target_ids: Dictionary = {}
var _on_target_hit: Callable = Callable()
var _on_target_hit_triggered := false
var _shadow_visuals := false
var _phantom_visuals := false
var _boss_rift_visuals := false
var _style_id := ""
var _style_scale_mult := 1.0
var _styled_fly_base_scale := Vector2.ONE * 0.5
var _custom_impact_color := Color.TRANSPARENT
var _boss_rift_sprite: AnimatedSprite2D
var _styled_fly_sprite: AnimatedSprite2D
var _styled_bloom_sprite: AnimatedSprite2D
var _styled_impact_sprite: AnimatedSprite2D
var _impact_tween: Tween
var _shadow_trail_gradient: Gradient
var _phantom_trail_gradient: Gradient
var _boss_rift_trail_gradient: Gradient
static var _boss_rift_frames: SpriteFrames
static var _style_frames_cache: Dictionary = {}
static var _style_trail_gradients: Dictionary = {}
static var _additive_material: CanvasItemMaterial
static var _trail_gradients: Dictionary = {}

@onready var _projectile_sprite := $ProjectileSprite as Sprite2D
@onready var _glow_sprite := $ArrowGlow as Sprite2D
@onready var _impact_sprite := $ImpactSprite as Sprite2D
@onready var _trail := $Trail as Line2D


static func get_supported_styles() -> PackedStringArray:
	var out := PackedStringArray()
	for key in STYLE_CONFIGS.keys():
		out.append(str(key))
	return out


static func _get_additive_material() -> CanvasItemMaterial:
	if _additive_material == null:
		_additive_material = CanvasItemMaterial.new()
		_additive_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive_material


static func _load_texture_safe(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var loaded := load(res_path) as Texture2D
		if loaded != null:
			return loaded
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func _get_style_frames(style_id: String) -> SpriteFrames:
	if _style_frames_cache.has(style_id):
		return _style_frames_cache[style_id] as SpriteFrames
	if not STYLE_CONFIGS.has(style_id):
		return null
	var cfg: Dictionary = STYLE_CONFIGS[style_id] as Dictionary
	var fly_path := "%s/%s_fly_sheet.png" % [PROJECTILE_VFX_DIR, style_id]
	var impact_path := "%s/%s_impact_sheet.png" % [PROJECTILE_VFX_DIR, style_id]
	var fly_tex := _load_texture_safe(fly_path)
	var impact_tex := _load_texture_safe(impact_path)
	if fly_tex == null:
		push_warning("Missing projectile flight sheet: %s" % fly_path)
		return null

	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("fly")
	frames.set_animation_speed("fly", float(cfg.get("fly_fps", 18.0)))
	frames.set_animation_loop("fly", true)
	for i in range(FLY_FRAME_COUNT):
		var atlas := AtlasTexture.new()
		atlas.atlas = fly_tex
		atlas.region = Rect2(float(i) * FLY_CELL_SIZE, 0.0, FLY_CELL_SIZE, FLY_CELL_SIZE)
		frames.add_frame("fly", atlas)

	if impact_tex != null:
		frames.add_animation("impact")
		frames.set_animation_speed("impact", float(cfg.get("impact_fps", 28.0)))
		frames.set_animation_loop("impact", false)
		for i in range(IMPACT_FRAME_COUNT):
			var imp_atlas := AtlasTexture.new()
			imp_atlas.atlas = impact_tex
			imp_atlas.region = Rect2(float(i) * IMPACT_CELL_SIZE, 0.0, IMPACT_CELL_SIZE, IMPACT_CELL_SIZE)
			frames.add_frame("impact", imp_atlas)

	_style_frames_cache[style_id] = frames
	return frames


static func _get_cached_gradient(cache_key: String, trail_color: Color) -> Gradient:
	if _style_trail_gradients.has(cache_key):
		return _style_trail_gradients[cache_key] as Gradient
	var grad := Gradient.new()
	var tail := trail_color
	tail.a = 0.06
	grad.set_color(0, tail)
	grad.set_color(1, trail_color)
	_style_trail_gradients[cache_key] = grad
	return grad


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_impact_sprite.visible = false
	_projectile_base_scale = _projectile_sprite.scale
	_glow_base_scale = _glow_sprite.scale
	_trail_base_width = _trail.width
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
	_on_target_hit = Callable()
	_on_target_hit_triggered = false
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
	if _impact_tween != null and _impact_tween.is_running():
		_impact_tween.kill()
	_impact_tween = null
	_resolved = false
	_distance_travelled = 0.0
	_flight_time = 0.0
	_scale_mult = 1.0
	_shadow_visuals = false
	_phantom_visuals = false
	_boss_rift_visuals = false
	_style_id = ""
	_style_scale_mult = 1.0
	_custom_impact_color = Color.TRANSPARENT
	if is_instance_valid(_boss_rift_sprite):
		_boss_rift_sprite.visible = false
		_boss_rift_sprite.stop()
	if is_instance_valid(_styled_fly_sprite):
		_styled_fly_sprite.visible = false
		_styled_fly_sprite.stop()
	if is_instance_valid(_styled_bloom_sprite):
		_styled_bloom_sprite.visible = false
		_styled_bloom_sprite.stop()
	if is_instance_valid(_styled_impact_sprite):
		_styled_impact_sprite.visible = false
		_styled_impact_sprite.stop()
	_trail_positions.clear()
	_projectile_sprite.visible = true
	_glow_sprite.visible = true
	_projectile_sprite.modulate = Color.WHITE
	_glow_sprite.modulate = Color.WHITE
	_trail.visible = true
	_trail.width = _trail_base_width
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


func get_active_style() -> String:
	return _style_id


func set_on_target_hit(callback: Callable) -> void:
	_on_target_hit = callback
	_on_target_hit_triggered = false


func set_projectile_style(style_id: String, scale_mult: float = 1.0, trail_override: Color = Color.TRANSPARENT) -> void:
	if not STYLE_CONFIGS.has(style_id):
		return
	var frames := _get_style_frames(style_id)
	if frames == null:
		return
	var cfg: Dictionary = STYLE_CONFIGS[style_id] as Dictionary
	_style_id = style_id
	_style_scale_mult = maxf(0.4, scale_mult)

	# Hide static arrow sprites so non-arrow projectiles never look like arrows
	_projectile_sprite.visible = false
	_glow_sprite.visible = false
	if is_instance_valid(_boss_rift_sprite):
		_boss_rift_sprite.visible = false

	if _styled_fly_sprite == null:
		_styled_fly_sprite = AnimatedSprite2D.new()
		_styled_fly_sprite.name = "StyledProjectileVfx"
		_styled_fly_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_styled_fly_sprite.z_index = 1
		add_child(_styled_fly_sprite)

		_styled_bloom_sprite = AnimatedSprite2D.new()
		_styled_bloom_sprite.name = "StyledProjectileBloom"
		_styled_bloom_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_styled_bloom_sprite.material = _get_additive_material()
		_styled_bloom_sprite.scale = Vector2.ONE * 1.15
		_styled_bloom_sprite.modulate = Color(1.0, 1.0, 1.0, 0.36)
		_styled_bloom_sprite.z_index = 1
		_styled_fly_sprite.add_child(_styled_bloom_sprite)

	if _styled_impact_sprite == null:
		_styled_impact_sprite = AnimatedSprite2D.new()
		_styled_impact_sprite.name = "StyledImpactVfx"
		_styled_impact_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_styled_impact_sprite.z_index = 2
		_styled_impact_sprite.visible = false
		add_child(_styled_impact_sprite)

	_styled_fly_base_scale = Vector2.ONE * float(cfg.get("scale", 0.5)) * _style_scale_mult
	_styled_fly_sprite.sprite_frames = frames
	_styled_fly_sprite.scale = _styled_fly_base_scale
	_styled_fly_sprite.rotation = direction.angle()
	_styled_fly_sprite.modulate = Color.WHITE
	_styled_fly_sprite.visible = true
	_styled_fly_sprite.play("fly")

	_styled_bloom_sprite.sprite_frames = frames
	_styled_bloom_sprite.visible = true
	_styled_bloom_sprite.play("fly")

	_styled_impact_sprite.sprite_frames = frames
	_styled_impact_sprite.visible = false

	var trail_col: Color = trail_override if trail_override.a > 0.01 else (cfg.get("trail_color", Color("8cecff")) as Color)
	_custom_impact_color = cfg.get("glow_color", trail_col) as Color
	_trail.width = float(cfg.get("trail_width", 10.0)) * clampf(_style_scale_mult, 0.75, 1.55)
	_trail.default_color = trail_col
	var grad_key := "%s_%s" % [style_id, trail_col.to_html()]
	_trail.gradient = _get_cached_gradient(grad_key, trail_col)


func set_shadow_visuals() -> void:
	_shadow_visuals = true
	set_projectile_style("shadow_bolt", 1.12, Color("f52c55"))
	_trail.default_color = Color("f52c55")
	if _shadow_trail_gradient == null:
		_shadow_trail_gradient = Gradient.new()
		_shadow_trail_gradient.set_color(0, Color(0.96, 0.04, 0.17, 0.08))
		_shadow_trail_gradient.set_color(1, Color("f52c55"))
	_trail.gradient = _shadow_trail_gradient


func set_phantom_visuals() -> void:
	_phantom_visuals = true
	set_projectile_style("ranger_bolt", 1.05, Color("6cf2ce"))
	_trail.default_color = Color("6cf2ce")
	if _phantom_trail_gradient == null:
		_phantom_trail_gradient = Gradient.new()
		_phantom_trail_gradient.set_color(0, Color(0.24, 0.92, 0.78, 0.06))
		_phantom_trail_gradient.set_color(1, Color("72f6d4"))
	_trail.gradient = _phantom_trail_gradient


func set_tinted_visuals(body_color: Color, glow_color: Color, trail_color: Color, scale_mult: float = 1.0) -> void:
	_scale_mult = maxf(0.4, scale_mult)
	_custom_impact_color = glow_color
	_projectile_sprite.visible = true
	_projectile_sprite.modulate = body_color
	_glow_sprite.visible = true
	_glow_sprite.modulate = glow_color
	_projectile_sprite.scale = _projectile_base_scale * _scale_mult
	_glow_sprite.scale = _glow_base_scale * _scale_mult
	_trail.default_color = trail_color
	_trail.gradient = _get_cached_gradient("tint_%s" % trail_color.to_html(), trail_color)


func set_boss_rift_visuals() -> void:
	_boss_rift_visuals = true
	_style_id = ""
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
	var pulse := 1.0 + 0.08 * (0.5 + 0.5 * sin(_flight_time * TAU * 7.0))
	if not _style_id.is_empty() and is_instance_valid(_styled_fly_sprite) and _styled_fly_sprite.visible:
		_styled_fly_sprite.scale = _styled_fly_base_scale * pulse
		_styled_fly_sprite.rotation = direction.angle()
	else:
		_projectile_sprite.scale = _projectile_base_scale * _scale_mult * pulse
		_glow_sprite.scale = _glow_base_scale * _scale_mult * (pulse + 0.12)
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


func _spawn_pierce_impact_burst() -> void:
	if _style_id.is_empty() or get_parent() == null:
		return
	var frames := _get_style_frames(_style_id)
	if frames == null or not frames.has_animation("impact"):
		return
	var cfg: Dictionary = STYLE_CONFIGS.get(_style_id, {}) as Dictionary
	var burst := AnimatedSprite2D.new()
	burst.name = "ProjectilePierceImpact"
	burst.sprite_frames = frames
	burst.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	burst.scale = Vector2.ONE * float(cfg.get("impact_scale", 0.56)) * _style_scale_mult * 0.85
	burst.rotation = direction.angle()
	burst.z_index = 3
	get_parent().add_child(burst)
	burst.global_position = global_position
	burst.animation_finished.connect(burst.queue_free)
	burst.play("impact")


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
		if not _on_target_hit_triggered and _on_target_hit.is_valid():
			_on_target_hit_triggered = true
			_on_target_hit.call()
		if _pierce_remaining > 0:
			_pierce_remaining -= 1
			_spawn_pierce_impact_burst()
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
	if is_instance_valid(_styled_fly_sprite):
		_styled_fly_sprite.visible = false
		_styled_fly_sprite.stop()
	if is_instance_valid(_styled_bloom_sprite):
		_styled_bloom_sprite.visible = false
		_styled_bloom_sprite.stop()
	_trail.visible = false

	if (
		not _style_id.is_empty()
		and is_instance_valid(_styled_impact_sprite)
		and _styled_impact_sprite.sprite_frames != null
		and _styled_impact_sprite.sprite_frames.has_animation("impact")
	):
		var cfg: Dictionary = STYLE_CONFIGS.get(_style_id, {}) as Dictionary
		var imp_scale := float(cfg.get("impact_scale", 0.58)) * _style_scale_mult
		var imp_fps := maxf(1.0, float(cfg.get("impact_fps", 28.0)))
		var imp_duration := float(IMPACT_FRAME_COUNT) / imp_fps
		_impact_sprite.visible = false
		_styled_impact_sprite.visible = true
		_styled_impact_sprite.scale = Vector2.ONE * imp_scale
		_styled_impact_sprite.rotation = direction.angle()
		_styled_impact_sprite.frame = 0
		_styled_impact_sprite.play("impact")
		_impact_tween = create_tween()
		_impact_tween.tween_interval(imp_duration)
		_impact_tween.tween_callback(_release)
		return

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
	_impact_tween = create_tween()
	_impact_tween.set_parallel(true)
	_impact_tween.tween_property(_impact_sprite, "scale", Vector2.ONE * 0.14, IMPACT_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_impact_tween.tween_property(_impact_sprite, "modulate:a", 0.0, IMPACT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_impact_tween.tween_property(_impact_sprite, "rotation", direction.angle() + 0.45, IMPACT_DURATION)
	_impact_tween.chain()
	_impact_tween.tween_callback(_release)


func _release() -> void:
	_on_target_hit = Callable()
	_on_target_hit_triggered = false
	if _impact_tween != null and _impact_tween.is_running():
		_impact_tween.kill()
	_impact_tween = null
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool != null:
		pool.release(self)
	else:
		queue_free()
