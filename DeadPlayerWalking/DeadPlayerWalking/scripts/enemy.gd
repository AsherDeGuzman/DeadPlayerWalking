extends CharacterBody2D
class_name FacilityEnemy

signal defeated(enemy_type: String)

@export var is_previous_self: bool = false
@export var archetype: EnemyArchetype = preload("res://resources/enemies/skeleton_warrior.tres")

const FALLBACK_HP := 100
const FALLBACK_DAMAGE := 10
const FALLBACK_SPEED := 200.0
const SKELETON_ANIMATION_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Asset 18 — Skeleton animation sheet.png")
const CREATURE_ANIMATION_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Asset 20 — Dungeon creature animation sheet.png")
const ARCHER_ANIMATION_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Asset 22 — Dungeon archer animation sheet.png")
const PREVIOUS_SELF_MOVE_DOWN_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Move Down Sheet.png")
const PREVIOUS_SELF_MOVE_LEFT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Move Left Sheet.png")
const PREVIOUS_SELF_MOVE_RIGHT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Move Right Sheet.png")
const PREVIOUS_SELF_MOVE_UP_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Move Up Sheet.png")
const PREVIOUS_SELF_IDLE_DOWN_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Idle Down Sheet.png")
const PREVIOUS_SELF_IDLE_LEFT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Idle Left Sheet.png")
const PREVIOUS_SELF_IDLE_RIGHT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Idle Right Sheet.png")
const PREVIOUS_SELF_IDLE_UP_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Idle Up Sheet.png")
const PREVIOUS_SELF_ATTACK_DOWN_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Attack Down Sheet.png")
const PREVIOUS_SELF_ATTACK_LEFT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Attack Left Sheet.png")
const PREVIOUS_SELF_ATTACK_RIGHT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Attack Right Sheet.png")
const PREVIOUS_SELF_ATTACK_UP_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Previous Self/Previous Self — Attack Up Sheet.png")
const ABYSSAL_TEMPLAR_IDLE_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Abyssal Templar/Abyssal Templar — Idle Sheet.png")
const ABYSSAL_TEMPLAR_WALK_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Abyssal Templar/Abyssal Templar — Walk Sheet.png")
const ABYSSAL_TEMPLAR_ATTACK_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Abyssal Templar/Abyssal Templar — Attack Sheet.png")
const ABYSSAL_TEMPLAR_HURT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Abyssal Templar/Abyssal Templar — Hurt Sheet.png")
const ABYSSAL_TEMPLAR_DEATH_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Abyssal Templar/Abyssal Templar — Death Sheet.png")
const SOUL_REAPER_IDLE_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Soul Reaper/Soul Reaper — Idle Sheet.png")
const SOUL_REAPER_WALK_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Soul Reaper/Soul Reaper — Walk Sheet.png")
const SOUL_REAPER_ATTACK_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Soul Reaper/Soul Reaper — Attack Sheet.png")
const SOUL_REAPER_HURT_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Soul Reaper/Soul Reaper — Hurt Sheet.png")
const SOUL_REAPER_DEATH_SHEET := preload("res://ASSETS/ORDINARY ENEMY ASSETS/Floor 10 Unique Mobs/Soul Reaper/Soul Reaper — Death Sheet.png")
const DEATH_EFFECT_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Asset 38 — Enemy Death Effect.png")
const DEATH_EFFECT_FRAME_SIZE := Vector2(362.0, 724.0)
const PREVIOUS_SELF_FRAME_SIZE := 128.0
const FLOOR_10_ELITE_FRAME_SIZE := 224.0
const ECHO_SKILL_ORDER: Array[StringName] = [
	&"rending_dash",
	&"spinning_blade",
	&"ground_impact",
	&"phantom_vault",
	&"volley",
	&"shadow_shot",
]
const ECHO_SKILL_DISPLAY_NAMES := {
	&"rending_dash": "RENDING DASH",
	&"spinning_blade": "SPINNING BLADE",
	&"ground_impact": "GROUND IMPACT",
	&"phantom_vault": "PHANTOM VAULT",
	&"volley": "VOLLEY",
	&"shadow_shot": "SHADOW SHOT",
}
const SKELETON_ANIMATION_LAYOUT := {
	"idle": {
		"y": 12.0,
		"height": 200.0,
		"centers": [520.0, 680.0, 823.0, 983.0],
		"widths": [176.0, 176.0, 176.0, 176.0],
		"speed": 6.0,
	},
	"walk": {
		"y": 218.0,
		"height": 210.0,
		"centers": [254.0, 429.0, 597.0, 762.0, 926.0, 1090.0, 1256.0],
		"widths": [176.0, 176.0, 176.0, 176.0, 176.0, 176.0, 176.0],
		"speed": 9.0,
	},
	"attack": {
		"y": 420.0,
		"height": 220.0,
		"centers": [385.0, 618.0, 857.0, 1080.0],
		"widths": [176.0, 176.0, 176.0, 176.0],
		"speed": 12.0,
	},
	"hurt": {
		"y": 668.0,
		"height": 180.0,
		"centers": [562.0, 750.0, 920.0],
		"widths": [176.0, 176.0, 176.0],
		"speed": 10.0,
	},
	"death": {
		"y": 842.0,
		"height": 176.0,
		"centers": [406.0, 590.0, 760.0, 956.0, 1183.0],
		"widths": [176.0, 176.0, 176.0, 176.0, 176.0],
		"speed": 10.0,
	},
}
const CREATURE_ANIMATION_LAYOUT := {
	"idle": {
		"y": 12.0,
		"height": 205.0,
		"centers": [478.0, 665.0, 860.0, 1056.0],
		"widths": [176.0, 176.0, 176.0, 176.0],
		"speed": 6.0,
	},
	"walk": {
		"y": 242.0,
		"height": 195.0,
		"centers": [164.0, 348.0, 523.0, 693.0, 866.0, 1046.0, 1211.0, 1378.0],
		"widths": [176.0, 176.0, 176.0, 176.0, 176.0, 176.0, 164.0, 176.0],
		"speed": 10.0,
	},
	"attack": {
		"y": 448.0,
		"height": 220.0,
		"centers": [370.0, 588.0, 816.0, 1088.0],
		"widths": [176.0, 190.0, 224.0, 288.0],
		"speed": 12.0,
	},
	"hurt": {
		"y": 682.0,
		"height": 174.0,
		"centers": [576.0, 785.0, 958.0],
		"widths": [176.0, 176.0, 176.0],
		"speed": 10.0,
	},
	"death": {
		"y": 840.0,
		"height": 182.0,
		"centers": [353.0, 558.0, 756.0, 983.0, 1222.0],
		"widths": [176.0, 176.0, 176.0, 210.0, 230.0],
		"speed": 8.0,
	},
}
const ARCHER_ANIMATION_LAYOUT := {
	"idle": {
		"y": 8.0,
		"height": 208.0,
		"centers": [516.0, 675.0, 845.0, 1015.0],
		"widths": [150.0, 150.0, 150.0, 150.0],
		"speed": 6.0,
	},
	"walk": {
		"y": 230.0,
		"height": 210.0,
		"centers": [165.0, 330.0, 494.0, 667.0, 836.0, 1019.0, 1200.0, 1371.0],
		"widths": [150.0, 164.0, 160.0, 160.0, 164.0, 164.0, 150.0, 150.0],
		"speed": 10.0,
	},
	"attack": {
		"y": 442.0,
		"height": 236.0,
		"centers": [296.0, 482.0, 684.0, 908.0],
		"widths": [160.0, 180.0, 200.0, 210.0],
		"speed": 10.0,
	},
	"hurt": {
		"y": 690.0,
		"height": 164.0,
		"centers": [550.0, 764.0, 971.0],
		"widths": [150.0, 150.0, 150.0],
		"speed": 10.0,
	},
	"death": {
		"y": 846.0,
		"height": 174.0,
		"centers": [262.0, 506.0, 739.0, 1023.0, 1308.0],
		"widths": [150.0, 200.0, 190.0, 230.0, 250.0],
		"speed": 8.0,
	},
}
const ENEMY_ANIMATION_PROFILES := {
	&"skeleton": {
		"sheet": SKELETON_ANIMATION_SHEET,
		"layout": SKELETON_ANIMATION_LAYOUT,
		"scale": 0.36,
	},
	&"creature": {
		"sheet": CREATURE_ANIMATION_SHEET,
		"layout": CREATURE_ANIMATION_LAYOUT,
		"scale": 0.36,
	},
	&"archer": {
		"sheet": ARCHER_ANIMATION_SHEET,
		"layout": ARCHER_ANIMATION_LAYOUT,
		"scale": 0.36,
	},
	&"abyssal_templar": {
		"strip_mode": true,
		"frame_size": FLOOR_10_ELITE_FRAME_SIZE,
		"scale": 0.62,
		"health_bar_y": -90.0,
		"sheets": {
			"idle": {"sheet": ABYSSAL_TEMPLAR_IDLE_SHEET, "frames": 6, "speed": 7.5, "loop": true},
			"walk": {"sheet": ABYSSAL_TEMPLAR_WALK_SHEET, "frames": 8, "speed": 10.5, "loop": true},
			"attack": {"sheet": ABYSSAL_TEMPLAR_ATTACK_SHEET, "frames": 6, "speed": 12.0, "loop": false},
			"hurt": {"sheet": ABYSSAL_TEMPLAR_HURT_SHEET, "frames": 4, "speed": 11.0, "loop": false},
			"death": {"sheet": ABYSSAL_TEMPLAR_DEATH_SHEET, "frames": 6, "speed": 9.0, "loop": false},
		},
	},
	&"soul_reaper": {
		"strip_mode": true,
		"frame_size": FLOOR_10_ELITE_FRAME_SIZE,
		"scale": 0.60,
		"health_bar_y": -90.0,
		"sheets": {
			"idle": {"sheet": SOUL_REAPER_IDLE_SHEET, "frames": 6, "speed": 7.5, "loop": true},
			"walk": {"sheet": SOUL_REAPER_WALK_SHEET, "frames": 8, "speed": 10.5, "loop": true},
			"attack": {"sheet": SOUL_REAPER_ATTACK_SHEET, "frames": 6, "speed": 12.0, "loop": false},
			"hurt": {"sheet": SOUL_REAPER_HURT_SHEET, "frames": 4, "speed": 11.0, "loop": false},
			"death": {"sheet": SOUL_REAPER_DEATH_SHEET, "frames": 6, "speed": 9.0, "loop": false},
		},
	},
}
const ECHO_RANGED_RANGE := 420.0
const ECHO_RANGED_PREFERRED_DISTANCE := 190.0
const FLOOR_HEALTH_STEP := 0.38
const FLOOR_DAMAGE_STEP := 0.24
const FLOOR_SPEED_STEP := 7.0
const MELEE_MOBILITY_MULTIPLIER := 1.4
const KNOCKBACK_DECELERATION := 1400.0
const PREVIOUS_SELF_RENDER_HEIGHT := 140.0

static var _animation_frames: Dictionary = {}
static var _previous_self_directional_frames: SpriteFrames
static var _death_effect_frames: SpriteFrames

var target: RunnerController
var _audio_manager: GameAudioManager
var _animation_sprite: AnimatedSprite2D
var max_health: int = 42
var health: int = 42
var attack_damage: int = 8
var movement_speed: float = 92.0
var echo_label: String = "PREVIOUS SELF"

var _has_crossbow := false
var _windup_time := 0.0
var _windup_is_ranged := false
var _attack_cooldown := 0.7
var _death_time := 0.0
var _hit_flash := 0.0
var _stun_time := 0.0
var _knockback_time := 0.0
var _knockback_velocity := Vector2.ZERO
var _facing := Vector2.DOWN
var _previous_self_base_scale := 1.0
var _previous_self_animation_time := 0.0

var _echo_skill_levels: Dictionary = {}
var _echo_unlocked_skills: Array[StringName] = []
var _echo_sword_mult := 1.0
var _echo_crossbow_mult := 1.0
var _echo_skill_cooldown := 2.0
var _echo_next_skill_index := 0
var _echo_active_skill: StringName = &""
var _echo_skill_windup := 0.0
var _echo_dash_time := 0.0
var _echo_dash_direction := Vector2.ZERO
var _echo_dash_speed := 0.0
var _echo_dash_hit_applied := false
var _echo_afterimage_timer := 0.0
var _echo_vfx_ring_time := 0.0
var _echo_vfx_ring_duration := 0.36
var _echo_vfx_ring_radius := 0.0
var _echo_vfx_ring_color := Color("ff456b")
var _echo_banner_text := ""
var _echo_banner_time := 0.0
var _echo_last_cast_skill: StringName = &""
var _echo_skill_cast_count := 0

@onready var _art_sprite := $Art as Sprite2D
@onready var _mob_health_bar := get_node_or_null("MobHealthBar") as MobHealthBar


func _ready() -> void:
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_animation_sprite = get_node_or_null("Animation") as AnimatedSprite2D
	z_index = 2
	if is_previous_self:
		_configure_previous_self_art()
	else:
		_configure_animation()
	add_to_group("enemies")
	if is_previous_self:
		add_to_group("previous_selves")
		if _mob_health_bar != null:
			_mob_health_bar.position.y = -92.0
	_update_health_bar()


func configure_player(
	player: RunnerController,
	record: Dictionary = {},
	_room_entry_count: int = 0
) -> void:
	target = player
	if not is_previous_self:
		max_health = archetype.maximum_health
		health = max_health
		attack_damage = archetype.attack_damage
		movement_speed = archetype.movement_speed
		_knockback_time = 0.0
		_knockback_velocity = Vector2.ZERO
		_attack_cooldown = archetype.attack_cooldown
		_has_crossbow = false
		_update_health_bar()
		queue_redraw()
		return

	echo_label = str(record.get("label", "PREVIOUS SELF"))
	var raw_weapons: Variant = record.get("weapon_archetypes", [])
	_has_crossbow = typeof(raw_weapons) == TYPE_ARRAY and "warden_crossbow" in raw_weapons
	_echo_skill_levels.clear()
	_echo_unlocked_skills.clear()
	_echo_next_skill_index = 0
	_echo_active_skill = &""
	_echo_skill_windup = 0.0
	_echo_dash_time = 0.0
	_echo_dash_direction = Vector2.ZERO
	_echo_dash_speed = 0.0
	_echo_dash_hit_applied = false
	_echo_vfx_ring_time = 0.0
	_echo_banner_time = 0.0
	_echo_banner_text = ""
	_echo_last_cast_skill = &""
	_echo_skill_cast_count = 0
	_echo_skill_cooldown = 1.65
	_echo_sword_mult = 1.0
	_echo_crossbow_mult = 1.0
	if record.is_empty():
		push_warning("Previous-self data was missing; safe default snapshot stats will be used.")
		max_health = FALLBACK_HP
		health = max_health
		attack_damage = FALLBACK_DAMAGE
		movement_speed = FALLBACK_SPEED
	else:
		max_health = clampi(int(record.get("max_health", FALLBACK_HP)), 1, 2000)
		health = max_health
		attack_damage = clampi(int(record.get("attack_damage", FALLBACK_DAMAGE)), 1, 500)
		movement_speed = clampf(float(record.get("move_speed", FALLBACK_SPEED)), 80.0, 400.0)
		_echo_sword_mult = clampf(float(record.get("sword_damage_multiplier", 1.0)), 1.0, 5.0)
		_echo_crossbow_mult = clampf(float(record.get("crossbow_damage_multiplier", 1.0)), 1.0, 5.0)
		var raw_skills: Variant = record.get("skill_upgrades", {})
		if typeof(raw_skills) == TYPE_DICTIONARY:
			var skills_dict := raw_skills as Dictionary
			for skill_id in ECHO_SKILL_ORDER:
				var rank := clampi(int(skills_dict.get(String(skill_id), 0)), 0, 5)
				_echo_skill_levels[String(skill_id)] = rank
				if rank >= 1:
					_echo_unlocked_skills.append(skill_id)
	_configure_previous_self_art()
	_update_health_bar()
	queue_redraw()


func get_echo_unlocked_skills() -> Array[StringName]:
	return _echo_unlocked_skills.duplicate()


func get_echo_skill_level(skill_id: StringName) -> int:
	return clampi(int(_echo_skill_levels.get(String(skill_id), 0)), 0, 5)


func get_echo_last_cast_skill() -> StringName:
	return _echo_last_cast_skill


func get_echo_skill_cast_count() -> int:
	return _echo_skill_cast_count


func configure_archetype(configuration: EnemyArchetype) -> void:
	if configuration == null:
		push_error("An ordinary enemy was configured without an archetype resource.")
		return
	archetype = configuration
	if not is_previous_self and is_node_ready():
		configure_player(target)
		_configure_animation()


func configure_for_floor(floor_number: int, _room_entry_count: int = 0) -> void:
	if is_previous_self:
		return
	var floor_steps := maxi(0, floor_number - 1)
	max_health = roundi(float(archetype.maximum_health) * (1.0 + float(floor_steps) * FLOOR_HEALTH_STEP))
	health = max_health
	attack_damage = roundi(float(archetype.attack_damage) * (1.0 + float(floor_steps) * FLOOR_DAMAGE_STEP))
	var floor_speed := archetype.movement_speed + float(floor_steps) * FLOOR_SPEED_STEP
	var melee_mobility := MELEE_MOBILITY_MULTIPLIER if not archetype.is_ranged else 1.0
	movement_speed = minf(floor_speed * melee_mobility, 400.0)
	_update_health_bar()
	queue_redraw()


func apply_stun(duration: float) -> void:
	if health <= 0 or duration <= 0.0:
		return
	_stun_time = maxf(_stun_time, duration)


func apply_knockback(direction: Vector2, strength: float, duration: float = 0.2) -> void:
	if health <= 0 or strength <= 0.0 or duration <= 0.0:
		return
	var knockback_direction := direction.normalized()
	if knockback_direction.length_squared() <= 0.01:
		return
	_knockback_velocity = knockback_direction * strength
	_knockback_time = maxf(_knockback_time, duration)


func weaken_for_opening_strike() -> void:
	var opening_damage := mini(30, maxi(1, max_health / 3))
	health = maxi(1, health - opening_damage)
	_update_health_bar()
	queue_redraw()


func take_damage(amount: int) -> void:
	if health <= 0 or amount <= 0:
		return
	_audio_manager.play_sfx("enemy_hit")
	health = maxi(0, health - amount)
	_update_health_bar()
	_hit_flash = 0.16
	if health == 0:
		_spawn_death_effect()
		defeated.emit("previous_self" if is_previous_self else "ordinary")
		if _animation_sprite != null and not is_previous_self:
			_death_time = 0.55
			_animation_sprite.speed_scale = 1.0
			_animation_sprite.play("death")
			$CollisionShape2D.set_deferred("disabled", true)
		else:
			queue_free()
		return
	if _animation_sprite != null and not is_previous_self:
		_play_animation("hurt")
	queue_redraw()


func _spawn_death_effect() -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	if _death_effect_frames == null:
		_death_effect_frames = SpriteFrames.new()
		_death_effect_frames.remove_animation("default")
		_death_effect_frames.add_animation("burst")
		_death_effect_frames.set_animation_speed("burst", 10.0)
		_death_effect_frames.set_animation_loop("burst", false)
		for frame_index in 6:
			var frame := AtlasTexture.new()
			frame.atlas = DEATH_EFFECT_SHEET
			frame.region = Rect2(
				Vector2(frame_index * DEATH_EFFECT_FRAME_SIZE.x, 0.0),
				DEATH_EFFECT_FRAME_SIZE
			)
			_death_effect_frames.add_frame("burst", frame)

	var effect := AnimatedSprite2D.new()
	effect.name = "EnemyDeathEffect"
	effect.sprite_frames = _death_effect_frames
	effect.animation = "burst"
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.scale = Vector2.ONE * 0.14
	effect.z_index = 3
	get_parent().add_child(effect)
	effect.global_position = global_position
	effect.animation_finished.connect(effect.queue_free)
	effect.play("burst")


func _physics_process(delta: float) -> void:
	if health <= 0:
		_death_time = maxf(0.0, _death_time - delta)
		if _death_time <= 0.0:
			queue_free()
		return
	if is_previous_self:
		_echo_vfx_ring_time = maxf(0.0, _echo_vfx_ring_time - delta)
		_echo_banner_time = maxf(0.0, _echo_banner_time - delta)
		if _echo_vfx_ring_time > 0.0 or _echo_banner_time > 0.0:
			queue_redraw()
	if _knockback_time > 0.0:
		_knockback_time = maxf(0.0, _knockback_time - delta)
		_knockback_velocity = _knockback_velocity.move_toward(
			Vector2.ZERO,
			KNOCKBACK_DECELERATION * delta
		)
	else:
		_knockback_velocity = Vector2.ZERO
	if _stun_time > 0.0:
		_stun_time = maxf(0.0, _stun_time - delta)
		velocity = _knockback_velocity
		move_and_slide()
		return
	if target == null or not is_instance_valid(target) or not target.is_alive:
		velocity = _knockback_velocity
		move_and_slide()
		_update_obstacle_draw_order()
		if is_previous_self:
			_update_previous_self_animation(delta)
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	var default_art_color := Color(0.72, 0.62, 0.92, 1.0) if is_previous_self else Color.WHITE
	_art_sprite.modulate = Color("fff3dc") if _hit_flash > 0.0 else default_art_color
	var offset := target.global_position - global_position
	var distance := offset.length()
	if distance > 0.01:
		_facing = offset.normalized()

	if is_previous_self:
		_echo_skill_cooldown = maxf(0.0, _echo_skill_cooldown - delta)
		if _echo_dash_time > 0.0:
			_step_echo_dash(delta)
			return
		if _echo_skill_windup > 0.0:
			_echo_skill_windup = maxf(0.0, _echo_skill_windup - delta)
			velocity = Vector2.ZERO
			move_and_slide()
			_update_obstacle_draw_order()
			_update_previous_self_animation(delta)
			queue_redraw()
			if _echo_skill_windup <= 0.0:
				_execute_echo_skill(_echo_active_skill)
			return

	var preferred_distance := _get_preferred_attack_distance()
	var pursuit_velocity := Vector2.ZERO
	if distance <= _get_detection_range():
		pursuit_velocity = _pursuit_movement(offset, distance, preferred_distance) * movement_speed
	if _knockback_time > 0.0:
		velocity = _knockback_velocity
	else:
		velocity = pursuit_velocity
	move_and_slide()
	_update_obstacle_draw_order()
	if is_previous_self:
		_update_previous_self_animation(delta)
		if (
			not _echo_unlocked_skills.is_empty()
			and _echo_skill_cooldown <= 0.0
			and _windup_time <= 0.0
			and distance <= 460.0
		):
			_begin_echo_skill(_choose_echo_skill(distance))
			return

	var attack_range := _get_attack_range()
	var ranged_attack := (
		(is_previous_self and _has_crossbow and distance > 120.0)
		or (not is_previous_self and archetype.is_ranged)
	)
	if distance <= attack_range and _attack_cooldown <= 0.0 and _windup_time <= 0.0:
		_begin_attack_telegraph(ranged_attack)
	if not is_previous_self and _animation_sprite != null and _hit_flash <= 0.0:
		if _windup_time > 0.0:
			_play_animation("attack")
		else:
			_play_animation("walk" if velocity.length_squared() > 0.0 else "idle")
	if _windup_time > 0.0:
		_windup_time = maxf(0.0, _windup_time - delta)
		if _windup_time <= 0.0:
			var target_offset := target.global_position - global_position
			var melee_reach := 90.0 if (not is_previous_self and archetype.archetype_id == &"abyssal_templar") else 68.0
			if _windup_is_ranged and target_offset.length() <= attack_range:
				if is_previous_self:
					_spawn_echo_projectile(target_offset.normalized())
				else:
					_spawn_enemy_projectile(target_offset.normalized())
			elif target_offset.length() <= melee_reach:
				var melee_dmg := attack_damage
				if is_previous_self:
					melee_dmg = maxi(1, roundi(float(attack_damage) * _echo_sword_mult))
				target.take_damage(melee_dmg)
			_attack_cooldown = archetype.attack_cooldown if not is_previous_self else 1.15
			_windup_is_ranged = false
	if _windup_time > 0.0:
		queue_redraw()


func _choose_echo_skill(distance: float) -> StringName:
	if _echo_unlocked_skills.is_empty():
		return &""
	var preferred_pool: Array[StringName] = []
	for skill_id in _echo_unlocked_skills:
		var is_melee_skill := skill_id in [&"rending_dash", &"spinning_blade", &"ground_impact"]
		if (distance <= 230.0 and is_melee_skill) or (distance > 165.0 and not is_melee_skill):
			preferred_pool.append(skill_id)
	var pool := preferred_pool if not preferred_pool.is_empty() else _echo_unlocked_skills
	var chosen := pool[posmod(_echo_next_skill_index, pool.size())]
	_echo_next_skill_index += 1
	return chosen


func _begin_echo_skill(skill_id: StringName) -> void:
	if skill_id == &"":
		return
	_echo_active_skill = skill_id
	_echo_skill_windup = 0.42
	_echo_banner_text = str(ECHO_SKILL_DISPLAY_NAMES.get(skill_id, "ECHO SKILL"))
	_echo_banner_time = 1.15
	_audio_manager.play_sfx("enemy_windup")
	queue_redraw()


func _execute_echo_skill(skill_id: StringName) -> void:
	if skill_id == &"" or target == null or not is_instance_valid(target):
		_echo_active_skill = &""
		return
	_echo_active_skill = skill_id
	var rank := get_echo_skill_level(skill_id)
	var bonus := maxi(0, rank - 1)
	var to_target := target.global_position - global_position
	var aim := to_target.normalized() if to_target.length_squared() > 0.01 else _facing.normalized()
	if aim.length_squared() < 0.01:
		aim = Vector2.DOWN
	_facing = aim
	_echo_last_cast_skill = skill_id
	_echo_skill_cast_count += 1

	match skill_id:
		&"rending_dash":
			_echo_dash_direction = aim
			_echo_dash_speed = 760.0
			_echo_dash_time = 0.26
			_echo_dash_hit_applied = false
			_echo_afterimage_timer = 0.0
			_trigger_echo_ring(96.0, Color("ff3b6b"))
			_audio_manager.play_sfx("skill_rending_dash")
		&"spinning_blade":
			var radius := 190.0 + float(bonus) * 12.0
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 1.25 * (1.0 + float(bonus) * 0.20)))
			_trigger_echo_ring(radius, Color("ff5c7a"))
			_audio_manager.play_sfx("skill_spinning_blade")
			if target.global_position.distance_to(global_position) <= radius:
				target.take_damage(dmg)
			_echo_active_skill = &""
		&"ground_impact":
			var radius := 185.0
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 2.0 * (1.0 + float(bonus) * 0.22)))
			_trigger_echo_ring(radius, Color("ffb357"))
			_audio_manager.play_sfx("skill_ground_impact")
			if target.global_position.distance_to(global_position) <= radius:
				target.take_damage(dmg)
			_echo_active_skill = &""
		&"phantom_vault":
			var side_sign := 1.0 if (_echo_skill_cast_count % 2 == 0) else -1.0
			_echo_dash_direction = aim.rotated(side_sign * 0.55)
			_echo_dash_speed = 680.0
			_echo_dash_time = 0.22
			_echo_dash_hit_applied = true
			_echo_afterimage_timer = 0.0
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 0.85 * (1.0 + float(bonus) * 0.20)))
			for angle_offset in [-0.16, 0.0, 0.16]:
				var bolt := _spawn_custom_projectile(
					aim.rotated(angle_offset),
					dmg,
					620.0,
					500.0,
					"EchoPhantomVaultBolt",
					0
				)
				if bolt != null:
					bolt.set_phantom_visuals()
			_trigger_echo_ring(78.0, Color("6cf2ce"))
			_audio_manager.play_sfx("skill_phantom_vault")
		&"volley":
			var bolt_count := 5 + int(bonus / 2)
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 0.58 * (1.0 + float(bonus) * 0.18)))
			var spread := 0.72
			for i in range(bolt_count):
				var frac := (float(i) / float(maxi(1, bolt_count - 1))) - 0.5
				var bolt := _spawn_custom_projectile(
					aim.rotated(frac * spread),
					dmg,
					560.0,
					500.0,
					"EchoVolleyBolt%d" % i,
					0
				)
				if bolt != null:
					bolt.set_phantom_visuals()
			_trigger_echo_ring(88.0, Color("b886ff"))
			_audio_manager.play_sfx("skill_volley")
			_echo_active_skill = &""
		&"shadow_shot":
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 2.35 * (1.0 + float(bonus) * 0.22)))
			var pierce := 1 + int(bonus / 2)
			var bolt := _spawn_custom_projectile(
				aim,
				dmg,
				780.0,
				640.0,
				"EchoShadowShotBolt",
				pierce
			)
			if bolt != null:
				bolt.set_shadow_visuals()
			_trigger_echo_ring(72.0, Color("ff174a"))
			_audio_manager.play_sfx("skill_shadow_shot")
			_echo_active_skill = &""

	_echo_skill_cooldown = maxf(2.1, 3.6 - float(bonus) * 0.24)
	_attack_cooldown = maxf(_attack_cooldown, 0.75)
	queue_redraw()


func _step_echo_dash(delta: float) -> void:
	_echo_dash_time = maxf(0.0, _echo_dash_time - delta)
	velocity = _echo_dash_direction * _echo_dash_speed
	move_and_slide()
	_update_obstacle_draw_order()
	_update_previous_self_animation(delta)
	_echo_afterimage_timer -= delta
	if _echo_afterimage_timer <= 0.0:
		_echo_afterimage_timer = 0.055
		_spawn_echo_afterimage()
	if (
		_echo_active_skill == &"rending_dash"
		and not _echo_dash_hit_applied
		and target != null
		and is_instance_valid(target)
		and target.global_position.distance_to(global_position) <= 84.0
	):
		_echo_dash_hit_applied = true
		var bonus := maxi(0, get_echo_skill_level(&"rending_dash") - 1)
		var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 1.45 * (1.0 + float(bonus) * 0.20)))
		target.take_damage(dmg)
	if _echo_dash_time <= 0.0:
		_echo_active_skill = &""
	queue_redraw()


func _spawn_echo_afterimage() -> void:
	if _animation_sprite == null or _animation_sprite.sprite_frames == null or get_parent() == null:
		return
	var tex := _animation_sprite.sprite_frames.get_frame_texture(_animation_sprite.animation, _animation_sprite.frame)
	if tex == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = tex
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.scale = _animation_sprite.scale
	ghost.global_position = global_position + _animation_sprite.position
	ghost.z_index = 1
	ghost.modulate = Color(0.88, 0.24, 0.56, 0.55) if _echo_active_skill == &"rending_dash" else Color(0.36, 0.92, 0.84, 0.55)
	get_parent().add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.22)
	tween.tween_callback(ghost.queue_free)


func _trigger_echo_ring(radius: float, color: Color) -> void:
	_echo_vfx_ring_radius = radius
	_echo_vfx_ring_color = color
	_echo_vfx_ring_duration = 0.36
	_echo_vfx_ring_time = 0.36


func _configure_previous_self_art() -> void:
	if _art_sprite.texture == null:
		push_error("The Previous Self scene is missing its supplied character artwork.")
		return
	var art_size := _art_sprite.texture.get_size()
	if art_size.y <= 0.0:
		push_error("The Previous Self character artwork has an invalid size.")
		return
	_previous_self_base_scale = PREVIOUS_SELF_RENDER_HEIGHT / art_size.y
	_art_sprite.scale = Vector2.ONE * _previous_self_base_scale
	_art_sprite.position = Vector2.ZERO
	_art_sprite.rotation = 0.0
	_art_sprite.flip_h = false
	_art_sprite.z_index = 1
	_previous_self_animation_time = 0.0
	if _animation_sprite != null:
		_animation_sprite.sprite_frames = _get_previous_self_directional_frames()
		_animation_sprite.scale = Vector2(0.95, 0.95)
		_animation_sprite.position = Vector2(0.0, -10.0)
		_animation_sprite.z_index = 1
		_animation_sprite.flip_h = false
		_animation_sprite.visible = true
		_animation_sprite.play("idle_down")
		_art_sprite.visible = false
	else:
		_art_sprite.visible = true


static func _get_previous_self_directional_frames() -> SpriteFrames:
	if _previous_self_directional_frames != null:
		return _previous_self_directional_frames
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var specs := [
		["move_down", PREVIOUS_SELF_MOVE_DOWN_SHEET, 8, 11.0, true],
		["move_left", PREVIOUS_SELF_MOVE_LEFT_SHEET, 8, 11.0, true],
		["move_right", PREVIOUS_SELF_MOVE_RIGHT_SHEET, 8, 11.0, true],
		["move_up", PREVIOUS_SELF_MOVE_UP_SHEET, 8, 11.0, true],
		["idle_down", PREVIOUS_SELF_IDLE_DOWN_SHEET, 4, 6.0, true],
		["idle_left", PREVIOUS_SELF_IDLE_LEFT_SHEET, 4, 6.0, true],
		["idle_right", PREVIOUS_SELF_IDLE_RIGHT_SHEET, 4, 6.0, true],
		["idle_up", PREVIOUS_SELF_IDLE_UP_SHEET, 4, 6.0, true],
		["attack_down", PREVIOUS_SELF_ATTACK_DOWN_SHEET, 6, 13.0, false],
		["attack_left", PREVIOUS_SELF_ATTACK_LEFT_SHEET, 6, 13.0, false],
		["attack_right", PREVIOUS_SELF_ATTACK_RIGHT_SHEET, 6, 13.0, false],
		["attack_up", PREVIOUS_SELF_ATTACK_UP_SHEET, 6, 13.0, false],
	]
	for spec in specs:
		var anim_name: String = spec[0]
		var sheet: Texture2D = spec[1]
		var frame_count: int = int(spec[2])
		var fps: float = float(spec[3])
		var should_loop: bool = bool(spec[4])
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, fps)
		frames.set_animation_loop(anim_name, should_loop)
		for i in range(frame_count):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(
				float(i) * PREVIOUS_SELF_FRAME_SIZE,
				0.0,
				PREVIOUS_SELF_FRAME_SIZE,
				PREVIOUS_SELF_FRAME_SIZE
			)
			frames.add_frame(anim_name, atlas_frame)
	_previous_self_directional_frames = frames
	return _previous_self_directional_frames


static func _get_cardinal_direction_name(dir: Vector2) -> String:
	if dir.length_squared() < 0.001:
		return "down"
	if absf(dir.x) > absf(dir.y):
		return "right" if dir.x >= 0.0 else "left"
	return "down" if dir.y >= 0.0 else "up"


func _update_previous_self_animation(delta: float) -> void:
	_previous_self_animation_time += delta
	if _animation_sprite != null and _animation_sprite.sprite_frames != null:
		var dir_vec := _echo_dash_direction if _echo_dash_time > 0.0 else (velocity if velocity.length_squared() > 4.0 else _facing)
		var dir_name := _get_cardinal_direction_name(dir_vec)
		var prefix := "idle"
		if _windup_time > 0.0 or _echo_skill_windup > 0.0 or _echo_dash_time > 0.0:
			prefix = "attack"
		elif velocity.length_squared() > 4.0:
			prefix = "move"
		var anim_name := "%s_%s" % [prefix, dir_name]
		_animation_sprite.flip_h = false
		if _animation_sprite.animation != anim_name or (prefix != "attack" and not _animation_sprite.is_playing()):
			_animation_sprite.play(anim_name)
		_animation_sprite.speed_scale = (
			clampf(velocity.length() / maxf(movement_speed, 1.0), 0.75, 1.35)
			if prefix == "move"
			else 1.0
		)
		if _hit_flash > 0.0:
			_animation_sprite.modulate = Color("fff3dc")
		elif _echo_skill_windup > 0.0 or _echo_dash_time > 0.0:
			_animation_sprite.modulate = Color("ff92b6")
		else:
			_animation_sprite.modulate = Color.WHITE
		return

	_art_sprite.flip_h = _facing.x < -0.15
	var gait := sin(_previous_self_animation_time * 12.0)
	if _windup_time > 0.0:
		_art_sprite.position = Vector2(_facing.x * 3.0, -absf(gait) * 2.0)
		_art_sprite.rotation = gait * 0.035
		_art_sprite.scale = Vector2(
			_previous_self_base_scale * (1.0 + absf(gait) * 0.015),
			_previous_self_base_scale * (1.0 - absf(gait) * 0.015)
		)
	elif velocity.length_squared() > 0.01:
		_art_sprite.position = Vector2(_facing.x * 2.0, -2.0 + absf(gait) * 3.0)
		_art_sprite.rotation = gait * 0.025
		_art_sprite.scale = Vector2(
			_previous_self_base_scale * (1.0 + gait * 0.012),
			_previous_self_base_scale * (1.0 - gait * 0.012)
		)
	else:
		_art_sprite.position = Vector2(0.0, sin(_previous_self_animation_time * 2.6) * 1.2)
		_art_sprite.rotation = 0.0
		_art_sprite.scale = Vector2.ONE * _previous_self_base_scale


func _update_obstacle_draw_order() -> void:
	var obstacle_container := get_node_or_null("../../WorldGeometry/Obstacles") as Node2D
	if obstacle_container == null:
		z_index = 2
		return

	var closest_depth_distance := INF
	var draw_behind_obstacle := false
	for obstacle_node in obstacle_container.get_children():
		var obstacle := obstacle_node as StaticBody2D
		if obstacle == null:
			continue
		var collision := obstacle.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if collision == null or collision.disabled or not (collision.shape is RectangleShape2D):
			continue
		var shape := collision.shape as RectangleShape2D
		var depth_y := obstacle.global_position.y + collision.position.y
		var local_position := global_position - obstacle.global_position
		if absf(local_position.x) > shape.size.x * 0.5 + 24.0:
			continue
		if absf(local_position.y - collision.position.y) > shape.size.y * 0.5 + 48.0:
			continue
		var depth_distance := absf(global_position.y - depth_y)
		if depth_distance < closest_depth_distance:
			closest_depth_distance = depth_distance
			draw_behind_obstacle = global_position.y < depth_y

	z_index = 0 if draw_behind_obstacle else 2


func _begin_attack_telegraph(ranged_attack: bool) -> void:
	_windup_time = 0.34
	_windup_is_ranged = ranged_attack
	if not is_previous_self and _animation_sprite != null:
		_play_animation("attack")
	_audio_manager.play_sfx("enemy_windup")


func _configure_animation() -> void:
	if _animation_sprite == null:
		push_error("The ordinary enemy scene is missing its Animation sprite.")
		return
	if archetype == null or not ENEMY_ANIMATION_PROFILES.has(archetype.animation_profile):
		push_error("An ordinary enemy archetype references an unknown animation profile.")
		return
	var animation_profile: Dictionary = ENEMY_ANIMATION_PROFILES[archetype.animation_profile]
	if not _animation_frames.has(archetype.animation_profile):
		if bool(animation_profile.get("strip_mode", false)):
			_animation_frames[archetype.animation_profile] = _build_strip_animations(animation_profile)
		else:
			_animation_frames[archetype.animation_profile] = _build_animations(
				animation_profile["sheet"],
				animation_profile["layout"]
			)
	_animation_sprite.sprite_frames = _animation_frames[archetype.animation_profile] as SpriteFrames
	_animation_sprite.scale = Vector2.ONE * maxf(float(animation_profile["scale"]), 0.46)
	_animation_sprite.z_index = 1
	_animation_sprite.visible = true
	_art_sprite.visible = false
	if _mob_health_bar != null and animation_profile.has("health_bar_y"):
		_mob_health_bar.position.y = float(animation_profile["health_bar_y"])
	_play_animation("idle")


func _build_strip_animations(animation_profile: Dictionary) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var frame_size := float(animation_profile.get("frame_size", FLOOR_10_ELITE_FRAME_SIZE))
	var sheets: Dictionary = animation_profile.get("sheets", {})
	for animation_name in sheets:
		var spec: Dictionary = sheets[animation_name]
		var sheet: Texture2D = spec["sheet"]
		var frame_count: int = int(spec["frames"])
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, float(spec["speed"]))
		frames.set_animation_loop(animation_name, bool(spec["loop"]))
		for i in range(frame_count):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(
				float(i) * frame_size,
				0.0,
				frame_size,
				frame_size
			)
			frames.add_frame(animation_name, atlas_frame)
	return frames


func _build_animations(sheet: Texture2D, animation_layout: Dictionary) -> SpriteFrames:
	var frames := SpriteFrames.new()
	for animation_name in animation_layout:
		var layout: Dictionary = animation_layout[animation_name]
		var centers: Array = layout["centers"]
		var widths: Array = layout["widths"]
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, float(layout["speed"]))
		frames.set_animation_loop(animation_name, animation_name != "attack" and animation_name != "hurt")
		for frame_index in centers.size():
			var frame_width := float(widths[frame_index])
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(
				float(centers[frame_index]) - frame_width * 0.5,
				float(layout["y"]),
				frame_width,
				float(layout["height"])
			)
			frames.add_frame(animation_name, atlas_frame)
	return frames


func _play_animation(animation_name: String) -> void:
	if _animation_sprite == null or _animation_sprite.sprite_frames == null:
		return
	if _animation_sprite.animation != animation_name or not _animation_sprite.is_playing():
		_animation_sprite.play(animation_name)
	_animation_sprite.speed_scale = (
		clampf(velocity.length() / maxf(movement_speed, 1.0), 0.65, 1.3)
		if animation_name == "walk"
		else 1.0
	)
	_animation_sprite.flip_h = _facing.x < -0.15
	_animation_sprite.modulate = Color("fff3dc") if _hit_flash > 0.0 else Color.WHITE


func _pursuit_movement(offset: Vector2, distance: float, preferred_distance: float) -> Vector2:
	if distance > preferred_distance:
		return offset.normalized()
	return Vector2.ZERO


func _get_detection_range() -> float:
	if is_previous_self and _has_crossbow:
		return ECHO_RANGED_RANGE
	return archetype.detection_range


func _get_attack_range() -> float:
	if is_previous_self and _has_crossbow:
		return ECHO_RANGED_RANGE
	return archetype.attack_range


func _get_preferred_attack_distance() -> float:
	if is_previous_self and _has_crossbow:
		return ECHO_RANGED_PREFERRED_DISTANCE
	return archetype.preferred_attack_distance


func _spawn_enemy_projectile(direction: Vector2) -> void:
	if archetype != null and archetype.archetype_id == &"soul_reaper":
		for angle_offset in [-0.16, 0.0, 0.16]:
			var bolt := _spawn_custom_projectile(
				direction.rotated(angle_offset),
				attack_damage,
				540.0,
				_get_attack_range(),
				"SoulReaperProjectile",
				0
			)
			if bolt != null:
				bolt.set_phantom_visuals()
		return
	_spawn_projectile(direction, "DungeonArcherProjectile", _get_attack_range())


func _spawn_echo_projectile(direction: Vector2) -> void:
	var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult))
	_spawn_custom_projectile(direction, dmg, 560.0, ECHO_RANGED_RANGE, "PreviousSelfProjectile", 0)


func _spawn_projectile(direction: Vector2, projectile_name: String, projectile_range: float) -> void:
	_spawn_custom_projectile(direction, attack_damage, 560.0, projectile_range, projectile_name, 0)


func _spawn_custom_projectile(
	direction: Vector2,
	projectile_damage: int,
	projectile_speed: float,
	projectile_range: float,
	projectile_name: String,
	pierce_count: int
) -> CrossbowProjectile:
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return null
	var projectile := pool.spawn(
		get_parent(),
		direction,
		projectile_damage,
		projectile_speed,
		projectile_range,
		projectile_name,
		&"player",
		pierce_count
	)
	if projectile != null:
		projectile.global_position = global_position + direction.normalized() * 24.0
	return projectile


func _draw() -> void:
	if _windup_time > 0.0:
		draw_arc(Vector2.ZERO, 45.0, -PI * 0.5, PI * 0.8, 24, Color("ffc06e"), 3.0, true)
	if is_previous_self and _echo_skill_windup > 0.0:
		draw_arc(Vector2.ZERO, 52.0, 0.0, TAU, 32, Color("ff3b6b"), 3.2, true)
	if is_previous_self and _echo_vfx_ring_time > 0.0 and _echo_vfx_ring_duration > 0.0:
		var progress := 1.0 - (_echo_vfx_ring_time / _echo_vfx_ring_duration)
		var ring_r := lerpf(24.0, _echo_vfx_ring_radius, progress)
		var ring_col := _echo_vfx_ring_color
		ring_col.a = (1.0 - progress) * 0.85
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 36, ring_col, 4.0, true)

	var font := ThemeDB.fallback_font
	var name_text := echo_label if is_previous_self else archetype.display_name
	var is_floor10_elite := not is_previous_self and archetype != null and archetype.archetype_id in [&"abyssal_templar", &"soul_reaper"]
	var name_y := -109.0 if is_previous_self else (-106.0 if is_floor10_elite else -81.0)
	var name_col := Color("ffd99e") if is_floor10_elite else Color("f3e5d7")
	draw_string(font, Vector2(-72, name_y), name_text, HORIZONTAL_ALIGNMENT_CENTER, 144, 10, name_col)
	if is_previous_self and _echo_banner_time > 0.0 and not _echo_banner_text.is_empty():
		var banner_col := Color("ff6c8e")
		banner_col.a = clampf(_echo_banner_time / 0.35, 0.0, 1.0)
		draw_string(font, Vector2(-84, name_y - 16.0), _echo_banner_text, HORIZONTAL_ALIGNMENT_CENTER, 168, 10, banner_col)


func _update_health_bar() -> void:
	if is_instance_valid(_mob_health_bar):
		_mob_health_bar.set_health(health, max_health)
