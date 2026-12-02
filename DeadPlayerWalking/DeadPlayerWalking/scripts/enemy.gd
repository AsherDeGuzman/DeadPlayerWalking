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
const MOB_LEAP_IMPACT_VFX_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Mob Skills/Mob Leap Impact VFX Sheet.png")
const MOB_CHARGED_ARROW_VFX_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Mob Skills/Mob Charged Arrow VFX Sheet.png")
const MOB_LEAP_INDICATOR_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Indicators/Leap Target Indicator Sheet.png")
const MOB_SHOT_INDICATOR_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Indicators/Charged Shot Sightline Sheet.png")
const MOB_LEAP_COOLDOWN := 4.8
const MOB_LEAP_WINDUP := 0.54
const MOB_LEAP_DURATION := 0.32
const MOB_LEAP_MIN_RANGE := 100.0
const MOB_LEAP_MAX_RANGE := 330.0
const MOB_LEAP_IMPACT_RADIUS := 74.0
const MOB_CHARGED_ARROW_COOLDOWN := 5.0
const MOB_CHARGED_ARROW_WINDUP := 0.85
const MOB_CHARGED_ARROW_MIN_RANGE := 115.0
const MOB_CHARGED_ARROW_MAX_RANGE := 460.0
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
const NAV_REPATH_INTERVAL := 0.22
const NAV_WAYPOINT_REACH := 22.0
const NAV_GOAL_SHIFT_THRESHOLD_SQ := 2304.0
const SEPARATION_RADIUS := 48.0
const SEPARATION_WEIGHT := 0.72
const STUCK_CHECK_INTERVAL := 0.30
const STUCK_MIN_PROGRESS := 8.0

static var _animation_frames: Dictionary = {}
static var _previous_self_directional_frames: SpriteFrames
static var _death_effect_frames: SpriteFrames
static var _mob_skill_vfx_frames: SpriteFrames
static var _mob_indicator_frames: SpriteFrames

var target: RunnerController
var _audio_manager: GameAudioManager
var _animation_sprite: AnimatedSprite2D
var max_health: int = 42
var health: int = 42
var attack_damage: int = 8
var movement_speed: float = 92.0
var difficulty_id: String = DifficultyCatalog.DEFAULT_DIFFICULTY
var echo_label: String = "PREVIOUS SELF"

var _has_crossbow := false
var _echo_class := "swordsman"
var _windup_time := 0.0
var _windup_is_ranged := false
var _attack_cooldown := 0.7
var _effective_attack_cooldown := 0.7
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

var _mob_skill_cooldown := 2.4
var _mob_skill_active: StringName = &""
var _mob_skill_windup := 0.0
var _mob_skill_windup_duration := 0.54
var _mob_skill_target_pos := Vector2.ZERO
var _mob_skill_aim_dir := Vector2.DOWN
var _mob_leap_time := 0.0
var _mob_leap_start := Vector2.ZERO
var _mob_leap_saved_mask := 6
var _mob_skill_cast_count := 0
var _mob_indicator_sprite: AnimatedSprite2D

var _parent_room: DungeonRoom
var _nav_path: PackedVector2Array = PackedVector2Array()
var _nav_waypoint_index := 0
var _nav_repath_timer := 0.0
var _nav_last_goal := Vector2.ZERO
var _stuck_timer := 0.0
var _stuck_last_position := Vector2.ZERO
var _unstuck_time := 0.0
var _unstuck_sign := 1.0
var _flank_sign := 1.0

@onready var _art_sprite := $Art as Sprite2D
@onready var _mob_health_bar := get_node_or_null("MobHealthBar") as MobHealthBar


func _ready() -> void:
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_animation_sprite = get_node_or_null("Animation") as AnimatedSprite2D
	_flank_sign = -1.0 if (get_instance_id() % 2 == 0) else 1.0
	_unstuck_sign = _flank_sign
	_stuck_last_position = global_position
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
	_reset_navigation_state()
	if not is_previous_self:
		max_health = archetype.maximum_health
		health = max_health
		attack_damage = archetype.attack_damage
		movement_speed = archetype.movement_speed
		_knockback_time = 0.0
		_knockback_velocity = Vector2.ZERO
		_effective_attack_cooldown = archetype.attack_cooldown
		_attack_cooldown = _effective_attack_cooldown
		_has_crossbow = false
		_mob_skill_active = &""
		_mob_skill_windup = 0.0
		_mob_leap_time = 0.0
		_mob_skill_cast_count = 0
		_mob_skill_cooldown = 2.0 + float(get_instance_id() % 5) * 0.35
		if _animation_sprite != null:
			_animation_sprite.position = Vector2.ZERO
		_update_health_bar()
		queue_redraw()
		return

	echo_label = str(record.get("label", "PREVIOUS SELF"))
	_echo_class = str(record.get("player_class", "swordsman"))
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


func configure_for_floor(
	floor_number: int,
	_room_entry_count: int = 0,
	run_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> void:
	if is_previous_self:
		return
	difficulty_id = DifficultyCatalog.normalize_difficulty(run_difficulty)
	var ddef := DifficultyCatalog.get_difficulty_def(difficulty_id)
	var hp_mult := float(ddef.get("mob_health_mult", 1.0))
	var dmg_mult := float(ddef.get("mob_damage_mult", 1.0))
	var spd_mult := float(ddef.get("mob_speed_mult", 1.0))
	var cd_mult := float(ddef.get("mob_cooldown_mult", 1.0))
	var floor_steps := maxi(0, floor_number - 1)
	var base_hp := float(archetype.maximum_health) * hp_mult
	var base_dmg := float(archetype.attack_damage) * dmg_mult
	var base_speed := archetype.movement_speed * spd_mult
	max_health = maxi(1, roundi(base_hp * (1.0 + float(floor_steps) * FLOOR_HEALTH_STEP)))
	health = max_health
	attack_damage = maxi(1, roundi(base_dmg * (1.0 + float(floor_steps) * FLOOR_DAMAGE_STEP)))
	var floor_speed := base_speed + float(floor_steps) * FLOOR_SPEED_STEP * spd_mult
	var melee_mobility := MELEE_MOBILITY_MULTIPLIER if not archetype.is_ranged else 1.0
	movement_speed = minf(floor_speed * melee_mobility, 420.0)
	_effective_attack_cooldown = maxf(0.35, archetype.attack_cooldown * cd_mult)
	_attack_cooldown = _effective_attack_cooldown
	_update_health_bar()
	queue_redraw()


func apply_stun(duration: float) -> void:
	if health <= 0 or duration <= 0.0:
		return
	var was_stunned := _stun_time > 0.0
	_stun_time = maxf(_stun_time, duration)
	_cancel_mob_skill()
	if not was_stunned:
		_spawn_damage_popup("STUNNED!", Color("8ce8ff"), 11)


func _cancel_mob_skill() -> void:
	if _mob_leap_time > 0.0:
		collision_mask = _mob_leap_saved_mask
	_mob_skill_active = &""
	_mob_skill_windup = 0.0
	_mob_leap_time = 0.0
	_hide_mob_indicator()
	if _animation_sprite != null and not is_previous_self:
		_animation_sprite.position = Vector2.ZERO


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
	var is_heavy := amount >= 16
	_spawn_damage_popup(
		"-%d" % amount,
		Color("ffd86e") if is_heavy else Color("f8f0ea"),
		15 if is_heavy else 12
	)
	if health == 0:
		_cancel_mob_skill()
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


func _spawn_damage_popup(text: String, tint: Color, font_size: int = 12) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var popup := Label.new()
	popup.name = "DamagePopup"
	popup.text = text
	popup.z_index = 14
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var jitter_x := randf_range(-14.0, 14.0)
	var base_y := -96.0 if is_previous_self else -72.0
	popup.global_position = global_position + Vector2(-44.0 + jitter_x, base_y)
	popup.size = Vector2(88.0, 22.0)
	popup.add_theme_font_size_override("font_size", font_size)
	popup.add_theme_color_override("font_color", tint)
	popup.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.03, 0.96))
	popup.add_theme_constant_override("shadow_offset_x", 1)
	popup.add_theme_constant_override("shadow_offset_y", 1)
	get_parent().add_child(popup)
	var tw := popup.create_tween()
	tw.set_parallel(true)
	tw.tween_property(popup, "global_position:y", popup.global_position.y - 34.0, 0.58).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(popup, "modulate:a", 0.0, 0.58).set_delay(0.18)
	tw.chain().tween_callback(popup.queue_free)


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
	else:
		_mob_skill_cooldown = maxf(0.0, _mob_skill_cooldown - delta)
		if _mob_leap_time > 0.0:
			_step_mob_leap(delta)
			return
		if _mob_skill_windup > 0.0:
			_step_mob_skill_windup(delta)
			return

	var room := _get_parent_room()
	var has_los := room == null or room.has_clear_corridor(global_position, target.global_position, 8.0)
	var is_ranged_mode := (is_previous_self and _has_crossbow) or (not is_previous_self and archetype.is_ranged)
	var preferred_distance := _get_preferred_attack_distance()
	var pursuit_velocity := Vector2.ZERO
	if distance <= _get_detection_range():
		pursuit_velocity = _compute_navigation_velocity(
			offset,
			distance,
			preferred_distance,
			is_ranged_mode,
			has_los,
			delta
		)
	if _knockback_time > 0.0:
		velocity = _knockback_velocity
	else:
		velocity = velocity.move_toward(pursuit_velocity, maxf(movement_speed * 9.5, 420.0) * delta)
	move_and_slide()
	if not has_los and velocity.length_squared() > 25.0 and _windup_time <= 0.0:
		_facing = velocity.normalized()
	_update_obstacle_draw_order()
	if is_previous_self:
		_update_previous_self_animation(delta)
		if (
			not _echo_unlocked_skills.is_empty()
			and _echo_skill_cooldown <= 0.0
			and _windup_time <= 0.0
			and distance <= 460.0
			and has_los
		):
			_begin_echo_skill(_choose_echo_skill(distance))
			return
	elif _mob_skill_cooldown <= 0.0 and _windup_time <= 0.0 and has_los:
		if not archetype.is_ranged and distance >= MOB_LEAP_MIN_RANGE and distance <= MOB_LEAP_MAX_RANGE:
			begin_mob_skill()
			return
		elif archetype.is_ranged and distance >= MOB_CHARGED_ARROW_MIN_RANGE and distance <= MOB_CHARGED_ARROW_MAX_RANGE:
			begin_mob_skill()
			return

	var attack_range := _get_attack_range()
	var ranged_attack := (
		(is_previous_self and _has_crossbow and distance > 120.0)
		or (not is_previous_self and archetype.is_ranged)
	)
	var can_attack := distance <= attack_range and (not ranged_attack or has_los)
	if can_attack and _attack_cooldown <= 0.0 and _windup_time <= 0.0:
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
			_attack_cooldown = _effective_attack_cooldown if not is_previous_self else 1.15
			_windup_is_ranged = false
	if _windup_time > 0.0:
		queue_redraw()


func begin_mob_skill() -> bool:
	if is_previous_self or target == null or not is_instance_valid(target) or archetype == null:
		return false
	var target_pos := target.global_position
	var room := _get_parent_room()
	if not archetype.is_ranged:
		_mob_skill_active = &"melee_leap"
		_mob_skill_windup_duration = MOB_LEAP_WINDUP
		_mob_skill_windup = MOB_LEAP_WINDUP
		if room != null:
			target_pos = room.to_global(room.clamp_point_to_playable_area(room.to_local(target_pos), 36.0))
		_mob_skill_target_pos = target_pos
		var to_dest := target_pos - global_position
		_mob_skill_aim_dir = to_dest.normalized() if to_dest.length_squared() > 0.01 else _facing
	else:
		_mob_skill_active = &"charged_arrow"
		_mob_skill_windup_duration = MOB_CHARGED_ARROW_WINDUP
		_mob_skill_windup = MOB_CHARGED_ARROW_WINDUP
		_mob_skill_target_pos = target_pos
		var to_aim := target_pos - global_position
		_mob_skill_aim_dir = to_aim.normalized() if to_aim.length_squared() > 0.01 else _facing
	_facing = _mob_skill_aim_dir
	_windup_time = 0.0
	if _animation_sprite != null:
		_play_animation("attack")
	if _audio_manager != null:
		_audio_manager.play_sfx("enemy_windup")
	_update_mob_indicator(0.0)
	queue_redraw()
	return true


func _ensure_mob_indicator() -> AnimatedSprite2D:
	if is_instance_valid(_mob_indicator_sprite):
		return _mob_indicator_sprite
	if not is_inside_tree():
		return null
	if _mob_indicator_frames == null:
		_mob_indicator_frames = SpriteFrames.new()
		if _mob_indicator_frames.has_animation("default"):
			_mob_indicator_frames.remove_animation("default")
		var ind_specs := [
			{"name": "leap", "tex": MOB_LEAP_INDICATOR_SHEET, "w": 256.0, "h": 256.0, "fps": 14.0},
			{"name": "shot", "tex": MOB_SHOT_INDICATOR_SHEET, "w": 384.0, "h": 128.0, "fps": 14.0},
		]
		for spec in ind_specs:
			var aname := str(spec["name"])
			var tex := spec["tex"] as Texture2D
			var fw := float(spec["w"])
			var fh := float(spec["h"])
			_mob_indicator_frames.add_animation(aname)
			_mob_indicator_frames.set_animation_speed(aname, float(spec["fps"]))
			_mob_indicator_frames.set_animation_loop(aname, true)
			for i in range(10):
				var atlas := AtlasTexture.new()
				atlas.atlas = tex
				atlas.region = Rect2(float(i) * fw, 0.0, fw, fh)
				_mob_indicator_frames.add_frame(aname, atlas)
	_mob_indicator_sprite = AnimatedSprite2D.new()
	_mob_indicator_sprite.name = "MobSkillIndicator"
	_mob_indicator_sprite.sprite_frames = _mob_indicator_frames
	_mob_indicator_sprite.visible = false
	_mob_indicator_sprite.z_index = 1
	add_child(_mob_indicator_sprite)
	return _mob_indicator_sprite


func _update_mob_indicator(progress: float) -> void:
	var ind := _ensure_mob_indicator()
	if ind == null or _mob_skill_active == &"":
		return
	var frame_idx := clampi(int(progress * 9.99), 0, 9)
	ind.visible = true
	if _mob_skill_active == &"melee_leap":
		ind.animation = "leap"
		ind.frame = frame_idx
		ind.global_position = _mob_skill_target_pos
		ind.rotation = 0.0
		ind.scale = Vector2.ONE * (MOB_LEAP_IMPACT_RADIUS / 106.0)
		ind.modulate = Color(1.0, 0.92, 0.90, 0.88)
	elif _mob_skill_active == &"charged_arrow":
		ind.animation = "shot"
		ind.frame = frame_idx
		var dist := clampf(global_position.distance_to(_mob_skill_target_pos), 140.0, 440.0)
		ind.position = _mob_skill_aim_dir * (dist * 0.5)
		ind.rotation = _mob_skill_aim_dir.angle()
		ind.scale = Vector2(dist / 352.0, 0.56)
		ind.modulate = Color(1.0, 0.90, 0.82, 0.92)


func _hide_mob_indicator() -> void:
	if is_instance_valid(_mob_indicator_sprite):
		_mob_indicator_sprite.visible = false


func get_active_mob_skill() -> StringName:
	return _mob_skill_active


func get_mob_skill_cast_count() -> int:
	return _mob_skill_cast_count


func _step_mob_skill_windup(delta: float) -> void:
	_mob_skill_windup = maxf(0.0, _mob_skill_windup - delta)
	velocity = Vector2.ZERO
	move_and_slide()
	_update_obstacle_draw_order()
	if _animation_sprite != null:
		_animation_sprite.flip_h = _mob_skill_aim_dir.x < -0.15
		_animation_sprite.modulate = Color("ffd29c") if _mob_skill_active == &"melee_leap" else Color("ff9282")
	var progress := 1.0 - (_mob_skill_windup / maxf(_mob_skill_windup_duration, 0.01))
	_update_mob_indicator(progress)
	queue_redraw()
	if _mob_skill_windup <= 0.0:
		if _mob_skill_active == &"melee_leap":
			_mob_leap_start = global_position
			_mob_leap_time = MOB_LEAP_DURATION
			_mob_leap_saved_mask = collision_mask
			collision_mask = 4
			_mob_skill_cast_count += 1
			if _audio_manager != null:
				_audio_manager.play_sfx("dash")
		elif _mob_skill_active == &"charged_arrow":
			_execute_charged_arrow()


func _step_mob_leap(delta: float) -> void:
	_mob_leap_time = maxf(0.0, _mob_leap_time - delta)
	var progress := 1.0 - (_mob_leap_time / maxf(MOB_LEAP_DURATION, 0.01))
	global_position = _mob_leap_start.lerp(_mob_skill_target_pos, progress)
	if _animation_sprite != null:
		_animation_sprite.position = Vector2(0.0, -sin(progress * PI) * 62.0)
		_animation_sprite.modulate = Color("ffe0b2")
	_update_obstacle_draw_order()
	_update_mob_indicator(1.0)
	queue_redraw()
	if _mob_leap_time <= 0.0:
		_hide_mob_indicator()
		global_position = _mob_skill_target_pos
		collision_mask = _mob_leap_saved_mask
		if _animation_sprite != null:
			_animation_sprite.position = Vector2.ZERO
			_animation_sprite.modulate = Color.WHITE
		_spawn_mob_skill_vfx("leap_impact", global_position, 0.0, Vector2.ONE * 0.68)
		if _audio_manager != null:
			_audio_manager.play_sfx("skill_ground_impact")
		if target != null and is_instance_valid(target) and target.global_position.distance_to(global_position) <= MOB_LEAP_IMPACT_RADIUS:
			target.take_damage(maxi(1, roundi(float(attack_damage) * 1.35)))
		_mob_skill_active = &""
		_mob_skill_cooldown = MOB_LEAP_COOLDOWN
		_attack_cooldown = maxf(_attack_cooldown, 0.85)


func _execute_charged_arrow() -> void:
	_hide_mob_indicator()
	_mob_skill_cast_count += 1
	var dir := _mob_skill_aim_dir.normalized() if _mob_skill_aim_dir.length_squared() > 0.01 else _facing.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.DOWN
	_spawn_mob_skill_vfx("charged_arrow", global_position + dir * 34.0, dir.angle(), Vector2.ONE * 0.65)
	var dmg := maxi(1, roundi(float(attack_damage) * 1.6))
	var bolt := _spawn_custom_projectile(dir, dmg, 840.0, 620.0, "ChargedArrowProjectile", 0)
	if bolt != null and bolt.has_method("set_projectile_style"):
		bolt.call("set_projectile_style", "ember_bolt", 1.18)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_quick_draw")
	if _animation_sprite != null:
		_animation_sprite.modulate = Color.WHITE
	_mob_skill_active = &""
	_mob_skill_cooldown = MOB_CHARGED_ARROW_COOLDOWN
	_attack_cooldown = maxf(_attack_cooldown, 0.9)


func _spawn_mob_skill_vfx(anim_name: String, world_pos: Vector2, rot: float, vfx_scale: Vector2) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	if _mob_skill_vfx_frames == null:
		_mob_skill_vfx_frames = SpriteFrames.new()
		if _mob_skill_vfx_frames.has_animation("default"):
			_mob_skill_vfx_frames.remove_animation("default")
		var specs := [
			{"name": "leap_impact", "tex": MOB_LEAP_IMPACT_VFX_SHEET, "w": 256.0, "h": 256.0, "fps": 24.0},
			{"name": "charged_arrow", "tex": MOB_CHARGED_ARROW_VFX_SHEET, "w": 256.0, "h": 160.0, "fps": 25.0},
		]
		for spec in specs:
			var n: String = spec["name"]
			_mob_skill_vfx_frames.add_animation(n)
			_mob_skill_vfx_frames.set_animation_speed(n, float(spec["fps"]))
			_mob_skill_vfx_frames.set_animation_loop(n, false)
			for i in range(16):
				var frame := AtlasTexture.new()
				frame.atlas = spec["tex"] as Texture2D
				frame.region = Rect2(float(i) * float(spec["w"]), 0.0, float(spec["w"]), float(spec["h"]))
				_mob_skill_vfx_frames.add_frame(n, frame)
	var fx := AnimatedSprite2D.new()
	fx.name = "MobSkillVfx"
	fx.sprite_frames = _mob_skill_vfx_frames
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fx.scale = vfx_scale
	fx.rotation = rot
	fx.z_index = 3
	var bloom_mat := CanvasItemMaterial.new()
	bloom_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var bloom := AnimatedSprite2D.new()
	bloom.name = "AdditiveBloom"
	bloom.sprite_frames = _mob_skill_vfx_frames
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.material = bloom_mat
	bloom.scale = Vector2.ONE * 1.14
	bloom.modulate = Color(1.0, 1.0, 1.0, 0.50)
	bloom.z_index = 1
	fx.add_child(bloom)
	get_parent().add_child(fx)
	fx.global_position = world_pos
	fx.animation_finished.connect(fx.queue_free)
	fx.play(anim_name)
	bloom.play(anim_name)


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
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 1.10 * (1.0 + float(bonus) * 0.12)))
			_trigger_echo_ring(radius, Color("ff5c7a"))
			_audio_manager.play_sfx("skill_spinning_blade")
			if target.global_position.distance_to(global_position) <= radius:
				target.take_damage(dmg)
			_echo_active_skill = &""
		&"ground_impact":
			var radius := 185.0
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 1.95 * (1.0 + float(bonus) * 0.14)))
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
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 0.72 * (1.0 + float(bonus) * 0.12)))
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
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 0.48 * (1.0 + float(bonus) * 0.12)))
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
			var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult * 2.4 * (1.0 + float(bonus) * 0.14)))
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
		var dmg := maxi(1, roundi(float(attack_damage) * _echo_sword_mult * 1.25 * (1.0 + float(bonus) * 0.12)))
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


func _reset_navigation_state() -> void:
	_nav_path = PackedVector2Array()
	_nav_waypoint_index = 0
	_nav_repath_timer = 0.0
	_nav_last_goal = Vector2.ZERO
	_stuck_timer = 0.0
	_stuck_last_position = global_position
	_unstuck_time = 0.0


func _get_parent_room() -> DungeonRoom:
	if _parent_room != null and is_instance_valid(_parent_room):
		return _parent_room
	var cursor: Node = get_parent()
	while cursor != null:
		if cursor is DungeonRoom:
			_parent_room = cursor as DungeonRoom
			return _parent_room
		cursor = cursor.get_parent()
	return null


func _get_navigation_clearance() -> float:
	if is_previous_self:
		return 20.0
	if archetype != null and archetype.archetype_id in [&"abyssal_templar", &"soul_reaper"]:
		return 20.0
	return 16.0


func get_navigation_path() -> PackedVector2Array:
	return _nav_path


func _compute_navigation_velocity(
	offset: Vector2,
	distance: float,
	preferred_distance: float,
	is_ranged_mode: bool,
	has_los: bool,
	delta: float
) -> Vector2:
	_nav_repath_timer = maxf(0.0, _nav_repath_timer - delta)
	_unstuck_time = maxf(0.0, _unstuck_time - delta)

	var desired_dir := Vector2.ZERO
	var speed_scale := 1.0
	var room := _get_parent_room()

	if is_ranged_mode and has_los and distance < preferred_distance * 0.58:
		# Smoothly kite back and slightly laterally when the player rushes a ranged mob
		var away := (-offset / maxf(distance, 1.0))
		var kite_target := global_position + away * 120.0 + away.orthogonal() * _flank_sign * 68.0
		if room != null:
			kite_target = room.to_global(room.clamp_point_to_playable_area(room.to_local(kite_target), 36.0))
			if kite_target.distance_to(global_position) < 28.0:
				var lateral := global_position + away.orthogonal() * _flank_sign * 110.0
				kite_target = room.to_global(room.clamp_point_to_playable_area(room.to_local(lateral), 36.0))
		desired_dir = _follow_room_path(kite_target, delta, false)
		speed_scale = 0.85
	elif (not has_los) or distance > preferred_distance:
		# Pathfind around obstacles/corners to reach preferred distance AND establish clear LOS
		desired_dir = _follow_room_path(target.global_position, delta, not is_ranged_mode and has_los)
	else:
		_nav_path = PackedVector2Array()
		_nav_waypoint_index = 0
		_stuck_timer = 0.0
		_stuck_last_position = global_position

	var separation := _compute_separation_vector()
	if desired_dir.length_squared() > 0.01:
		# Track progress to prevent mobs from ever wedging on pillars, walls, or teammates
		_stuck_timer += delta
		if _stuck_timer >= STUCK_CHECK_INTERVAL:
			var moved := global_position.distance_to(_stuck_last_position)
			_stuck_last_position = global_position
			_stuck_timer = 0.0
			if moved < STUCK_MIN_PROGRESS:
				_unstuck_sign = -_unstuck_sign
				_unstuck_time = 0.36
				_nav_repath_timer = 0.0
		if _unstuck_time > 0.0:
			desired_dir = (desired_dir + desired_dir.orthogonal() * _unstuck_sign * 0.78).normalized()
		if separation.length_squared() > 0.001:
			desired_dir = (desired_dir + separation * SEPARATION_WEIGHT).normalized()
		return desired_dir * movement_speed * speed_scale

	if separation.length_squared() > 0.04:
		return separation.normalized() * movement_speed * 0.45
	return Vector2.ZERO


func _follow_room_path(goal_world: Vector2, _delta: float, allow_flank: bool) -> Vector2:
	var room := _get_parent_room()
	var clearance := _get_navigation_clearance()
	if room == null:
		var direct := goal_world - global_position
		return direct.normalized() if direct.length_squared() > 0.01 else Vector2.ZERO

	if _unstuck_time <= 0.0 and room.has_clear_corridor(global_position, goal_world, clearance):
		_nav_path = PackedVector2Array()
		_nav_waypoint_index = 0
		var to_goal := goal_world - global_position
		var dist := to_goal.length()
		if dist <= 1.0:
			return Vector2.ZERO
		var dir := to_goal / dist
		if allow_flank and dist > 92.0 and dist < 340.0:
			dir = (dir + dir.orthogonal() * _flank_sign * 0.16).normalized()
		return dir

	var needs_repath := (
		_nav_path.is_empty()
		or _nav_waypoint_index >= _nav_path.size()
		or _nav_repath_timer <= 0.0
		or _nav_last_goal.distance_squared_to(goal_world) > NAV_GOAL_SHIFT_THRESHOLD_SQ
	)
	if needs_repath:
		_nav_path = room.find_navigation_path(global_position, goal_world, clearance)
		_nav_waypoint_index = 0
		_nav_repath_timer = NAV_REPATH_INTERVAL
		_nav_last_goal = goal_world

	while _nav_waypoint_index < _nav_path.size() - 1:
		var wp := _nav_path[_nav_waypoint_index]
		if global_position.distance_to(wp) <= NAV_WAYPOINT_REACH:
			_nav_waypoint_index += 1
			continue
		var next_wp := _nav_path[_nav_waypoint_index + 1]
		if room.has_clear_corridor(global_position, next_wp, clearance):
			_nav_waypoint_index += 1
			continue
		break

	if _nav_waypoint_index < _nav_path.size():
		var steer := _nav_path[_nav_waypoint_index] - global_position
		if steer.length_squared() > 4.0:
			return steer.normalized()

	var fallback := goal_world - global_position
	return fallback.normalized() if fallback.length_squared() > 0.01 else Vector2.ZERO


func _compute_separation_vector() -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	var push := Vector2.ZERO
	var radius_sq := SEPARATION_RADIUS * SEPARATION_RADIUS
	for node in get_tree().get_nodes_in_group("enemies"):
		if node == self or not is_instance_valid(node) or not (node is Node2D):
			continue
		var other := node as Node2D
		if not other.visible or int(other.get("health")) <= 0:
			continue
		var diff := global_position - other.global_position
		var dist_sq := diff.length_squared()
		if dist_sq <= 0.001:
			push += Vector2(_flank_sign, 0.35).normalized()
		elif dist_sq < radius_sq:
			var dist := sqrt(dist_sq)
			var strength := (SEPARATION_RADIUS - dist) / SEPARATION_RADIUS
			push += (diff / dist) * strength
	if push.length_squared() > 1.0:
		push = push.normalized()
	return push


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
				if bolt.has_method("set_projectile_style"):
					bolt.call("set_projectile_style", "soul_wisp", 1.05)
				else:
					bolt.set_phantom_visuals()
		return
	_spawn_projectile(direction, "DungeonArcherProjectile", _get_attack_range())


func _spawn_echo_projectile(direction: Vector2) -> void:
	var dmg := maxi(1, roundi(float(attack_damage) * _echo_crossbow_mult))
	var bolt := _spawn_custom_projectile(direction, dmg, 560.0, ECHO_RANGED_RANGE, "PreviousSelfProjectile", 0)
	if bolt != null and bolt.has_method("set_projectile_style"):
		if _echo_class == "mage":
			bolt.call("set_projectile_style", "arcane_orb", 1.05)
		elif _echo_class == "marksman":
			bolt.call("set_projectile_style", "ranger_bolt", 1.0)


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
	if not is_previous_self and (_mob_skill_windup > 0.0 or _mob_leap_time > 0.0):
		var local_target := to_local(_mob_skill_target_pos)
		var progress := 1.0 - (_mob_skill_windup / maxf(_mob_skill_windup_duration, 0.01)) if _mob_skill_windup > 0.0 else 1.0
		if _mob_skill_active == &"melee_leap":
			var ring_col := Color(1.0, 0.56, 0.22, 0.45 + progress * 0.45)
			draw_circle(local_target, MOB_LEAP_IMPACT_RADIUS * (0.35 + progress * 0.65), Color(1.0, 0.42, 0.16, 0.16 + progress * 0.14))
			draw_arc(local_target, MOB_LEAP_IMPACT_RADIUS, 0.0, TAU, 32, ring_col, 3.0, true)
			if _mob_skill_windup > 0.0:
				var mid := local_target * 0.5 + Vector2(0.0, -48.0)
				draw_line(Vector2.ZERO, mid, Color(1.0, 0.78, 0.42, 0.6), 2.0, true)
				draw_line(mid, local_target, Color(1.0, 0.78, 0.42, 0.6), 2.0, true)
		elif _mob_skill_active == &"charged_arrow":
			var aim_end := _mob_skill_aim_dir * clampf(local_target.length() + 90.0, 200.0, 560.0)
			var line_col := Color(1.0, 0.28 + progress * 0.45, 0.22, 0.45 + progress * 0.52)
			draw_line(Vector2.ZERO, aim_end, line_col, 2.0 + progress * 3.5, true)
			draw_arc(Vector2.ZERO, lerpf(48.0, 18.0, progress), 0.0, TAU, 28, Color(1.0, 0.85, 0.42, 0.85), 2.8, true)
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
	if not is_previous_self and _mob_skill_windup > 0.0:
		var skill_caption := "LEAP" if _mob_skill_active == &"melee_leap" else "CHARGED SHOT"
		draw_string(font, Vector2(-72, name_y - 14.0), skill_caption, HORIZONTAL_ALIGNMENT_CENTER, 144, 10, Color("ffae52"))
	if is_previous_self and _echo_banner_time > 0.0 and not _echo_banner_text.is_empty():
		var banner_col := Color("ff6c8e")
		banner_col.a = clampf(_echo_banner_time / 0.35, 0.0, 1.0)
		draw_string(font, Vector2(-84, name_y - 16.0), _echo_banner_text, HORIZONTAL_ALIGNMENT_CENTER, 168, 10, banner_col)


func _update_health_bar() -> void:
	if is_instance_valid(_mob_health_bar):
		_mob_health_bar.set_health(health, max_health)
