extends CharacterBody2D
class_name RunnerController

signal health_changed(current: int, maximum: int)
signal player_died
signal attack_performed
signal skill_state_changed(weapon_id: StringName, cooldowns: Array[float])
signal dodge_started
signal weapon_changed(display_name: String, weapon_id: StringName)
signal potion_count_changed(count: int)
signal combat_status_changed(shield_points: int, max_hp: int, buff_time: float)
signal block_state_changed(is_blocking: bool, stamina: float, max_stamina: float, guard_broken: bool)
signal resource_changed(current: float, maximum: float, resource_name: String, resource_color: Color)
signal resource_insufficient(resource_name: String, required: float, current: float)
signal skill_cast_state_changed(phase: StringName, remaining: float, duration: float, skill_id: String)

const WEAPON_CONFIGS := [
	preload("res://resources/weapons/dungeon_edge.tres"),
	preload("res://resources/weapons/warden_crossbow.tres"),
]
const PLAYER_SWORD_PATH := "res://ASSETS/WEAPON ASSETS/Asset 10 — Dungeon Edge sword.png"
const PLAYER_CROSSBOW_PATH := "res://ASSETS/WEAPON ASSETS/Asset 13 — Warden Crossbow.png"
const PLAYER_STAFF_PATH := "res://ASSETS/WEAPON ASSETS/Asset 17 — Arcane Staff.png"
const PLAYER_TANK_SWORD_PATH := "res://ASSETS/WEAPON ASSETS/Asset 18 — Vanguard Broadsword.png"
const PLAYER_TANK_SHIELD_PATH := "res://ASSETS/WEAPON ASSETS/Asset 19 — Bastion Shield.png"
const CLASS_CUSTOM_SHEETS := {
	"mage": {
		"idle": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Idle Sheet.png", "frames": 6, "fps": 8.0, "loop": true},
		"walk": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Walk Sheet.png", "frames": 8, "fps": 12.0, "loop": true},
		"ranged_attack": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Basic Attack Sheet.png", "frames": 8, "fps": 22.0, "loop": false},
		"melee_attack": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Basic Attack Sheet.png", "frames": 8, "fps": 22.0, "loop": false},
		"skill_cast": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Skill Cast Sheet.png", "frames": 10, "fps": 22.0, "loop": false},
		"hurt": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Hurt Sheet.png", "frames": 4, "fps": 16.0, "loop": false},
		"death": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Death Sheet.png", "frames": 6, "fps": 11.0, "loop": false},
		"dodge": {"path": "res://ASSETS/PLAYER ASSETS/Mage/Mage — Dodge Sheet.png", "frames": 6, "fps": 22.0, "loop": false},
	},
	"tank": {
		"idle": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Idle Sheet.png", "frames": 6, "fps": 7.0, "loop": true},
		"walk": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Walk Sheet.png", "frames": 8, "fps": 11.0, "loop": true},
		"melee_attack": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Basic Attack Sheet.png", "frames": 8, "fps": 20.0, "loop": false},
		"ranged_attack": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Basic Attack Sheet.png", "frames": 8, "fps": 20.0, "loop": false},
		"skill_cast": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Skill Cast Sheet.png", "frames": 10, "fps": 20.0, "loop": false},
		"shield_bash": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Shield Bash Sheet.png", "frames": 10, "fps": 22.0, "loop": false},
		"block_start": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Start Sheet.png", "frames": 4, "fps": 22.0, "loop": false},
		"block_hold": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Hold Sheet.png", "frames": 6, "fps": 8.0, "loop": true},
		"block_walk": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Walk Sheet.png", "frames": 8, "fps": 9.0, "loop": true},
		"block_impact": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Impact Sheet.png", "frames": 6, "fps": 24.0, "loop": false},
		"hurt": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Hurt Sheet.png", "frames": 4, "fps": 16.0, "loop": false},
		"death": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Death Sheet.png", "frames": 6, "fps": 11.0, "loop": false},
		"dodge": {"path": "res://ASSETS/PLAYER ASSETS/Tank/Tank — Dodge Sheet.png", "frames": 6, "fps": 20.0, "loop": false},
	},
}
const TANK_BLOCK_VFX_SHEETS := {
	&"impact": {"path": "res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Block Impact VFX Sheet.png", "frames": 8, "fps": 26.0},
	&"parry": {"path": "res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Perfect Parry VFX Sheet.png", "frames": 10, "fps": 28.0},
	&"guard_break": {"path": "res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Guard Break VFX Sheet.png", "frames": 8, "fps": 22.0},
}
const TANK_BLOCK_MAX_STAMINA := 100.0
const TANK_BLOCK_PERFECT_WINDOW := 0.28
const TANK_BLOCK_HOLD_DRAIN_PER_SEC := 4.0
const TANK_BLOCK_REGEN_PER_SEC := 34.0
const TANK_BLOCK_REGEN_DELAY := 0.55
const TANK_BLOCK_GUARD_BREAK_DURATION := 2.4
const TANK_BLOCK_MIN_STAMINA_TO_RAISE := 12.0
const TANK_BLOCK_MOVE_SPEED_MULTIPLIER := 0.62
const TANK_PERFECT_PARRY_STUN_RADIUS := 135.0
const TANK_PERFECT_PARRY_STUN_DURATION := 0.70
const TANK_PERFECT_PARRY_KNOCKBACK := 210.0
const TANK_PERFECT_PARRY_STAMINA_REFUND := 18.0
const CLASS_RESOURCE_SPEND_REGEN_PAUSE := 0.65
const SKILL_FORESWING_MOVE_SPEED_MULT := 0.30
const SKILL_BACKSWING_MOVE_SPEED_MULT := 0.56
const BASIC_ATTACK_ACTIVE_MOVE_SPEED_MULT := 0.72
const CUSTOM_RIG_SCALE := Vector2(0.58, 0.58)
const CUSTOM_RIG_POSITION := Vector2(0.0, -34.0)
const TANK_SHIELD_BASH_SKILLS := [
	"tk_shield_bash", "tk_iron_bulwark", "tk_bull_charge", "tk_fortify_roar", "tk_aegis_nova",
]
const SWORD_SLASH_PATH := "res://ASSETS/WEAPON ASSETS/Asset 11 — Sword slash effect.png"
const MELEE_IMPACT_PATH := "res://ASSETS/WEAPON ASSETS/Asset 12 — Melee impact effect.png"
const DAMAGE_FLASH_ART := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Asset 37 — Player damage flash.png")
const HEALING_EFFECT_ART := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 36 — Healing effect.png")
const HEALING_POTION_FRACTION := 0.25
const CROSSBOW_RELOAD_DURATION := 1.5
const DODGE_COOLDOWN_DURATION := 3.0
const MELEE_SKILL_AIM_RANGE := 720.0
const SKILL_AIM_SNAP_RADIUS := 64.0
const QUICK_SLASH_REACH_MULTIPLIER := 1.45
const RENDING_DASH_SPEED := 920.0
const RENDING_DASH_DURATION := 0.28
const RENDING_DASH_RADIUS := 118.0
const RENDING_DASH_INVULN := 0.24
const PHANTOM_VAULT_SPEED := 860.0
const PHANTOM_VAULT_DURATION := 0.26
const PHANTOM_VAULT_INVULN := 0.26
const SPINNING_BLADE_RADIUS := 220.0
const SPINNING_BLADE_AIM_OFFSET := 44.0
const SPINNING_BLADE_KNOCKBACK_SPEED := 260.0
const PLAYER_MASTER_SHEET := preload("res://ASSETS/PLAYER ASSETS/MASTER LIST PLAYER SPRITES .png")
const SKILL_ANIMATION_SHEET := preload("res://ASSETS/SKILL ASSETS/Skill Animations.png")
const SKILL_ICON_SHEET := preload("res://ASSETS/SKILL ASSETS/SKILL ICONS.jpg")
const RENDING_DASH_SHEET := preload("res://ASSETS/SKILL ASSETS/Sword Rending Dash/Rending Dash — Character Sheet.png")
const RENDING_DASH_VFX_SHEET := preload("res://ASSETS/SKILL ASSETS/Sword Rending Dash/Rending Dash — VFX Sheet.png")
const RENDING_DASH_ICON := preload("res://ASSETS/SKILL ASSETS/Sword Rending Dash/Rending Dash — Icon.png")
const PHANTOM_VAULT_SHEET := preload("res://ASSETS/SKILL ASSETS/Crossbow Phantom Vault/Phantom Vault — Character Sheet.png")
const PHANTOM_VAULT_VFX_SHEET := preload("res://ASSETS/SKILL ASSETS/Crossbow Phantom Vault/Phantom Vault — VFX Sheet.png")
const PHANTOM_VAULT_ICON := preload("res://ASSETS/SKILL ASSETS/Crossbow Phantom Vault/Phantom Vault — Icon.png")
const PLAYER_DIRECTIONS := [&"down", &"left", &"right", &"up"]
const PLAYER_DIRECTIONAL_ANIMATIONS := {
	&"idle": {
		"frames": 4,
		"fps": 6.0,
		"loop": true,
		"x": 94.0,
		"step_x": 62.0,
		"frame_width": 62.0,
		"frame_height": 80.0,
		"row_y": [64.0, 148.0, 232.0, 318.0],
		"durations": [1.15, 0.95, 1.05, 0.85],
	},
	&"walk": {
		"frames": 8,
		"fps": 12.0,
		"loop": true,
		"x": 484.0,
		"step_x": 60.0,
		"frame_width": 60.0,
		"frame_height": 82.0,
		"row_y": [62.0, 148.0, 232.0, 318.0],
		"durations": [1.0, 0.95, 1.0, 1.05, 1.0, 0.95, 1.0, 1.05],
	},
	&"melee_attack": {
		"frames": 6,
		"fps": 24.0,
		"loop": false,
		"x": 1060.0,
		"step_x": 72.0,
		"frame_width": 78.0,
		"frame_height": 74.0,
		"row_y": [70.0, 154.0, 241.0, 323.0],
		"frame_x_spans": [
			[1060.0, 1126.0],
			[1130.0, 1198.0],
			[1200.0, 1270.0],
			[1272.0, 1349.0],
			[1350.0, 1414.0],
			[1415.0, 1493.0],
		],
		"durations": [0.85, 0.95, 1.15, 1.25, 0.95, 0.85],
	},
	&"ranged_attack": {
		"frames": 6,
		"fps": 18.0,
		"loop": false,
		"x": 88.0,
		"step_x": 80.0,
		"frame_width": 84.0,
		"frame_height": 65.0,
		"row_y": [480.0, 550.0, 619.0, 688.0],
		"frame_x_spans": [
			[88.0, 158.0],
			[162.0, 238.0],
			[242.0, 318.0],
			[322.0, 406.0],
			[408.0, 484.0],
			[488.0, 550.0],
		],
		"durations": [0.85, 0.95, 1.05, 1.30, 1.00, 0.85],
	},
}
const PLAYER_ANIMATIONS := {
	"idle": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 02 — Player idle animation.png",
		"frames": 4,
		"fps": 6.0,
		"loop": true,
		"center_offsets": [-34.0, -10.0, 10.0, 18.0],
		"durations": [1.15, 0.95, 1.05, 0.85],
	},
	"walk": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 03 — Player walking animation.png",
		"frames": 8,
		"fps": 12.0,
		"loop": true,
		"center_offsets": [-14.0, -14.0, -15.0, -7.0, 2.0, 5.0, 10.0, 18.0],
		"durations": [1.0, 0.95, 1.0, 1.05, 1.0, 0.95, 1.0, 1.05],
	},
	"melee_attack": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 04 — Player melee attack.png",
		"frames": 6,
		"fps": 24.0,
		"loop": false,
		"center_offsets": [6.0, -6.0, 0.0, 0.0, 14.0, 2.0],
		"durations": [0.85, 0.95, 1.25, 1.20, 0.95, 0.80],
	},
	"ranged_attack": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 05 — Player ranged attack.png",
		"frames": 6,
		"fps": 18.0,
		"loop": false,
		"center_offsets": [14.0, 16.0, 10.0, -14.0, 0.0, 18.0],
		"durations": [0.85, 0.95, 1.05, 1.30, 1.00, 0.85],
	},
	"hurt": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 06 — Player hurt animation.png",
		"frames": 3,
		"fps": 16.0,
		"loop": false,
		"center_offsets": [-20.0, -2.0, -2.0],
		"durations": [0.85, 1.25, 0.90],
	},
	"death": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 07 — Player death animation.png",
		"frames": 6,
		"fps": 12.0,
		"loop": false,
		"center_offsets": [10.0, -8.0, 0.0, 0.0, 0.0, 6.0],
		"durations": [0.90, 0.95, 1.05, 1.05, 1.00, 1.05],
	},
	"dodge": {
		"path": "res://ASSETS/PLAYER ASSETS/Asset 08 — Optional dodge animation.png",
		"frames": 4,
		"fps": 20.0,
		"loop": false,
		"center_offsets": [0.0, 6.0, -8.0, 24.0],
		"durations": [0.85, 1.10, 1.15, 0.90],
	},
}
const SKILL_DEFINITIONS := {
	&"dungeon_edge": [
		{"id": &"rending_dash", "name": "RENDING DASH", "cooldown": 3.2, "icon_texture": RENDING_DASH_ICON},
		{"id": &"spinning_blade", "name": "SPINNING BLADE", "cooldown": 7.0, "icon": Rect2(1150, 920, 490, 470)},
		{"id": &"ground_impact", "name": "GROUND IMPACT", "cooldown": 10.0, "icon": Rect2(1840, 920, 490, 470)},
	],
	&"warden_crossbow": [
		{"id": &"phantom_vault", "name": "PHANTOM VAULT", "cooldown": 3.4, "icon_texture": PHANTOM_VAULT_ICON},
		{"id": &"volley", "name": "VOLLEY", "cooldown": 7.0, "icon": Rect2(1150, 285, 490, 470)},
		{"id": &"shadow_shot", "name": "SHADOW SHOT", "cooldown": 12.0, "icon": Rect2(1840, 285, 490, 470)},
	],
}
const SKILL_DEDICATED_SHEETS := {
	&"rending_dash": RENDING_DASH_SHEET,
	&"phantom_vault": PHANTOM_VAULT_SHEET,
}
const SKILL_ANIMATION_ROWS := {
	&"volley": 1,
	&"shadow_shot": 2,
	&"spinning_blade": 4,
	&"ground_impact": 5,
}
const SKILL_ANIMATION_SPEEDS := {
	&"rending_dash": 19.0,
	&"phantom_vault": 19.0,
	&"volley": 14.0,
	&"shadow_shot": 13.0,
	&"spinning_blade": 18.0,
	&"ground_impact": 13.0,
}
const SKILL_FRAME_DURATIONS := {
	&"rending_dash": [0.70, 0.85, 0.95, 1.05, 1.35, 1.00, 0.85, 0.75],
	&"phantom_vault": [0.70, 0.85, 1.00, 1.25, 0.95, 0.95, 0.85, 0.75],
	&"volley": [0.80, 0.90, 1.00, 1.20, 0.85, 1.30, 1.05, 0.90],
	&"shadow_shot": [0.85, 1.05, 1.05, 0.85, 1.50, 1.05, 0.90, 0.75],
	&"spinning_blade": [0.85, 0.90, 0.85, 1.05, 1.55, 1.10, 0.90, 0.80],
	&"ground_impact": [0.85, 0.95, 1.05, 0.80, 1.65, 1.15, 0.85, 0.70],
}
const SKILL_FRAME_WIDTH := 320.0
const SKILL_FRAME_HEIGHT := 360.0
const SKILL_SPRITE_BASE_POSITION := Vector2(0.0, -43.0)
const SKILL_SPRITE_BASE_SCALE := Vector2(0.305, 0.305)
const GROUND_IMPACT_RADIUS := 190.0
const SKILL_COOLDOWN_KEYS := [&"dungeon_edge", &"warden_crossbow"]

var max_health: int = 75
var health: int = 75
var attack_damage: int = 8
var movement_speed: float = 200.0
var player_class: String = "swordsman"
var damage_reduction: float = 0.10
var equipped_skills: Array[String] = ["", "", ""]
var potion_count := 0
var _sword_damage_multiplier := 1.0
var _crossbow_damage_multiplier := 1.0
var _skill_upgrade_levels: Dictionary = {}
var _slot_cooldowns: Array[float] = [0.0, 0.0, 0.0]
var _slot_max_cooldowns: Array[float] = [1.0, 1.0, 1.0]
var _shield_points: int = 0
var _shield_time: float = 0.0
var _warcry_buff_time: float = 0.0
var _active_class_skill_timer: float = 0.0
static var _class_vfx_cache: Dictionary = {}
static var _tank_block_vfx_cache: Dictionary = {}
static var _class_body_frames_cache: Dictionary = {}
static var _default_body_frames: SpriteFrames
static var _additive_vfx_material: CanvasItemMaterial
var _audio_manager: GameAudioManager
var touch_controls: Node
var controls_enabled: bool = true
var is_alive: bool = true

var _active_weapon_index := 0
var _weapon_cooldowns: Dictionary = {}
var _skill_cooldowns: Dictionary = {
	&"dungeon_edge": [0.0, 0.0, 0.0],
	&"warden_crossbow": [0.0, 0.0, 0.0],
}
var _locked_target: Node2D
var _target_indicator: Line2D
var _facing := Vector2.DOWN
var _facing_direction: StringName = &"down"
var _weapon_pose_time := 0.0
var _dodge_direction := Vector2.DOWN
var _dodge_time := 0.0
var _invulnerability_time := 0.0
var _dodge_cooldown := 0.0
var _exit_transition_block_time := 0.0
var _footstep_time := 0.0
var _melee_windup_time := 0.0
var _melee_active_time := 0.0
var _melee_window_open := false
var _melee_hit_targets: Dictionary = {}
var _melee_damage := 1
var _melee_shape: CapsuleShape2D
var _action_animation: StringName = &""
var _death_signal_pending := false
var _slash_time := 0.0
var _melee_impact_time := 0.0
var _damage_effect: Sprite2D
var _damage_effect_tween: Tween
var _healing_effect_tween: Tween
var _active_skill_id: StringName = &""
var _active_skill_aim_direction := Vector2.DOWN
var _active_skill_effect_frames: Dictionary = {}
var _skill_dash_time := 0.0
var _skill_dash_duration := 0.0
var _skill_dash_speed := 0.0
var _skill_dash_direction := Vector2.ZERO
var _skill_afterimage_timer := 0.0
var _skill_slash_tween: Tween
var _skill_spin_tween: Tween
var _skill_impact_tween: Tween
var _skill_motion_tween: Tween
var _last_horizontal_flip := false
var _pickup_anim_time := 0.0
var _pickup_anim_duration := 0.38
var _pickup_anim_color := Color("ffd666")
var _pickup_y_offset := 0.0
var _pickup_tween: Tween
var _touch_attack_held := false
var _touch_block_held := false
var _is_blocking := false
var _block_stamina := TANK_BLOCK_MAX_STAMINA
var _block_perfect_time := 0.0
var _block_regen_delay := 0.0
var _block_guard_break_time := 0.0
var _block_impact_flash := 0.0
var _last_emitted_block_state := ""
var _buffered_dodge_time := 0.0
var _buffered_skill_slot := -1
var _buffered_skill_time := 0.0
var _last_emitted_shield := -1
var _last_emitted_buff_tenth := -1
var class_resource: float = 100.0
var max_class_resource: float = 100.0
var _resource_id: String = "stamina"
var _resource_name: String = "STAMINA"
var _resource_short: String = "STA"
var _resource_color: Color = Color("ff9e38")
var _resource_regen_multiplier: float = 1.0
var _resource_regen_per_sec: float = 2.6
var _resource_on_basic_attack: float = 3.0
var _resource_on_basic_hit: float = 2.0
var _resource_regen_pause_time: float = 0.0
var _last_emitted_resource_key := ""
var _low_resource_popup_cooldown: float = 0.0
var _basic_attack_cooldown: float = 0.0
var _basic_attack_delay_duration: float = 0.54
var _basic_attack_windup_time: float = 0.0
var _basic_attack_recovery_time: float = 0.0
var _basic_attack_pending_ranged: bool = false
var _basic_attack_pending_weapon: WeaponConfig = null
var _basic_attack_hit_bonus_granted: bool = false
var _basic_attack_aim_direction := Vector2.DOWN
var _skill_cast_phase: StringName = &""
var _skill_cast_timer: float = 0.0
var _skill_cast_foreswing_total: float = 0.0
var _skill_cast_backswing_total: float = 0.0
var _pending_skill_id: String = ""
var _pending_skill_def: Dictionary = {}
var _pending_skill_level: int = 1
var _pending_skill_slot: int = -1

@onready var _animated_sprite := $AnimatedSprite2D as AnimatedSprite2D
@onready var _directional_sprite := $DirectionalSprite as AnimatedSprite2D
@onready var _skill_sprite := $SkillAnimation as AnimatedSprite2D
@onready var _skill_vfx_sprite := get_node_or_null("SkillVfx") as AnimatedSprite2D
@onready var _weapon_pivot := $WeaponPivot as Node2D
@onready var _sword_sprite := $WeaponPivot/SwordSprite as Sprite2D
@onready var _crossbow_sprite := $WeaponPivot/CrossbowSprite as Sprite2D
@onready var _melee_hitbox := $MeleeHitbox as Area2D
@onready var _melee_collision_shape := $MeleeHitbox/CollisionShape2D as CollisionShape2D
@onready var _slash_effect := $SlashEffect as Sprite2D
@onready var _melee_impact_effect := $MeleeImpactEffect as Sprite2D
@onready var _skill_slash_effect := $SkillSlashEffect as Sprite2D
@onready var _skill_spin_ring := $SkillSpinRing as Line2D
@onready var _skill_impact_ring := get_node_or_null("SkillImpactRing") as Line2D
@onready var _healing_effect := $HealingEffect as Sprite2D
@onready var _reload_indicator := get_node_or_null("ReloadIndicator") as ProgressBar


func _ready() -> void:
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_default_body_frames = _build_sprite_frames()
	_animated_sprite.sprite_frames = _default_body_frames
	_animated_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_directional_sprite.sprite_frames = _build_directional_sprite_frames()
	_directional_sprite.animation_finished.connect(_on_sprite_animation_finished)
	if _skill_sprite == null:
		push_error("The player scene is missing its authored SkillAnimation sprite.")
	else:
		_skill_sprite.sprite_frames = _build_skill_sprite_frames()
		_skill_sprite.frame_changed.connect(_on_skill_frame_changed)
		_skill_sprite.animation_finished.connect(_on_skill_animation_finished)
	if _skill_vfx_sprite != null:
		_skill_vfx_sprite.sprite_frames = _build_skill_vfx_frames()
		_skill_vfx_sprite.visible = false
		_skill_vfx_sprite.animation_finished.connect(func() -> void: _skill_vfx_sprite.visible = false)
	_directional_sprite.play("idle_down")
	_damage_effect = get_node_or_null("DamageFlash") as Sprite2D
	if _damage_effect == null:
		push_error("The player scene is missing its static DamageFlash node.")
	else:
		_damage_effect.texture = DAMAGE_FLASH_ART
	if _healing_effect == null:
		push_error("The player scene is missing its authored HealingEffect node.")
	else:
		_healing_effect.texture = HEALING_EFFECT_ART
		_healing_effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_healing_effect.visible = false
	var scene_melee_shape := _melee_collision_shape.shape as CapsuleShape2D
	if scene_melee_shape == null:
		push_error("The player's melee hitbox requires a CapsuleShape2D.")
	else:
		_melee_shape = scene_melee_shape.duplicate() as CapsuleShape2D
		_melee_collision_shape.shape = _melee_shape
	_melee_hitbox.body_entered.connect(_on_melee_hitbox_body_entered)
	_animated_sprite.play("idle")
	_setup_weapon_art()
	_setup_skill_effects()
	_configure_reload_indicator()
	for weapon in WEAPON_CONFIGS:
		_weapon_cooldowns[weapon.weapon_id] = 0.0
	_update_reload_indicator()
	_update_equipped_sprites()
	add_to_group("player")
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.limit_left = -10000000
		camera.limit_right = 10000000
		camera.limit_top = -10000000
		camera.limit_bottom = 10000000
		camera.position_smoothing_speed = 8.0
		camera.drag_horizontal_enabled = false
		camera.drag_vertical_enabled = false
		camera.enabled = true
		camera.make_current()
	health_changed.emit(health, max_health)


func configure(stats: Dictionary, controls: Node) -> void:
	set_locked_target(null)
	_facing = Vector2.DOWN
	_facing_direction = &"down"
	_action_animation = &""
	_animated_sprite.rotation = 0.0
	_animated_sprite.position = Vector2(0.0, -35.0)
	_animated_sprite.scale = Vector2(0.165, 0.165)
	_animated_sprite.visible = false
	_directional_sprite.position = Vector2(0.0, -29.0)
	_directional_sprite.scale = Vector2(1.15, 1.15)
	_directional_sprite.visible = true
	_animated_sprite.play("idle")
	_directional_sprite.play("idle_down")
	player_class = ClassSkillCatalog.normalize_class(str(stats.get("player_class", "swordsman")))
	_apply_class_rig_visuals()
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	max_health = maxi(1, int(stats.get("max_health", int(cdef["base_health"]))))
	health = max_health
	attack_damage = maxi(1, int(stats.get("attack_damage", int(cdef["base_damage"]))))
	movement_speed = clampf(float(stats.get("move_speed", float(cdef["base_speed"]))), 80.0, 400.0)
	damage_reduction = clampf(float(stats.get("damage_reduction", float(cdef.get("damage_reduction", 0.0)))), 0.0, 0.65)
	var wmult := clampf(float(stats.get("weapon_damage_multiplier", stats.get("sword_damage_multiplier", 1.0))), 1.0, 3.0)
	_sword_damage_multiplier = wmult
	_crossbow_damage_multiplier = wmult
	var raw_skill_upgrades: Variant = stats.get("skill_levels", stats.get("skill_upgrades", {}))
	_skill_upgrade_levels = (raw_skill_upgrades as Dictionary).duplicate(true) if typeof(raw_skill_upgrades) == TYPE_DICTIONARY else {}
	equipped_skills = ["", "", ""]
	var raw_equipped: Variant = stats.get("equipped_skills", ["", "", ""])
	if typeof(raw_equipped) == TYPE_ARRAY:
		for i in range(mini(3, (raw_equipped as Array).size())):
			equipped_skills[i] = str((raw_equipped as Array)[i])
	_slot_cooldowns = [0.0, 0.0, 0.0]
	_slot_max_cooldowns = [1.0, 1.0, 1.0]
	for i in range(3):
		if not equipped_skills[i].is_empty():
			var sdef := ClassSkillCatalog.get_skill_def(equipped_skills[i])
			_slot_max_cooldowns[i] = maxf(0.5, float(sdef.get("cooldown", 4.0)))
	_shield_points = 0
	_shield_time = 0.0
	_warcry_buff_time = 0.0
	_active_class_skill_timer = 0.0
	_touch_attack_held = false
	_touch_block_held = false
	_is_blocking = false
	_block_stamina = TANK_BLOCK_MAX_STAMINA
	_block_perfect_time = 0.0
	_block_regen_delay = 0.0
	_block_guard_break_time = 0.0
	_block_impact_flash = 0.0
	_last_emitted_block_state = ""
	_buffered_dodge_time = 0.0
	_buffered_skill_slot = -1
	_buffered_skill_time = 0.0
	_last_emitted_shield = -1
	_last_emitted_buff_tenth = -1
	var rdef := ClassSkillCatalog.get_class_resource_def(player_class)
	_resource_id = str(rdef["id"])
	_resource_name = str(rdef["name"])
	_resource_short = str(rdef["short"])
	_resource_color = rdef["color"] as Color
	max_class_resource = maxf(1.0, float(rdef["max"]))
	class_resource = max_class_resource
	_resource_regen_multiplier = clampf(float(stats.get("resource_regen_multiplier", 1.0)), 1.0, 4.0)
	_resource_regen_per_sec = maxf(0.0, float(rdef["regen_per_sec"]) * _resource_regen_multiplier)
	_resource_on_basic_attack = maxf(0.0, float(rdef["on_basic_attack"]) * _resource_regen_multiplier)
	_resource_on_basic_hit = maxf(0.0, float(rdef["on_basic_hit"]) * _resource_regen_multiplier)
	_resource_regen_pause_time = 0.0
	_last_emitted_resource_key = ""
	_low_resource_popup_cooldown = 0.0
	_basic_attack_delay_duration = maxf(0.12, float(cdef.get("attack_cooldown", 0.54)))
	_basic_attack_cooldown = 0.0
	_basic_attack_windup_time = 0.0
	_basic_attack_recovery_time = 0.0
	_basic_attack_pending_ranged = false
	_basic_attack_pending_weapon = null
	_basic_attack_hit_bonus_granted = false
	_basic_attack_aim_direction = Vector2.DOWN
	_cancel_skill_cast(false)
	combat_status_changed.emit(0, max_health, 0.0)
	touch_controls = controls
	_dodge_time = 0.0
	_dodge_cooldown = 0.0
	_exit_transition_block_time = 0.0
	_update_dash_cooldown_indicator()
	_emit_block_state(true)
	is_alive = true
	controls_enabled = true
	potion_count = 0
	potion_count_changed.emit(potion_count)
	_active_weapon_index = 1 if bool(cdef.get("is_ranged", false)) else 0
	_skill_cooldowns = {
		&"dungeon_edge": [0.0, 0.0, 0.0],
		&"warden_crossbow": [0.0, 0.0, 0.0],
	}
	_cancel_skill_animation()
	for weapon in WEAPON_CONFIGS:
		_weapon_cooldowns[weapon.weapon_id] = 0.0
	_update_reload_indicator()
	_update_attack_cooldown_indicator()
	_update_equipped_sprites()
	health_changed.emit(health, max_health)
	_emit_resource_state(true)
	weapon_changed.emit(get_current_weapon_name(), get_current_weapon_id())
	_emit_skill_state()


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		_touch_attack_held = false
		_touch_block_held = false
		stop_block()
		if touch_controls is TouchControls:
			(touch_controls as TouchControls).reset_input()
		_buffered_dodge_time = 0.0
		_buffered_skill_slot = -1
		_buffered_skill_time = 0.0
		velocity = Vector2.ZERO
		_end_melee_attack()
		_cancel_basic_attack()
		_cancel_skill_cast(true)
		_cancel_skill_animation()
		queue_redraw()


func set_touch_attack_held(is_held: bool) -> void:
	_touch_attack_held = is_held


func set_touch_block_held(is_held: bool) -> void:
	_touch_block_held = is_held


func can_block() -> bool:
	return player_class == "tank"


func is_blocking() -> bool:
	return _is_blocking and can_block() and is_alive


func is_guard_broken() -> bool:
	return _block_guard_break_time > 0.0


func get_block_stamina() -> float:
	return _block_stamina


func get_block_max_stamina() -> float:
	return TANK_BLOCK_MAX_STAMINA


func start_block() -> bool:
	if (
		not can_block()
		or not controls_enabled
		or not is_alive
		or _is_blocking
		or _block_guard_break_time > 0.0
		or _block_stamina < TANK_BLOCK_MIN_STAMINA_TO_RAISE
		or _dodge_time > 0.0
		or is_casting_skill()
	):
		return false
	_is_blocking = true
	_block_perfect_time = TANK_BLOCK_PERFECT_WINDOW
	_block_regen_delay = TANK_BLOCK_REGEN_DELAY
	var nearest_threat := _get_auto_aim_target(280.0, false)
	if nearest_threat != null and _movement_input().length_squared() <= 0.01:
		var to_threat := nearest_threat.global_position - global_position
		if to_threat.length_squared() > 0.01:
			_facing = to_threat.normalized()
	_update_facing_direction()
	if absf(_facing.x) > 0.08:
		_last_horizontal_flip = _facing.x < 0.0
	if _basic_attack_windup_time <= 0.0 and not _melee_window_open:
		_play_action_animation(&"block_start")
	if _audio_manager != null:
		_audio_manager.play_sfx("shield_raise")
	_emit_block_state(true)
	queue_redraw()
	return true


func stop_block() -> void:
	if not _is_blocking:
		return
	_is_blocking = false
	_block_perfect_time = 0.0
	if _action_animation == &"block_start" or _action_animation == &"block_impact":
		_action_animation = &""
		_update_sprite_animation()
	_emit_block_state(true)
	queue_redraw()


func _emit_block_state(force: bool = false) -> void:
	var guard_broken := _block_guard_break_time > 0.0
	var state_key := "%s|%d|%s|%s" % [
		str(_is_blocking),
		roundi(_block_stamina),
		str(guard_broken),
		player_class,
	]
	if not force and state_key == _last_emitted_block_state:
		return
	_last_emitted_block_state = state_key
	block_state_changed.emit(_is_blocking, _block_stamina, TANK_BLOCK_MAX_STAMINA, guard_broken)
	if touch_controls is TouchControls:
		(touch_controls as TouchControls).set_block_state(
			_is_blocking,
			_block_stamina,
			TANK_BLOCK_MAX_STAMINA,
			guard_broken,
			_block_guard_break_time,
			TANK_BLOCK_GUARD_BREAK_DURATION
		)


func grant_invulnerability_grace(duration: float = 0.55) -> void:
	if is_alive and duration > 0.0:
		_invulnerability_time = maxf(_invulnerability_time, duration)


func is_ranged_class() -> bool:
	return bool(ClassSkillCatalog.get_class_def(player_class).get("is_ranged", false))


func get_class_resource() -> float:
	return class_resource


func get_max_class_resource() -> float:
	return max_class_resource


func get_class_resource_id() -> String:
	return _resource_id


func get_class_resource_name() -> String:
	return _resource_name


func get_class_resource_color() -> Color:
	return _resource_color


func get_resource_regen_per_sec() -> float:
	return _resource_regen_per_sec


func get_resource_regen_multiplier() -> float:
	return _resource_regen_multiplier


func get_basic_attack_delay() -> float:
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	return maxf(0.12, float(cdef.get("attack_cooldown", _basic_attack_delay_duration)))


func get_basic_attack_speed() -> float:
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	return maxf(0.1, float(cdef.get("attack_speed", 1.0 / get_basic_attack_delay())))


func get_basic_attack_cooldown_remaining() -> float:
	return _basic_attack_cooldown


func is_casting_skill() -> bool:
	return _skill_cast_phase != &"" or not _active_skill_id.is_empty()


func is_exit_transition_blocked() -> bool:
	return (
		_dodge_time > 0.0
		or _skill_dash_time > 0.0
		or _exit_transition_block_time > 0.0
		or is_casting_skill()
	)


func _get_active_room() -> DungeonRoom:
	var parent := get_parent()
	if parent == null:
		return null
	if parent.has_method("get_current_room"):
		var current_room := parent.call("get_current_room") as DungeonRoom
		if is_instance_valid(current_room) and not current_room.is_queued_for_deletion():
			return current_room
	var rooms_container := parent.get_node_or_null("Rooms")
	if rooms_container != null:
		var containing_room: DungeonRoom = null
		var nearest_room: DungeonRoom = null
		var nearest_center_dist := INF
		for child in rooms_container.get_children():
			if child is DungeonRoom and child.visible and not child.is_queued_for_deletion():
				var candidate := child as DungeonRoom
				var local_p := candidate.to_local(global_position)
				if local_p.y >= 0.0 and local_p.y < DungeonRoom.ROOM_SIZE.y:
					containing_room = candidate
				var center_dist := absf(local_p.y - DungeonRoom.ROOM_SIZE.y * 0.5)
				if center_dist <= nearest_center_dist:
					nearest_center_dist = center_dist
					nearest_room = candidate
		if containing_room != null:
			return containing_room
		return nearest_room
	return null


func _is_node_in_active_room(node: Node) -> bool:
	if not is_instance_valid(node):
		return false
	var active_room := _get_active_room()
	if active_room == null:
		return true
	return active_room.is_ancestor_of(node)


func _clamp_mobility_position_to_room(world_pos: Vector2, keep_clear_of_exit: bool = true) -> Vector2:
	var room_node := _get_active_room()
	if room_node == null:
		return world_pos
	var local_pos := room_node.to_local(world_pos)
	local_pos = room_node.clamp_point_to_playable_area(local_pos, 36.0)
	if keep_clear_of_exit:
		local_pos.y = maxf(local_pos.y, 92.0)
		var exit_center_x := DungeonRoom.ROOM_SIZE.x * 0.5
		if absf(local_pos.x - exit_center_x) <= 136.0:
			local_pos.y = maxf(local_pos.y, DungeonRoom.EXIT_Y + 114.0)
	if room_node.has_method("get_obstacle_collider_rects"):
		var obstacle_rects: Array = room_node.call("get_obstacle_collider_rects")
		for rect_var in obstacle_rects:
			var padded := (rect_var as Rect2).grow(20.0)
			if padded.has_point(local_pos):
				var left_dist := absf(local_pos.x - padded.position.x)
				var right_dist := absf(padded.end.x - local_pos.x)
				var top_dist := absf(local_pos.y - padded.position.y)
				var bot_dist := absf(padded.end.y - local_pos.y)
				var min_dist := minf(minf(left_dist, right_dist), minf(top_dist, bot_dist))
				if is_equal_approx(min_dist, left_dist):
					local_pos.x = padded.position.x - 2.0
				elif is_equal_approx(min_dist, right_dist):
					local_pos.x = padded.end.x + 2.0
				elif is_equal_approx(min_dist, top_dist):
					local_pos.y = padded.position.y - 2.0
				else:
					local_pos.y = padded.end.y + 2.0
		local_pos = room_node.clamp_point_to_playable_area(local_pos, 36.0)
		if keep_clear_of_exit:
			local_pos.y = maxf(local_pos.y, 92.0)
			if absf(local_pos.x - DungeonRoom.ROOM_SIZE.x * 0.5) <= 136.0:
				local_pos.y = maxf(local_pos.y, DungeonRoom.EXIT_Y + 114.0)
	return room_node.to_global(local_pos)


func get_skill_cast_phase() -> StringName:
	return _skill_cast_phase


func get_skill_cast_remaining() -> float:
	return _skill_cast_timer


func get_skill_resource_cost(skill_index: int) -> float:
	if skill_index < 0 or skill_index >= equipped_skills.size():
		return 0.0
	var sid := equipped_skills[skill_index]
	if sid.is_empty():
		return 0.0
	return ClassSkillCatalog.get_skill_resource_cost(sid)


func can_afford_skill(skill_index: int) -> bool:
	return class_resource + 0.001 >= get_skill_resource_cost(skill_index)


func _emit_resource_state(force: bool = false) -> void:
	var key := "%s|%d|%d" % [_resource_id, roundi(class_resource * 2.0), roundi(max_class_resource)]
	if not force and key == _last_emitted_resource_key:
		return
	_last_emitted_resource_key = key
	resource_changed.emit(class_resource, max_class_resource, _resource_name, _resource_color)


func _gain_class_resource(amount: float) -> float:
	if not is_alive or amount <= 0.0:
		return 0.0
	var before := class_resource
	class_resource = minf(max_class_resource, class_resource + amount)
	var gained := class_resource - before
	if gained > 0.001:
		_emit_resource_state(true)
	return gained


func _spend_class_resource(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if class_resource + 0.001 < amount:
		return false
	class_resource = maxf(0.0, class_resource - amount)
	_resource_regen_pause_time = CLASS_RESOURCE_SPEND_REGEN_PAUSE
	_emit_resource_state(true)
	return true


func _on_basic_projectile_hit_enemy() -> void:
	if is_alive and _resource_on_basic_hit > 0.0:
		_gain_class_resource(_resource_on_basic_hit)


func _cancel_basic_attack() -> void:
	_basic_attack_windup_time = 0.0
	_basic_attack_recovery_time = 0.0
	_basic_attack_pending_ranged = false
	_basic_attack_pending_weapon = null
	_basic_attack_hit_bonus_granted = false
	_basic_attack_aim_direction = _facing.normalized() if _facing.length_squared() > 0.01 else Vector2.DOWN


func _cancel_skill_cast(emit_signal: bool = true) -> void:
	var was_casting := _skill_cast_phase != &""
	_skill_cast_phase = &""
	_skill_cast_timer = 0.0
	_skill_cast_foreswing_total = 0.0
	_skill_cast_backswing_total = 0.0
	_pending_skill_id = ""
	_pending_skill_def = {}
	_pending_skill_level = 1
	_pending_skill_slot = -1
	if emit_signal and was_casting:
		skill_cast_state_changed.emit(&"", 0.0, 0.0, "")


func _update_attack_cooldown_indicator() -> void:
	if touch_controls is TouchControls and touch_controls.has_method("set_attack_cooldown"):
		(touch_controls as TouchControls).set_attack_cooldown(
			_basic_attack_cooldown,
			_basic_attack_delay_duration
		)


func request_attack() -> void:
	var weapon := _current_weapon()
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	if (
		not controls_enabled
		or not is_alive
		or is_casting_skill()
		or _dodge_time > 0.0
		or _basic_attack_cooldown > 0.0
		or _basic_attack_windup_time > 0.0
		or _basic_attack_recovery_time > 0.0
		or float(_weapon_cooldowns.get(weapon.weapon_id, 0.0)) > 0.0
	):
		return

	var atk_range := float(cdef.get("attack_range", weapon.projectile_range if is_ranged_class() else 120.0))
	var aim_range := atk_range if is_ranged_class() else (atk_range + 48.0)
	var aim_target := _get_auto_aim_target(aim_range, is_ranged_class())
	if aim_target != null:
		var to_target := aim_target.global_position - global_position
		if to_target.length_squared() > 0.01:
			_facing = to_target.normalized()
	_basic_attack_aim_direction = _facing.normalized() if _facing.length_squared() > 0.01 else Vector2.DOWN
	_update_facing_direction()
	if not _play_action_animation(weapon.attack_animation):
		return

	var class_cd := get_basic_attack_delay()
	var class_windup := maxf(0.03, float(cdef.get("attack_windup", weapon.windup_time)))
	_basic_attack_delay_duration = class_cd
	_basic_attack_cooldown = class_cd
	_weapon_cooldowns[weapon.weapon_id] = class_cd
	_basic_attack_windup_time = class_windup
	_basic_attack_recovery_time = 0.0
	_basic_attack_pending_ranged = is_ranged_class()
	_basic_attack_pending_weapon = weapon
	_basic_attack_hit_bonus_granted = false
	if not _basic_attack_pending_ranged:
		_start_melee_attack(weapon)
	_update_reload_indicator()
	_update_attack_cooldown_indicator()
	queue_redraw()


func _release_basic_attack() -> void:
	var weapon := _basic_attack_pending_weapon if _basic_attack_pending_weapon != null else _current_weapon()
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	var recovery := maxf(0.05, float(cdef.get("attack_recovery", 0.12)))
	var was_ranged := _basic_attack_pending_ranged
	_basic_attack_pending_weapon = null
	_basic_attack_pending_ranged = false
	_basic_attack_recovery_time = recovery
	if not is_alive or not controls_enabled:
		return
	if was_ranged:
		var atk_range := float(cdef.get("attack_range", weapon.projectile_range))
		var aim_target := _get_auto_aim_target(atk_range, true)
		if aim_target != null:
			var to_target := aim_target.global_position - global_position
			if to_target.length_squared() > 0.01:
				_facing = to_target.normalized()
				_update_facing_direction()
		_fire_projectile(weapon)
	else:
		var melee_aim_target := _get_auto_aim_target(_get_melee_attack_range() + 48.0, false)
		if melee_aim_target != null:
			var to_melee_target := melee_aim_target.global_position - global_position
			if to_melee_target.length_squared() > 0.01:
				_facing = to_melee_target.normalized()
				_basic_attack_aim_direction = _facing
				_update_facing_direction()
		elif _basic_attack_aim_direction.length_squared() > 0.01:
			_facing = _basic_attack_aim_direction.normalized()
			_update_facing_direction()
		var buff_mult := 1.35 if _warcry_buff_time > 0.0 else 1.0
		_melee_damage = maxi(1, roundi(attack_damage * weapon.damage_multiplier * _sword_damage_multiplier * buff_mult))
		_melee_hit_targets.clear()
		_melee_window_open = true
		_melee_active_time = weapon.active_time
		_update_melee_hitbox_transform(weapon)
		_melee_hitbox.set_deferred("monitoring", true)
		_show_slash_effect()
		_apply_melee_cone_hits()
	_gain_class_resource(_resource_on_basic_attack)
	attack_performed.emit()
	queue_redraw()


func switch_weapon() -> void:
	# Weapon switching is disabled: each player is locked to their chosen class weapon.
	return


static func get_skill_definitions(weapon_id: StringName) -> Array[Dictionary]:
	var raw_definitions: Array = SKILL_DEFINITIONS.get(weapon_id, [])
	var definitions: Array[Dictionary] = []
	for definition in raw_definitions:
		definitions.append(definition)
	return definitions


func activate_skill(skill_index: int) -> bool:
	if (
		not controls_enabled
		or not is_alive
		or is_casting_skill()
		or _dodge_time > 0.0
		or skill_index < 0
		or skill_index >= ClassSkillCatalog.EQUIP_SLOT_COUNT
	):
		return false
	if float(_slot_cooldowns[skill_index]) > 0.0:
		return false
	var sid := equipped_skills[skill_index] if skill_index < equipped_skills.size() else ""
	if sid.is_empty():
		return false
	var sdef := ClassSkillCatalog.get_skill_def(sid)
	if sdef.is_empty():
		return false
	var lv := maxi(1, int(_skill_upgrade_levels.get(sid, 0)))
	if int(_skill_upgrade_levels.get(sid, 0)) <= 0:
		return false
	var cost := ClassSkillCatalog.get_skill_resource_cost(sid)
	if class_resource + 0.001 < cost:
		resource_insufficient.emit(_resource_name, cost, class_resource)
		if _low_resource_popup_cooldown <= 0.0:
			_low_resource_popup_cooldown = 0.55
			_spawn_pickup_floating_text("LOW %s!" % _resource_name, Color("ff7888"))
		return false
	if _is_blocking:
		stop_block()
	_end_melee_attack()
	_cancel_basic_attack()

	_spend_class_resource(cost)

	var base_cd := maxf(0.8, float(sdef.get("cooldown", 4.5)))
	var eff_cd := maxf(1.0, base_cd * (1.0 - float(lv - 1) * 0.05))
	_slot_cooldowns[skill_index] = eff_cd
	_slot_max_cooldowns[skill_index] = eff_cd

	var shape := str(sdef.get("shape", "cleave_arc"))
	if shape == "dash_slash" or shape == "dash_back_volley":
		_active_skill_aim_direction = _get_movement_aim_direction()
	else:
		var auto_range := maxf(460.0, float(sdef.get("radius", 220.0)) * 2.2)
		_active_skill_aim_direction = _get_auto_aim_direction(auto_range, shape in ["projectile_pierce", "projectile_volley"])
	_facing = _active_skill_aim_direction
	_update_facing_direction()

	var foreswing := ClassSkillCatalog.get_skill_foreswing(sid)
	var backswing := ClassSkillCatalog.get_skill_backswing(sid)
	_skill_cast_phase = &"foreswing"
	_skill_cast_timer = foreswing
	_skill_cast_foreswing_total = foreswing
	_skill_cast_backswing_total = backswing
	_pending_skill_id = sid
	_pending_skill_def = sdef
	_pending_skill_level = lv
	_pending_skill_slot = skill_index
	_play_class_skill_cast_animation(sid)
	skill_cast_state_changed.emit(&"foreswing", foreswing, foreswing, sid)
	_emit_skill_state()
	queue_redraw()
	return true


func _play_class_skill_cast_animation(sid: String) -> void:
	if player_class == "mage":
		_play_action_animation(&"skill_cast")
	elif player_class == "tank":
		var tank_anim: StringName = &"shield_bash" if TANK_SHIELD_BASH_SKILLS.has(sid) else &"skill_cast"
		_play_action_animation(tank_anim)
	else:
		_play_action_animation(&"ranged_attack" if is_ranged_class() else &"melee_attack")


func _finish_skill_foreswing() -> void:
	var sid := _pending_skill_id
	var sdef := _pending_skill_def
	var lv := _pending_skill_level
	if not sid.is_empty() and not sdef.is_empty():
		var shape := str(sdef.get("shape", "cleave_arc"))
		if shape != "dash_slash" and shape != "dash_back_volley":
			var auto_range := maxf(460.0, float(sdef.get("radius", 220.0)) * 2.2)
			_active_skill_aim_direction = _get_auto_aim_direction(auto_range, shape in ["projectile_pierce", "projectile_volley"])
			_facing = _active_skill_aim_direction
			_update_facing_direction()
		_execute_class_skill(sid, sdef, lv)
	_skill_cast_phase = &"backswing"
	_skill_cast_timer = _skill_cast_backswing_total
	skill_cast_state_changed.emit(&"backswing", _skill_cast_timer, _skill_cast_backswing_total, sid)
	queue_redraw()


func _execute_class_skill(sid: String, sdef: Dictionary, lv: int) -> void:
	var shape := str(sdef.get("shape", "cleave_arc"))
	var base_mult := float(sdef.get("damage_mult", 1.5))
	var rank_mult := 1.0 + float(lv - 1) * 0.12
	var buff_mult := 1.35 if _warcry_buff_time > 0.0 else 1.0
	var dmg := maxi(1, roundi(float(attack_damage) * _sword_damage_multiplier * base_mult * rank_mult * buff_mult))
	var radius := float(sdef.get("radius", 150.0)) + float(lv - 1) * 8.0
	var stun := float(sdef.get("stun", 0.0))
	if stun > 0.0:
		stun += float(lv - 1) * 0.08
	var count := int(sdef.get("count", 1))
	var c1: Color = sdef.get("color", Color("ff4c64"))
	var c2: Color = sdef.get("secondary", Color("ffe0a8"))
	var aim := _active_skill_aim_direction

	_spawn_pickup_floating_text(str(sdef.get("name", "")), c2)

	var total_damage_dealt := 0

	match shape:
		"dash_slash":
			_start_skill_dash(aim, 880.0, 0.25, 0.24)
			_spawn_class_skill_vfx(sid, global_position + aim * 58.0, aim.angle(), Vector2.ONE * 1.08)
			total_damage_dealt += _damage_enemies_in_radius(global_position + aim * 68.0, radius, dmg, stun, 210.0)
			_audio_manager.play_sfx("skill_rending_dash")
		"dash_back_volley":
			var move_dir := _movement_input()
			var dash_dir := move_dir.normalized() if move_dir.length_squared() > 0.01 else -_get_auto_aim_direction(520.0, true)
			var volley_dir := _get_auto_aim_direction(520.0, true)
			_start_skill_dash(dash_dir, 820.0, 0.24, 0.26)
			_spawn_class_skill_vfx(sid, global_position + volley_dir * 36.0, volley_dir.angle(), Vector2.ONE * 0.96)
			_fire_class_volley(volley_dir, maxi(3, count), dmg, 740.0, 480.0, c1, c2, 0.22, _resolve_skill_projectile_style(sid))
			_audio_manager.play_sfx("skill_phantom_vault")
		"cleave_arc":
			_spawn_class_skill_vfx(sid, global_position + aim * 54.0, aim.angle(), Vector2.ONE * (radius / 110.0))
			total_damage_dealt += _damage_enemies_in_cone(global_position, aim, radius, PI * 0.62, dmg, stun, 180.0)
			_audio_manager.play_sfx("attack")
		"cone_blast":
			_spawn_class_skill_vfx(sid, global_position + aim * 66.0, aim.angle(), Vector2.ONE * (radius / 115.0))
			total_damage_dealt += _damage_enemies_in_cone(global_position, aim, radius, PI * 0.42, dmg, stun, 150.0)
			_audio_manager.play_sfx("skill_volley")
		"spin_aoe":
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * (radius / 108.0))
			total_damage_dealt += _damage_enemies_in_radius(global_position, radius, dmg, stun, 250.0)
			_audio_manager.play_sfx("skill_spinning_blade")
		"slam_stun":
			_spawn_class_skill_vfx(sid, global_position + aim * 26.0, 0.0, Vector2.ONE * (radius / 105.0))
			total_damage_dealt += _damage_enemies_in_radius(global_position + aim * 26.0, radius, dmg, stun, 180.0)
			_audio_manager.play_sfx("skill_ground_impact")
		"projectile_pierce":
			_spawn_class_skill_vfx(sid, global_position + aim * 44.0, aim.angle(), Vector2.ONE * 0.95)
			_fire_class_projectile(aim, dmg, 880.0, 620.0, c2, c1, c1, 1.20, 3 + int(lv / 2), _resolve_skill_projectile_style(sid))
			_audio_manager.play_sfx("skill_shadow_shot")
		"projectile_volley":
			_spawn_class_skill_vfx(sid, global_position + aim * 36.0, aim.angle(), Vector2.ONE * 0.92)
			_fire_class_volley(aim, maxi(3, count + int((lv - 1) / 2)), dmg, 720.0, 500.0, c1, c2, 0.14, _resolve_skill_projectile_style(sid))
			_audio_manager.play_sfx("skill_volley")
		"shield_buff":
			var shield_frac := float(sdef.get("shield_frac", 0.30)) + float(lv - 1) * 0.04
			_shield_points = maxi(_shield_points, roundi(float(max_health) * shield_frac))
			_shield_time = 6.0
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * 1.1)
			if dmg > 0 and base_mult > 0.0:
				total_damage_dealt += _damage_enemies_in_radius(global_position, radius, dmg, stun, 220.0)
			_audio_manager.play_sfx("healing")
			queue_redraw()
		"warcry_buff":
			_warcry_buff_time = maxf(_warcry_buff_time, float(sdef.get("buff_duration", 5.0)) + float(lv - 1) * 0.5)
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * 1.15)
			_audio_manager.play_sfx("boss_entrance")
			queue_redraw()
		"heal_aura":
			if float(sdef.get("buff_duration", 0.0)) > 0.0:
				_warcry_buff_time = maxf(_warcry_buff_time, float(sdef.get("buff_duration", 4.0)))
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * (radius / 110.0))
			total_damage_dealt += _damage_enemies_in_radius(global_position, radius, dmg, stun, 140.0)
		"blink_strike":
			var blink_target := _get_nearest_enemy_in_range(380.0)
			var dest := blink_target.global_position if blink_target != null else global_position + aim * 170.0
			dest = _clamp_mobility_position_to_room(dest, true)
			_exit_transition_block_time = maxf(_exit_transition_block_time, 0.45)
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * 0.78)
			global_position = dest
			_invulnerability_time = maxf(_invulnerability_time, 0.30)
			_spawn_class_skill_vfx(sid, global_position, aim.angle(), Vector2.ONE * (radius / 105.0))
			total_damage_dealt += _damage_enemies_in_radius(global_position, radius, dmg, stun, 170.0)
			_audio_manager.play_sfx("dash")
		"nova_ring":
			_spawn_class_skill_vfx(sid, global_position, 0.0, Vector2.ONE * (radius / 100.0))
			total_damage_dealt += _damage_enemies_in_radius(global_position, radius, dmg, stun, 240.0)
			if count >= 8:
				var nova_style := _resolve_skill_projectile_style(sid)
				for k in range(count):
					var ang := TAU * float(k) / float(count)
					var dir := Vector2(cos(ang), sin(ang))
					_fire_class_projectile(dir, maxi(1, roundi(float(dmg) * 0.42)), 640.0, 420.0, c2, c1, c1, 1.05, 1, nova_style)
			var s_frac := float(sdef.get("shield_frac", 0.0))
			if s_frac > 0.0:
				_shield_points = maxi(_shield_points, roundi(float(max_health) * s_frac))
				_shield_time = 6.0
			_audio_manager.play_sfx("skill_ground_impact")
		"meteor_aoe":
			var focus_enemy := _get_nearest_enemy_in_range(440.0)
			var center := focus_enemy.global_position if focus_enemy != null else global_position + aim * 165.0
			var strikes := maxi(1, count)
			for i in range(strikes):
				var offset := Vector2.ZERO if i == 0 else Vector2(cos(TAU * float(i) / float(strikes)), sin(TAU * float(i) / float(strikes))) * 76.0
				var strike_pos := center + offset
				_spawn_class_skill_vfx(sid, strike_pos, 0.0, Vector2.ONE * (radius / 115.0))
				var strike_dmg := maxi(1, roundi(float(dmg) / (1.0 + float(strikes - 1) * 0.45)))
				total_damage_dealt += _damage_enemies_in_radius(strike_pos, radius * 0.78, strike_dmg, stun, 180.0)
			var m_shield := float(sdef.get("shield_frac", 0.0))
			if m_shield > 0.0:
				_shield_points = maxi(_shield_points, roundi(float(max_health) * m_shield))
				_shield_time = 6.5
			_audio_manager.play_sfx("skill_ground_impact")
		"chain_arc":
			var targets: Array[Node2D] = []
			for candidate in get_tree().get_nodes_in_group("enemies"):
				var e := candidate as Node2D
				if e != null and e.is_visible_in_tree() and e.has_method("take_damage") and e.global_position.distance_to(global_position) <= radius:
					var hp: Variant = e.get("health")
					if hp != null and int(hp) > 0:
						targets.append(e)
			targets.sort_custom(func(a: Node2D, b: Node2D) -> bool:
				return a.global_position.distance_squared_to(global_position) < b.global_position.distance_squared_to(global_position)
			)
			var hits := mini(maxi(3, count), targets.size())
			var prev_pos := global_position
			for i in range(hits):
				var enemy_node := targets[i]
				var mid := (prev_pos + enemy_node.global_position) * 0.5
				var seg := enemy_node.global_position - prev_pos
				_spawn_class_skill_vfx(sid, mid, seg.angle(), Vector2(maxf(0.55, seg.length() / 220.0), 0.72))
				total_damage_dealt += _apply_skill_damage_to_enemy(enemy_node, dmg, stun)
				prev_pos = enemy_node.global_position
			if hits == 0:
				_spawn_class_skill_vfx(sid, global_position + aim * 90.0, aim.angle(), Vector2.ONE * 0.9)
			_audio_manager.play_sfx("skill_shadow_shot")
		"pull_vortex":
			var vortex_center := global_position + aim * 72.0
			_spawn_class_skill_vfx(sid, vortex_center, 0.0, Vector2.ONE * (radius / 108.0))
			for candidate in get_tree().get_nodes_in_group("enemies"):
				var e := candidate as Node2D
				if e == null or not e.is_visible_in_tree() or not e.has_method("take_damage"):
					continue
				if e.global_position.distance_to(vortex_center) <= radius:
					if e is FacilityEnemy:
						e.global_position = e.global_position.lerp(vortex_center, 0.62)
					total_damage_dealt += _apply_skill_damage_to_enemy(e, dmg, stun)
			_audio_manager.play_sfx("skill_spinning_blade")
		_:
			_spawn_class_skill_vfx(sid, global_position + aim * 44.0, aim.angle(), Vector2.ONE)
			total_damage_dealt += _damage_enemies_in_radius(global_position + aim * 44.0, radius, dmg, stun, 150.0)
			_audio_manager.play_sfx("attack")

	var heal_frac := ClassSkillCatalog.get_skill_heal_fraction(sid, lv)
	if heal_frac > 0.0:
		var restored := _apply_damage_based_skill_heal(total_damage_dealt, heal_frac)
		if shape == "heal_aura":
			_audio_manager.play_sfx("healing" if restored > 0 else "attack")
	elif shape == "heal_aura":
		_audio_manager.play_sfx("attack")


func _apply_damage_based_skill_heal(total_damage_dealt: int, heal_frac: float) -> int:
	if total_damage_dealt <= 0 or heal_frac <= 0.0:
		return 0
	var heal_amount := maxi(1, roundi(float(total_damage_dealt) * heal_frac))
	var restored := restore_health(heal_amount)
	if restored > 0:
		_show_healing_effect()
	return restored


func _apply_skill_damage_to_enemy(
	enemy: Node2D,
	damage: int,
	stun_duration: float = 0.0,
	knockback_direction: Vector2 = Vector2.ZERO,
	knockback_strength: float = 0.0
) -> int:
	if enemy == null or not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
		return 0
	var applied_damage := maxi(1, damage)
	var hp_before_var: Variant = enemy.get("health")
	var has_health_prop := hp_before_var != null
	var hp_before := int(hp_before_var) if has_health_prop else applied_damage
	if has_health_prop and hp_before <= 0:
		return 0
	enemy.call("take_damage", applied_damage)
	var dealt := applied_damage
	if has_health_prop:
		var hp_after := int(enemy.get("health")) if is_instance_valid(enemy) else 0
		dealt = maxi(0, hp_before - hp_after)
	if dealt > 0:
		if stun_duration > 0.0 and is_instance_valid(enemy) and enemy.has_method("apply_stun"):
			enemy.call("apply_stun", stun_duration)
		if knockback_strength > 0.0 and is_instance_valid(enemy) and enemy.has_method("apply_knockback"):
			enemy.call("apply_knockback", knockback_direction, knockback_strength)
	return dealt


func _damage_enemies_in_cone(origin: Vector2, dir: Vector2, radius: float, half_angle: float, damage: int, stun: float, knockback: float) -> int:
	var safe_dir := dir.normalized() if dir.length_squared() > 0.01 else Vector2.DOWN
	var total_damage_dealt := 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if enemy == null or not enemy.is_visible_in_tree() or not enemy.has_method("take_damage"):
			continue
		var offset := enemy.global_position - origin
		var dist := offset.length()
		if dist > radius:
			continue
		if dist <= 36.0 or absf(safe_dir.angle_to(offset.normalized())) <= half_angle:
			var kb_dir := offset.normalized() if dist > 0.01 else safe_dir
			total_damage_dealt += _apply_skill_damage_to_enemy(enemy, damage, stun, kb_dir, knockback)
	return total_damage_dealt


func _resolve_skill_projectile_style(sid: String) -> String:
	match sid:
		"sw_crimson_wave":
			return "crimson_wave"
		"tk_anvil_throw":
			return "iron_anvil"
		"mg_arcane_bolt":
			return "arcane_lance"
		"mg_prism_fan":
			return "prism_shard"
		"mg_astral_cataclysm":
			return "astral_star"
		"mk_piercing_bolt":
			return "piercing_rail"
		"mk_quick_volley", "mk_phantom_vault":
			return "ranger_bolt"
		"mk_shadow_shot":
			return "shadow_bolt"
		"mk_venom_salvo":
			return "venom_dart"
		"mk_starfall_barrage":
			return "astral_star"
		_:
			match player_class:
				"mage":
					return "arcane_orb"
				"marksman":
					return "ranger_bolt"
				"swordsman":
					return "crimson_wave"
				"tank":
					return "iron_anvil"
				_:
					return "arcane_orb"


func _fire_class_projectile(dir: Vector2, dmg: int, speed: float, max_range: float, body_col: Color, glow_col: Color, trail_col: Color, scale_mult: float, pierce: int, style_id: String = "") -> void:
	if get_parent() == null:
		return
	var proj: CrossbowProjectile = null
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool != null:
		proj = pool.spawn(get_parent(), dir, dmg, speed, max_range, "ClassSkillProjectile", &"enemies", pierce)
	else:
		var weapon := WEAPON_CONFIGS[1] as WeaponConfig
		if weapon != null and weapon.projectile_scene != null:
			proj = weapon.projectile_scene.instantiate() as CrossbowProjectile
			if proj != null:
				proj.name = "ClassSkillProjectile"
				proj.configure(dir, dmg, speed, max_range, &"enemies", pierce)
				get_parent().add_child(proj)
	if proj == null:
		return
	proj.global_position = global_position + dir * 28.0
	if not style_id.is_empty() and proj.has_method("set_projectile_style"):
		proj.call("set_projectile_style", style_id, scale_mult, trail_col)
	elif proj.has_method("set_tinted_visuals"):
		proj.call("set_tinted_visuals", body_col, glow_col, trail_col, scale_mult)


func _fire_class_volley(dir: Vector2, bolt_count: int, dmg: int, speed: float, max_range: float, c1: Color, c2: Color, step_angle: float, style_id: String = "") -> void:
	var half := float(bolt_count - 1) * 0.5
	for i in range(bolt_count):
		var spread := (float(i) - half) * step_angle
		_fire_class_projectile(dir.rotated(spread), dmg, speed, max_range, c2, c1, c1, 1.05, 0, style_id)


static func _get_additive_vfx_material() -> CanvasItemMaterial:
	if _additive_vfx_material == null:
		_additive_vfx_material = CanvasItemMaterial.new()
		_additive_vfx_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive_vfx_material


func _spawn_class_skill_vfx(sid: String, world_pos: Vector2, rot: float, vfx_scale: Vector2) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var frames := _get_class_skill_vfx_frames(sid)
	if frames == null:
		return
	var fx := AnimatedSprite2D.new()
	fx.name = "ClassSkillVfx_%s" % sid
	fx.sprite_frames = frames
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fx.global_position = world_pos + Vector2(0.0, -18.0)
	fx.rotation = rot
	fx.scale = vfx_scale
	fx.z_index = 5
	# Layered additive bloom overlay for high-depth flashy roguelike luminescence
	var bloom := AnimatedSprite2D.new()
	bloom.name = "AdditiveBloom"
	bloom.sprite_frames = frames
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.material = _get_additive_vfx_material()
	bloom.scale = Vector2.ONE * 1.14
	bloom.modulate = Color(1.0, 1.0, 1.0, 0.56)
	bloom.z_index = 1
	fx.add_child(bloom)
	get_parent().add_child(fx)
	fx.animation_finished.connect(fx.queue_free)
	fx.play("vfx")
	bloom.play("vfx")


static func _get_class_skill_vfx_frames(sid: String) -> SpriteFrames:
	if _class_vfx_cache.has(sid):
		return _class_vfx_cache[sid] as SpriteFrames
	var tex := load(ClassSkillCatalog.get_skill_vfx_path(sid)) as Texture2D
	if tex == null:
		return null
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("vfx")
	sf.set_animation_speed("vfx", 26.0)
	sf.set_animation_loop("vfx", false)
	for i in range(16):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(float(i) * 256.0, 0.0, 256.0, 256.0)
		sf.add_frame("vfx", atlas)
	_class_vfx_cache[sid] = sf
	return sf


func _spawn_tank_block_vfx(kind: StringName, world_pos: Vector2, rot: float, vfx_scale: Vector2) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var frames := _get_tank_block_vfx_frames(kind)
	if frames == null:
		return
	var fx := AnimatedSprite2D.new()
	fx.name = "TankBlockVfx_%s" % String(kind)
	fx.sprite_frames = frames
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fx.global_position = world_pos
	fx.rotation = rot
	fx.scale = vfx_scale
	fx.z_index = 6
	var bloom := AnimatedSprite2D.new()
	bloom.name = "AdditiveBloom"
	bloom.sprite_frames = frames
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.material = _get_additive_vfx_material()
	bloom.scale = Vector2.ONE * 1.16
	bloom.modulate = Color(1.0, 1.0, 1.0, 0.58)
	bloom.z_index = 1
	fx.add_child(bloom)
	get_parent().add_child(fx)
	fx.animation_finished.connect(fx.queue_free)
	fx.play("vfx")
	bloom.play("vfx")


static func _get_tank_block_vfx_frames(kind: StringName) -> SpriteFrames:
	if _tank_block_vfx_cache.has(kind):
		return _tank_block_vfx_cache[kind] as SpriteFrames
	if not TANK_BLOCK_VFX_SHEETS.has(kind):
		return null
	var spec: Dictionary = TANK_BLOCK_VFX_SHEETS[kind] as Dictionary
	var tex := load(str(spec["path"])) as Texture2D
	if tex == null:
		return null
	var count := int(spec.get("frames", 8))
	var fw := float(tex.get_width()) / float(maxi(1, count))
	var fh := float(tex.get_height())
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("vfx")
	sf.set_animation_speed("vfx", float(spec.get("fps", 24.0)))
	sf.set_animation_loop("vfx", false)
	for i in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(float(i) * fw, 0.0, fw, fh)
		sf.add_frame("vfx", atlas)
	_tank_block_vfx_cache[kind] = sf
	return sf


func _start_skill_dash(direction: Vector2, speed: float, duration: float, invuln_duration: float) -> void:
	var dir := direction.normalized()
	if dir.length_squared() < 0.01:
		dir = _facing.normalized() if _facing.length_squared() > 0.01 else Vector2.DOWN
	_skill_dash_direction = dir
	_skill_dash_speed = speed
	_skill_dash_duration = duration
	_skill_dash_time = duration
	_skill_afterimage_timer = 0.0
	_invulnerability_time = maxf(_invulnerability_time, invuln_duration)
	_exit_transition_block_time = maxf(_exit_transition_block_time, duration + 0.25)


func _play_directional_skill_vfx(anim_name: String, direction: Vector2, vfx_scale: Vector2) -> void:
	if not is_instance_valid(_skill_vfx_sprite) or _skill_vfx_sprite.sprite_frames == null:
		return
	if not _skill_vfx_sprite.sprite_frames.has_animation(anim_name):
		return
	var dir := direction.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	_skill_vfx_sprite.position = Vector2(0.0, -28.0) + dir * 24.0
	_skill_vfx_sprite.rotation = dir.angle()
	_skill_vfx_sprite.scale = vfx_scale
	_skill_vfx_sprite.visible = true
	_skill_vfx_sprite.frame = 0
	_skill_vfx_sprite.play(anim_name)


func _get_skill_sound(skill_id: StringName) -> String:
	match skill_id:
		&"phantom_vault":
			return "skill_phantom_vault"
		&"volley":
			return "skill_volley"
		&"shadow_shot":
			return "skill_shadow_shot"
		&"rending_dash":
			return "skill_rending_dash"
		&"spinning_blade":
			return "skill_spinning_blade"
		&"ground_impact":
			return ""
	return "attack"


func _play_skill_animation(skill_id: StringName) -> void:
	if _skill_sprite == null or _skill_sprite.sprite_frames == null:
		push_error("The player skill animation frames are unavailable.")
		_active_skill_id = &""
		return
	var animation_name := StringName("skill_%s" % skill_id)
	if not _skill_sprite.sprite_frames.has_animation(animation_name):
		push_error("Player skill animation is not available: %s" % animation_name)
		_active_skill_id = &""
		return
	_stop_skill_motion_tween()
	var orient_dir := _active_skill_aim_direction if _active_skill_aim_direction.length_squared() > 0.01 else _facing
	if absf(orient_dir.x) > 0.08:
		_last_horizontal_flip = orient_dir.x < 0.0
	_animated_sprite.visible = false
	_directional_sprite.visible = false
	_skill_sprite.visible = true
	_skill_sprite.rotation = 0.0
	_skill_sprite.flip_h = _last_horizontal_flip
	_skill_sprite.position = SKILL_SPRITE_BASE_POSITION
	_skill_sprite.scale = SKILL_SPRITE_BASE_SCALE
	_skill_sprite.speed_scale = 1.0
	_skill_sprite.frame = 0
	_skill_sprite.play(animation_name)
	_update_equipped_sprites()


func _on_skill_frame_changed() -> void:
	if _active_skill_id == &"" or _skill_sprite == null:
		return
	var frame := _skill_sprite.frame
	if _active_skill_id == &"volley":
		if frame == 3 or frame == 5:
			var frame_key := "%s_%d" % [_active_skill_id, frame]
			if not _active_skill_effect_frames.has(frame_key):
				_active_skill_effect_frames[frame_key] = true
				_fire_volley_burst()
		return
	if _active_skill_id == &"rending_dash":
		if frame in [2, 3, 4]:
			var rend_key := "rending_dash_%d" % frame
			if not _active_skill_effect_frames.has(rend_key):
				_active_skill_effect_frames[rend_key] = true
				_fire_rending_dash_tick(frame)
		return
	if _active_skill_id == &"phantom_vault":
		if frame == 3 or frame == 4:
			var vault_key := "phantom_vault_%d" % frame
			if not _active_skill_effect_frames.has(vault_key):
				_active_skill_effect_frames[vault_key] = true
				_fire_phantom_vault_burst(frame)
		return
	var impact_frame := 4
	if frame == impact_frame and not _active_skill_effect_frames.has(frame):
		_active_skill_effect_frames[frame] = true
		_fire_active_skill_effect()


func _skill_level(skill_id: StringName) -> int:
	return clampi(int(_skill_upgrade_levels.get(String(skill_id), 0)), 0, 5)


func is_skill_unlocked(skill_id: StringName) -> bool:
	return _skill_level(skill_id) > 0


func _skill_bonus_ranks(skill_id: StringName) -> int:
	return maxi(0, _skill_level(skill_id) - 1)


func _skill_damage_mult(skill_id: StringName, per_rank: float) -> float:
	return 1.0 + float(_skill_bonus_ranks(skill_id)) * per_rank


func _effective_skill_cooldown(definition: Dictionary) -> float:
	var base_cd := float(definition["cooldown"])
	var skill_id: StringName = definition["id"]
	if skill_id in [&"rending_dash", &"phantom_vault"]:
		var reduction := clampf(1.0 - float(_skill_bonus_ranks(skill_id)) * 0.07, 0.55, 1.0)
		return base_cd * reduction
	return base_cd


func _fire_rending_dash_tick(frame: int) -> void:
	var is_finisher := frame == 4
	var base_mult := 0.90 if is_finisher else (0.68 if frame == 3 else 0.62)
	var mult := base_mult * _skill_damage_mult(&"rending_dash", 0.12)
	var radius := (RENDING_DASH_RADIUS + 14.0) if is_finisher else RENDING_DASH_RADIUS
	var hit_center := global_position + _active_skill_aim_direction * 34.0
	_damage_enemies_in_radius(
		hit_center,
		radius,
		roundi(attack_damage * _sword_damage_multiplier * mult),
		0.25 if is_finisher else 0.0,
		140.0 if is_finisher else 45.0
	)
	_play_skill_slash_effect(_active_skill_aim_direction)
	_play_skill_impact_punch(
		_active_skill_aim_direction * (7.0 if is_finisher else 4.0),
		Vector2(1.10, 0.92) if is_finisher else Vector2(1.06, 0.95),
		0.14
	)
	if is_finisher:
		_trigger_camera_shake(4.0, 0.14)
	_audio_manager.play_sfx("melee_impact")


func _fire_phantom_vault_burst(frame: int) -> void:
	var aim_dir := _active_skill_aim_direction
	var aim_target := _get_ranged_target(_current_weapon().projectile_range * 1.35)
	if aim_target != null:
		var to_target := aim_target.global_position - global_position
		if to_target.length_squared() > 0.01:
			aim_dir = to_target.normalized()
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return
	var vault_mult := _skill_damage_mult(&"phantom_vault", 0.12)
	if frame == 3:
		# 3-bolt luminous emerald spectral fan mid-dash
		var bolt_dmg := maxi(1, roundi(attack_damage * _crossbow_damage_multiplier * 0.72 * vault_mult))
		for angle in [-0.14, 0.0, 0.14]:
			var dir := aim_dir.rotated(angle)
			var projectile := pool.spawn(
				get_parent(),
				dir,
				bolt_dmg,
				_current_weapon().projectile_speed * 1.25,
				_current_weapon().projectile_range * 1.15,
				"PhantomVaultBolt",
				&"enemies"
			)
			if projectile != null:
				projectile.global_position = global_position + dir * 28.0
				if projectile.has_method("set_phantom_visuals"):
					projectile.call("set_phantom_visuals")
		_play_skill_impact_punch(-aim_dir * 4.5, Vector2(1.07, 0.94), 0.12)
		_audio_manager.play_sfx("crossbow_fire")
	elif frame == 4:
		# Follow-up piercing phantom finisher bolt
		var pierce_dmg := maxi(1, roundi(attack_damage * _crossbow_damage_multiplier * 1.0 * vault_mult))
		var projectile := pool.spawn(
			get_parent(),
			aim_dir,
			pierce_dmg,
			_current_weapon().projectile_speed * 1.32,
			_current_weapon().projectile_range * 1.25,
			"PhantomVaultBolt",
			&"enemies",
			1
		)
		if projectile != null:
			projectile.global_position = global_position + aim_dir * 30.0
			if projectile.has_method("set_phantom_visuals"):
				projectile.call("set_phantom_visuals")
		_audio_manager.play_sfx("crossbow_fire")


func _fire_active_skill_effect() -> void:
	match _active_skill_id:
		&"shadow_shot":
			var shadow_bonus := _skill_bonus_ranks(&"shadow_shot")
			var shadow_mult := _skill_damage_mult(&"shadow_shot", 0.14)
			var extra_pierce := int(shadow_bonus / 2)
			_fire_skill_projectile(
				roundi(attack_damage * _crossbow_damage_multiplier * 2.4 * shadow_mult),
				_current_weapon().projectile_speed * 0.85,
				_current_weapon().projectile_range * 1.4,
				"ShadowShot",
				4 + extra_pierce
			)
			_play_skill_impact_punch(Vector2(-7.0 if not _last_horizontal_flip else 7.0, 0.0), Vector2(1.10, 0.92), 0.16)
			_trigger_camera_shake(5.0, 0.16)
		&"spinning_blade":
			var spin_bonus := _skill_bonus_ranks(&"spinning_blade")
			var spin_mult := _skill_damage_mult(&"spinning_blade", 0.12)
			var spin_radius := SPINNING_BLADE_RADIUS + float(spin_bonus) * 14.0
			var impact_center := global_position + _active_skill_aim_direction * SPINNING_BLADE_AIM_OFFSET
			_damage_enemies_in_radius(
				impact_center,
				spin_radius,
				roundi(attack_damage * _sword_damage_multiplier * 1.10 * spin_mult),
				0.0,
				SPINNING_BLADE_KNOCKBACK_SPEED
			)
			_play_spinning_blade_effect(impact_center)
			_play_skill_impact_punch(Vector2.ZERO, Vector2(1.09, 0.93), 0.18)
			_audio_manager.play_sfx("melee_impact")
		&"ground_impact":
			var impact_bonus := _skill_bonus_ranks(&"ground_impact")
			var impact_mult := _skill_damage_mult(&"ground_impact", 0.14)
			_damage_enemies_in_radius(
				global_position,
				GROUND_IMPACT_RADIUS,
				roundi(attack_damage * _sword_damage_multiplier * 1.95 * impact_mult),
				0.8 + float(impact_bonus) * 0.18
			)
			_play_ground_impact_effect()
			_play_skill_impact_punch(Vector2(0.0, 5.0), Vector2(1.14, 0.88), 0.20)
			_trigger_camera_shake(8.5, 0.24)
			_audio_manager.play_sfx("skill_ground_impact")


func _fire_skill_projectile(
	projectile_damage: int,
	projectile_speed: float,
	projectile_range: float,
	projectile_name: String,
	pierce_count: int = 0
) -> void:
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return
	var projectile := pool.spawn(
		get_parent(),
		_facing,
		maxi(1, projectile_damage),
		projectile_speed,
		projectile_range,
		projectile_name,
		&"enemies",
		pierce_count
	)
	if projectile != null:
		projectile.global_position = global_position + _facing * 30.0
		if projectile_name == "ShadowShot":
			projectile.set_shadow_visuals()
		elif player_class == "mage" and projectile.has_method("set_projectile_style"):
			projectile.call("set_projectile_style", "arcane_lance", 1.15)
		elif player_class == "marksman" and projectile.has_method("set_projectile_style"):
			projectile.call("set_projectile_style", "ranger_bolt", 1.05)
	_audio_manager.play_sfx("crossbow_fire")


func _fire_volley_burst() -> void:
	var target := _get_ranged_target(_current_weapon().projectile_range * 1.5)
	var center := (
		target.global_position
		if target != null
		else global_position + _facing * 240.0
	)
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return
	var volley_bonus := _skill_bonus_ranks(&"volley")
	var volley_mult := _skill_damage_mult(&"volley", 0.12)
	var bolt_count := 6 + int(volley_bonus / 2)
	var damage_per_bolt := maxi(1, roundi(attack_damage * _crossbow_damage_multiplier * 0.48 * volley_mult))
	var half_span := float(bolt_count - 1) * 0.5
	for bolt_index in range(bolt_count):
		var horizontal_offset := (float(bolt_index) - half_span) * 44.0
		var landing_position := center + Vector2(horizontal_offset, 0.0)
		var spawn_position := landing_position + Vector2(
			(float(bolt_index % 3) - 1.0) * 30.0,
			-260.0 - float(bolt_index % 2) * 35.0
		)
		var bolt_direction := (landing_position - spawn_position).normalized()
		var projectile := pool.spawn(
			get_parent(),
			bolt_direction,
			damage_per_bolt,
			620.0,
			360.0,
			"VolleyBolt",
			&"enemies"
		)
		if projectile != null:
			projectile.global_position = spawn_position
			if player_class == "mage" and projectile.has_method("set_projectile_style"):
				projectile.call("set_projectile_style", "prism_shard", 0.95)
			elif player_class == "marksman" and projectile.has_method("set_projectile_style"):
				projectile.call("set_projectile_style", "ranger_bolt", 0.95)
	_audio_manager.play_sfx("crossbow_fire")


func _start_skill_melee(
	damage_multiplier: float,
	active_time: float,
	length_multiplier: float,
	show_regular_slash: bool = true
) -> void:
	var weapon := _current_weapon()
	_melee_hit_targets.clear()
	_melee_damage = maxi(1, roundi(attack_damage * _sword_damage_multiplier * damage_multiplier))
	if _melee_shape != null:
		_melee_shape.radius = clampf(weapon.hitbox_radius * 1.8, 4.0, 48.0)
		_melee_shape.height = clampf(weapon.hitbox_length * length_multiplier, 24.0, 180.0)
	_update_melee_hitbox_transform(weapon)
	_melee_hitbox.position = _active_skill_aim_direction * weapon.hitbox_offset * QUICK_SLASH_REACH_MULTIPLIER
	_melee_active_time = active_time
	_melee_window_open = true
	_melee_hitbox.set_deferred("monitoring", true)
	if show_regular_slash:
		_show_slash_effect()


func _damage_enemies_in_radius(
	center: Vector2,
	radius: float,
	damage: int,
	stun_duration: float,
	knockback_strength: float = 0.0
) -> int:
	var radius_squared := radius * radius
	var total_damage_dealt := 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if enemy == null or not enemy.is_visible_in_tree() or enemy.global_position.distance_squared_to(center) > radius_squared:
			continue
		if enemy.has_method("take_damage"):
			var knockback_direction := enemy.global_position - center
			if knockback_direction.length_squared() <= 0.01:
				knockback_direction = _active_skill_aim_direction
			total_damage_dealt += _apply_skill_damage_to_enemy(enemy, damage, stun_duration, knockback_direction, knockback_strength)
	return total_damage_dealt


func _on_skill_animation_finished() -> void:
	if _active_skill_id == &"":
		return
	_active_skill_id = &""
	_stop_skill_motion_tween()
	_skill_sprite.position = SKILL_SPRITE_BASE_POSITION
	_skill_sprite.scale = SKILL_SPRITE_BASE_SCALE
	_skill_sprite.rotation = 0.0
	_skill_sprite.visible = false
	_update_facing_pose(0.0)
	_update_equipped_sprites()
	_update_sprite_animation()


func _cancel_skill_animation() -> void:
	_active_skill_id = &""
	_active_skill_effect_frames.clear()
	_skill_dash_time = 0.0
	_skill_afterimage_timer = 0.0
	_stop_skill_motion_tween()
	_stop_sword_skill_effects()
	if is_instance_valid(_skill_sprite):
		_skill_sprite.stop()
		_skill_sprite.position = SKILL_SPRITE_BASE_POSITION
		_skill_sprite.scale = SKILL_SPRITE_BASE_SCALE
		_skill_sprite.rotation = 0.0
		_skill_sprite.visible = false
	if is_instance_valid(_skill_vfx_sprite):
		_skill_vfx_sprite.stop()
		_skill_vfx_sprite.visible = false
	if _uses_custom_class_rig():
		if is_instance_valid(_animated_sprite):
			_animated_sprite.visible = true
		if is_instance_valid(_directional_sprite):
			_directional_sprite.visible = false
	else:
		if is_instance_valid(_animated_sprite):
			_animated_sprite.visible = false
		if is_instance_valid(_directional_sprite):
			_directional_sprite.visible = true


func _stop_skill_motion_tween() -> void:
	if _skill_motion_tween != null and _skill_motion_tween.is_running():
		_skill_motion_tween.kill()
	_skill_motion_tween = null


func _stop_sword_skill_effects() -> void:
	if _skill_slash_tween != null:
		var slash_finished := Callable(self, "_on_skill_slash_effect_finished")
		if _skill_slash_tween.finished.is_connected(slash_finished):
			_skill_slash_tween.finished.disconnect(slash_finished)
		if _skill_slash_tween.is_running():
			_skill_slash_tween.kill()
	if _skill_spin_tween != null:
		var spin_finished := Callable(self, "_on_spinning_blade_effect_finished")
		if _skill_spin_tween.finished.is_connected(spin_finished):
			_skill_spin_tween.finished.disconnect(spin_finished)
		if _skill_spin_tween.is_running():
			_skill_spin_tween.kill()
	if _skill_impact_tween != null:
		var impact_finished := Callable(self, "_on_ground_impact_effect_finished")
		if _skill_impact_tween.finished.is_connected(impact_finished):
			_skill_impact_tween.finished.disconnect(impact_finished)
		if _skill_impact_tween.is_running():
			_skill_impact_tween.kill()
	_skill_slash_tween = null
	_skill_spin_tween = null
	_skill_impact_tween = null
	if is_instance_valid(_skill_slash_effect):
		_skill_slash_effect.visible = false
	if is_instance_valid(_skill_spin_ring):
		_skill_spin_ring.visible = false
	if is_instance_valid(_skill_impact_ring):
		_skill_impact_ring.visible = false


func _emit_skill_state() -> void:
	skill_state_changed.emit(get_current_weapon_id(), _slot_cooldowns.duplicate())


func get_current_weapon_id() -> StringName:
	return ClassSkillCatalog.get_class_def(player_class)["weapon_id"] as StringName


func get_current_weapon_name() -> String:
	return str(ClassSkillCatalog.get_class_def(player_class)["weapon_name"])


func _current_weapon() -> WeaponConfig:
	return WEAPON_CONFIGS[_active_weapon_index] as WeaponConfig


func _update_equipped_sprites() -> void:
	if _sword_sprite == null or _crossbow_sprite == null:
		return
	if _uses_custom_class_rig():
		_sword_sprite.visible = false
		_crossbow_sprite.visible = false
		return
	var is_sword_equipped := _active_weapon_index == 0
	var uses_baked_melee_pose := _action_animation == &"melee_attack"
	var uses_baked_ranged_pose := _action_animation == &"ranged_attack"
	var uses_baked_skill_pose := not _active_skill_id.is_empty()
	var movement_ratio := clampf(velocity.length() / maxf(movement_speed, 1.0), 0.0, 1.0)
	var sway := sin(_weapon_pose_time * (11.0 if movement_ratio > 0.05 else 2.8))
	var hand_side := -1.0 if _facing_direction == &"left" else 1.0
	_weapon_pivot.position = Vector2(hand_side * 14.0, -22.0 + sway * lerpf(0.5, 1.2, movement_ratio))
	_weapon_pivot.rotation = _facing.angle() + PI * 0.5
	_weapon_pivot.z_index = -1 if _facing_direction == &"up" else 1
	_sword_sprite.visible = is_sword_equipped and not uses_baked_melee_pose and not uses_baked_skill_pose
	_sword_sprite.position = Vector2.ZERO
	_sword_sprite.rotation = 0.0
	_crossbow_sprite.visible = not is_sword_equipped and not uses_baked_ranged_pose and not uses_baked_skill_pose
	_crossbow_sprite.position = Vector2.ZERO
	_crossbow_sprite.rotation = PI


func _start_melee_attack(weapon: WeaponConfig) -> void:
	_melee_hit_targets.clear()
	_melee_window_open = false
	var buff_mult := 1.35 if _warcry_buff_time > 0.0 else 1.0
	_melee_damage = maxi(1, roundi(attack_damage * weapon.damage_multiplier * _sword_damage_multiplier * buff_mult))
	_melee_windup_time = 0.0
	_melee_active_time = 0.0
	var class_reach := _get_melee_attack_range()
	if _melee_shape != null:
		var radius := 36.0 if player_class == "tank" else 34.0
		_melee_shape.radius = radius
		_melee_shape.height = maxf(class_reach, radius * 2.0)
	_update_melee_hitbox_transform(weapon)
	_melee_hitbox.set_deferred("monitoring", false)


func _get_melee_attack_range() -> float:
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	return maxf(72.0, float(cdef.get("attack_range", 120.0)))


func _update_melee_hitbox_transform(_weapon: WeaponConfig) -> void:
	var attack_direction := _facing.normalized()
	if attack_direction.length_squared() < 0.01:
		attack_direction = Vector2.DOWN
	var class_reach := _get_melee_attack_range()
	_melee_hitbox.position = attack_direction * (class_reach * 0.5)
	_melee_hitbox.rotation = attack_direction.angle() - PI * 0.5


func _get_enemy_body_radius(body: Node2D) -> float:
	if body == null:
		return 0.0
	var col := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col != null and col.shape != null:
		if col.shape is CircleShape2D:
			return (col.shape as CircleShape2D).radius
		elif col.shape is CapsuleShape2D:
			return (col.shape as CapsuleShape2D).radius
	return 16.0


func _apply_melee_hit_to_target(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	var body_id := body.get_instance_id()
	if _melee_hit_targets.has(body_id):
		return
	_melee_hit_targets[body_id] = true
	body.call("take_damage", maxi(1, _melee_damage))
	if not _basic_attack_hit_bonus_granted and _resource_on_basic_hit > 0.0:
		_basic_attack_hit_bonus_granted = true
		_gain_class_resource(_resource_on_basic_hit)
	if _audio_manager != null:
		_audio_manager.play_sfx("melee_impact")
	_show_impact_effect(_melee_impact_effect, to_local(body.global_position), 0.05)


func _apply_melee_cone_hits() -> void:
	var class_reach := _get_melee_attack_range()
	var dir := _facing.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.DOWN
	var half_arc := PI * 0.48
	var overlap_ids: Dictionary = {}
	if _melee_hitbox != null and _melee_hitbox.monitoring:
		for overlap_body in _melee_hitbox.get_overlapping_bodies():
			if overlap_body is Node2D:
				overlap_ids[overlap_body.get_instance_id()] = true
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var body := candidate as Node2D
		if body == null or not body.is_visible_in_tree() or not body.has_method("take_damage"):
			continue
		var hp: Variant = body.get("health")
		if hp == null or int(hp) <= 0:
			continue
		var body_id := body.get_instance_id()
		if _melee_hit_targets.has(body_id):
			continue
		var offset := body.global_position - global_position
		var dist := offset.length()
		var body_radius := _get_enemy_body_radius(body)
		var in_overlap := overlap_ids.has(body_id)
		if not in_overlap and dist > class_reach + 14.0 + body_radius:
			continue
		if in_overlap or dist <= 44.0 + body_radius or absf(dir.angle_to(offset.normalized())) <= half_arc:
			_apply_melee_hit_to_target(body)


func _get_movement_aim_direction() -> Vector2:
	var movement := _movement_input()
	if movement.length_squared() > 0.01:
		return movement.normalized()
	return _facing.normalized() if _facing.length_squared() > 0.01 else Vector2.DOWN


func _get_auto_aim_target(maximum_range: float, prefer_line_of_sight: bool = false) -> Node2D:
	if _locked_target != null and not is_instance_valid(_locked_target):
		set_locked_target(null)
	if _is_enemy_in_auto_range(_locked_target, maximum_range, prefer_line_of_sight):
		return _locked_target
	var nearest_los: Node2D = null
	var nearest_los_dist_sq := maximum_range * maximum_range
	var nearest_any: Node2D = null
	var nearest_any_dist_sq := maximum_range * maximum_range
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if not _is_enemy_in_auto_range(enemy, maximum_range, false):
			continue
		var dist_sq := global_position.distance_squared_to(enemy.global_position)
		if dist_sq <= nearest_any_dist_sq:
			nearest_any = enemy
			nearest_any_dist_sq = dist_sq
		if prefer_line_of_sight and dist_sq <= nearest_los_dist_sq and _is_ranged_target_valid(enemy, maximum_range):
			nearest_los = enemy
			nearest_los_dist_sq = dist_sq
	if prefer_line_of_sight and nearest_los != null:
		return nearest_los
	return nearest_any


func _is_enemy_in_auto_range(candidate: Variant, maximum_range: float, require_los: bool = false) -> bool:
	if not is_instance_valid(candidate) or not (candidate is Node2D):
		return false
	var target_node := candidate as Node2D
	if (
		not target_node.is_inside_tree()
		or not target_node.is_visible_in_tree()
		or not target_node.is_in_group("enemies")
		or not target_node.has_method("take_damage")
		or not _is_node_in_active_room(target_node)
	):
		return false
	var hp: Variant = target_node.get("health")
	if hp == null or int(hp) <= 0:
		return false
	if global_position.distance_squared_to(target_node.global_position) > maximum_range * maximum_range:
		return false
	if require_los:
		return _is_ranged_target_valid(target_node, maximum_range)
	return true


func _get_auto_aim_direction(maximum_range: float, prefer_line_of_sight: bool = false) -> Vector2:
	var auto_target := _get_auto_aim_target(maximum_range, prefer_line_of_sight)
	if auto_target != null:
		var offset := auto_target.global_position - global_position
		if offset.length_squared() > 0.01:
			return offset.normalized()
	return _get_movement_aim_direction()


func _get_skill_aim_direction(_cursor_world_position: Vector2) -> Vector2:
	return _get_auto_aim_direction(MELEE_SKILL_AIM_RANGE, is_ranged_class())


func _get_enemy_near_aim_point(aim_point: Vector2) -> Node2D:
	var nearest_target: Node2D
	var nearest_distance_squared := SKILL_AIM_SNAP_RADIUS * SKILL_AIM_SNAP_RADIUS
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if not _is_ranged_target_valid(enemy, MELEE_SKILL_AIM_RANGE):
			continue
		var distance_squared := enemy.global_position.distance_squared_to(aim_point)
		if distance_squared <= nearest_distance_squared:
			nearest_target = enemy
			nearest_distance_squared = distance_squared
	return nearest_target


func _get_nearest_enemy_in_range(maximum_range: float) -> Node2D:
	var nearest_target: Node2D
	var nearest_distance_squared := maximum_range * maximum_range
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if not _is_ranged_target_valid(enemy, maximum_range):
			continue
		var distance_squared := enemy.global_position.distance_squared_to(global_position)
		if distance_squared < nearest_distance_squared:
			nearest_target = enemy
			nearest_distance_squared = distance_squared
	return nearest_target


func _setup_skill_effects() -> void:
	if _skill_slash_effect == null or _skill_spin_ring == null:
		push_error("The player scene is missing its authored sword skill effects.")
		return
	_skill_slash_effect.texture = _slash_effect.texture
	_skill_slash_effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_skill_slash_effect.visible = false
	_skill_spin_ring.width = 6.0
	_skill_spin_ring.default_color = Color("ff456b")
	_skill_spin_ring.closed = true
	_skill_spin_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_skill_spin_ring.visible = false
	var ring_points := PackedVector2Array()
	for point_index in 64:
		var angle := TAU * float(point_index) / 64.0
		ring_points.append(Vector2(cos(angle), sin(angle)) * SPINNING_BLADE_RADIUS)
	_skill_spin_ring.points = ring_points
	if _skill_impact_ring != null:
		_skill_impact_ring.width = 8.0
		_skill_impact_ring.default_color = Color("ff6c4c")
		_skill_impact_ring.closed = true
		_skill_impact_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_skill_impact_ring.visible = false
		var impact_points := PackedVector2Array()
		for point_index in 48:
			var angle := TAU * float(point_index) / 48.0
			impact_points.append(Vector2(cos(angle) * GROUND_IMPACT_RADIUS, sin(angle) * GROUND_IMPACT_RADIUS * 0.72))
		_skill_impact_ring.points = impact_points


func _play_skill_slash_effect(direction: Vector2) -> void:
	_stop_sword_skill_effects()
	_skill_slash_effect.visible = true
	_skill_slash_effect.position = Vector2(0.0, -34.0) + direction * 24.0
	_skill_slash_effect.rotation = direction.angle() - 0.55
	_skill_slash_effect.scale = Vector2.ONE * 0.052
	_skill_slash_effect.modulate = Color("fff0cb")
	_skill_slash_tween = create_tween()
	_skill_slash_tween.set_parallel(true)
	_skill_slash_tween.tween_property(
		_skill_slash_effect,
		"position",
		Vector2(0.0, -34.0) + direction * 68.0,
		0.2
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_skill_slash_tween.tween_property(
		_skill_slash_effect,
		"rotation",
		direction.angle() + 0.48,
		0.2
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_skill_slash_tween.tween_property(
		_skill_slash_effect,
		"scale",
		Vector2.ONE * 0.105,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_skill_slash_tween.tween_property(_skill_slash_effect, "modulate:a", 0.0, 0.2)
	_skill_slash_tween.finished.connect(
		_on_skill_slash_effect_finished,
		CONNECT_ONE_SHOT
	)


func _play_spinning_blade_effect(impact_center: Vector2) -> void:
	_stop_sword_skill_effects()
	_skill_spin_ring.position = impact_center - global_position
	_skill_spin_ring.rotation = 0.0
	_skill_spin_ring.scale = Vector2.ONE * 0.72
	_skill_spin_ring.modulate = Color("ff8a4c")
	_skill_spin_ring.visible = true
	_skill_slash_effect.position = impact_center - global_position + Vector2(0.0, -34.0)
	_skill_slash_effect.rotation = _active_skill_aim_direction.angle()
	_skill_slash_effect.scale = Vector2.ONE * 0.06
	_skill_slash_effect.modulate = Color("fff0cb")
	_skill_slash_effect.visible = true
	_skill_spin_tween = create_tween()
	_skill_spin_tween.set_parallel(true)
	_skill_spin_tween.tween_property(_skill_spin_ring, "scale", Vector2.ONE, 0.42)
	_skill_spin_tween.tween_property(_skill_spin_ring, "rotation", TAU, 0.42)
	_skill_spin_tween.tween_property(_skill_spin_ring, "modulate:a", 0.0, 0.42)
	_skill_spin_tween.tween_property(
		_skill_slash_effect,
		"rotation",
		_active_skill_aim_direction.angle() + TAU,
		0.42
	)
	_skill_spin_tween.tween_property(
		_skill_slash_effect,
		"scale",
		Vector2.ONE * 0.13,
		0.42
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_skill_spin_tween.tween_property(_skill_slash_effect, "modulate:a", 0.0, 0.42)
	_skill_spin_tween.finished.connect(
		_on_spinning_blade_effect_finished,
		CONNECT_ONE_SHOT
	)


func _on_skill_slash_effect_finished() -> void:
	_skill_slash_effect.visible = false
	_skill_slash_tween = null


func _on_spinning_blade_effect_finished() -> void:
	_skill_spin_ring.visible = false
	_skill_slash_effect.visible = false
	_skill_spin_tween = null


func _play_ground_impact_effect() -> void:
	if _skill_impact_ring == null:
		return
	if _skill_impact_tween != null and _skill_impact_tween.is_running():
		_skill_impact_tween.kill()
	_skill_impact_ring.position = Vector2(0.0, 6.0)
	_skill_impact_ring.scale = Vector2.ONE * 0.22
	_skill_impact_ring.modulate = Color("ff8c52")
	_skill_impact_ring.visible = true
	_skill_impact_tween = create_tween()
	_skill_impact_tween.set_parallel(true)
	_skill_impact_tween.tween_property(_skill_impact_ring, "scale", Vector2.ONE * 1.04, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_skill_impact_tween.tween_property(_skill_impact_ring, "modulate:a", 0.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_skill_impact_tween.finished.connect(_on_ground_impact_effect_finished, CONNECT_ONE_SHOT)


func _on_ground_impact_effect_finished() -> void:
	if is_instance_valid(_skill_impact_ring):
		_skill_impact_ring.visible = false
	_skill_impact_tween = null


func _play_skill_impact_punch(offset_delta: Vector2, scale_multiplier: Vector2, duration: float) -> void:
	if not is_instance_valid(_skill_sprite) or not _skill_sprite.visible:
		return
	_stop_skill_motion_tween()
	_skill_sprite.position = SKILL_SPRITE_BASE_POSITION + offset_delta
	_skill_sprite.scale = Vector2(
		SKILL_SPRITE_BASE_SCALE.x * scale_multiplier.x,
		SKILL_SPRITE_BASE_SCALE.y * scale_multiplier.y
	)
	_skill_motion_tween = create_tween()
	_skill_motion_tween.set_parallel(true)
	_skill_motion_tween.tween_property(
		_skill_sprite,
		"position",
		SKILL_SPRITE_BASE_POSITION,
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_skill_motion_tween.tween_property(
		_skill_sprite,
		"scale",
		SKILL_SPRITE_BASE_SCALE,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _trigger_camera_shake(intensity: float, duration: float) -> void:
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	var shake_tween := create_tween()
	var steps := 4
	var step_duration := duration / float(steps + 1)
	for step_index in range(steps):
		var decay := 1.0 - float(step_index) / float(steps)
		var sign_x := 1.0 if step_index % 2 == 0 else -1.0
		var sign_y := -1.0 if step_index % 2 == 0 else 1.0
		shake_tween.tween_property(
			camera,
			"offset",
			Vector2(sign_x * intensity * decay, sign_y * intensity * 0.7 * decay),
			step_duration
		)
	shake_tween.tween_property(camera, "offset", Vector2.ZERO, step_duration)


func _end_melee_attack() -> void:
	_melee_windup_time = 0.0
	_melee_active_time = 0.0
	_melee_window_open = false
	if _melee_hitbox != null:
		_melee_hitbox.set_deferred("monitoring", false)


func _fire_projectile(weapon: WeaponConfig) -> void:
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return
	var projectile := pool.spawn(
		get_parent(),
		_facing,
		roundi(attack_damage * weapon.damage_multiplier * _crossbow_damage_multiplier),
		weapon.projectile_speed,
		weapon.projectile_range,
		"CrossbowProjectile",
		&"enemies"
	)
	if projectile != null:
		projectile.global_position = global_position + _facing * 30.0
		if projectile.has_method("set_on_target_hit"):
			projectile.call("set_on_target_hit", Callable(self, "_on_basic_projectile_hit_enemy"))
		if player_class == "mage" and projectile.has_method("set_projectile_style"):
			projectile.call("set_projectile_style", "arcane_orb", 1.05)
		elif player_class == "marksman" and projectile.has_method("set_projectile_style"):
			projectile.call("set_projectile_style", "ranger_bolt", 1.0)


func _configure_reload_indicator() -> void:
	if _reload_indicator == null:
		push_error("The player scene is missing its authored ReloadIndicator node.")
		return
	_reload_indicator.min_value = 0.0
	_reload_indicator.max_value = 100.0
	_reload_indicator.value = 0.0
	_reload_indicator.show_percentage = true
	_reload_indicator.visible = false
	_reload_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reload_indicator.z_index = 4
	var background := StyleBoxFlat.new()
	background.bg_color = Color("1b211f")
	background.border_color = Color("63887b")
	background.set_border_width_all(1)
	background.set_corner_radius_all(2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("81edc8")
	fill.set_corner_radius_all(2)
	_reload_indicator.add_theme_stylebox_override("background", background)
	_reload_indicator.add_theme_stylebox_override("fill", fill)
	_reload_indicator.add_theme_font_size_override("font_size", 8)
	_reload_indicator.add_theme_color_override("font_color", Color("eafff6"))
	_reload_indicator.add_theme_color_override("font_outline_color", Color("15201d"))
	_reload_indicator.add_theme_constant_override("outline_size", 1)


func _update_reload_indicator() -> void:
	if _reload_indicator == null:
		return
	var reload_time := _basic_attack_cooldown if is_ranged_class() else 0.0
	var denom := maxf(0.1, _basic_attack_delay_duration)
	_reload_indicator.visible = reload_time > 0.01
	_reload_indicator.value = clampf(
		reload_time / denom * 100.0,
		0.0,
		100.0
	)


func set_locked_target(target: Variant) -> void:
	if _locked_target != null and not is_instance_valid(_locked_target):
		_locked_target = null
	var next_target: Node2D = null
	if is_instance_valid(target) and target is Node2D:
		var target_node := target as Node2D
		if (
			target_node.is_in_group("enemies")
			and target_node.is_inside_tree()
			and target_node.is_visible_in_tree()
			and int(target_node.get("health")) > 0
		):
			next_target = target_node
	if _locked_target == next_target:
		if _locked_target == null and is_instance_valid(_target_indicator):
			_target_indicator.queue_free()
			_target_indicator = null
		return
	if is_instance_valid(_target_indicator):
		_target_indicator.queue_free()
	_target_indicator = null
	_locked_target = next_target
	if _locked_target == null:
		return

	_target_indicator = Line2D.new()
	_target_indicator.name = "TargetLockIndicator"
	_target_indicator.width = 3.0
	_target_indicator.default_color = Color("72f0cb")
	_target_indicator.z_index = 10
	_target_indicator.closed = true
	var points := PackedVector2Array()
	for point_index in 32:
		var angle := TAU * float(point_index) / 32.0
		points.append(Vector2(cos(angle) * 27.0, 24.0 + sin(angle) * 12.0))
	_target_indicator.points = points
	_locked_target.add_child(_target_indicator)


func _get_ranged_target(maximum_range: float) -> Node2D:
	if _locked_target != null and not is_instance_valid(_locked_target):
		set_locked_target(null)
	if _is_ranged_target_valid(_locked_target, maximum_range):
		return _locked_target
	set_locked_target(null)
	var nearest_target: Node2D
	var nearest_distance := maximum_range
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if not _is_ranged_target_valid(enemy, maximum_range):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_target = enemy
			nearest_distance = distance
	return nearest_target


func _is_ranged_target_valid(candidate: Variant, maximum_range: float) -> bool:
	if not is_instance_valid(candidate) or not (candidate is Node2D):
		return false
	var target_node := candidate as Node2D
	if (
		not target_node.is_inside_tree()
		or not target_node.is_visible_in_tree()
		or not target_node.is_in_group("enemies")
		or not target_node.has_method("take_damage")
		or not _is_node_in_active_room(target_node)
		or int(target_node.get("health")) <= 0
	):
		return false
	var offset := target_node.global_position - global_position
	if offset.length_squared() > maximum_range * maximum_range:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, target_node.global_position)
	query.collision_mask = 2 | 4
	query.exclude = [get_rid()]
	var ray_hit := get_world_2d().direct_space_state.intersect_ray(query)
	return ray_hit.is_empty() or ray_hit.get("collider") == target_node


func _on_melee_hitbox_body_entered(body: Node2D) -> void:
	if not _melee_window_open:
		return
	if not body.is_in_group("enemies") or not body.has_method("take_damage"):
		return
	if int(body.get("health")) <= 0:
		return
	_apply_melee_hit_to_target(body)


func _setup_weapon_art() -> void:
	_sword_sprite.texture = load(PLAYER_SWORD_PATH) as Texture2D
	_crossbow_sprite.texture = load(PLAYER_CROSSBOW_PATH) as Texture2D
	_slash_effect.texture = load(SWORD_SLASH_PATH) as Texture2D
	_melee_impact_effect.texture = load(MELEE_IMPACT_PATH) as Texture2D
	for weapon_sprite in [_sword_sprite, _crossbow_sprite, _slash_effect, _melee_impact_effect]:
		if weapon_sprite.texture == null:
			push_error("A player weapon texture could not be loaded: %s" % weapon_sprite.name)
		weapon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sword_sprite.scale = Vector2(0.034, 0.034)
	_sword_sprite.offset = Vector2(0.0, 478.0)
	_crossbow_sprite.scale = Vector2(0.03, 0.03)
	_crossbow_sprite.offset = Vector2(0.0, -475.0)
	_slash_effect.scale = Vector2(0.045, 0.045)
	_slash_effect.visible = false
	_melee_impact_effect.scale = Vector2.ZERO
	_melee_impact_effect.visible = false


func _show_slash_effect() -> void:
	var slash_offset := 56.0 if player_class == "swordsman" else 48.0
	_slash_effect.position = _facing * slash_offset
	_slash_effect.rotation = _facing.angle()
	_slash_effect.modulate = Color("ffd86e") if player_class == "tank" else Color.WHITE
	_slash_effect.scale = Vector2.ONE * (0.036 if player_class == "swordsman" else 0.032)
	_slash_effect.visible = true
	_slash_time = 0.18


func _show_impact_effect(effect: Sprite2D, offset: Vector2, sprite_scale: float) -> void:
	effect.position = offset
	effect.scale = Vector2.ONE * sprite_scale * 0.45
	effect.modulate = Color.WHITE
	effect.visible = true
	_melee_impact_time = 0.16


func request_dodge() -> void:
	if not controls_enabled or not is_alive or is_casting_skill() or _dodge_cooldown > 0.0:
		return
	if _is_blocking:
		stop_block()
	_end_melee_attack()
	_cancel_basic_attack()

	var direction := _movement_input()
	if direction.length_squared() < 0.01:
		direction = _facing
	_dodge_direction = direction.normalized()
	_dodge_time = 0.18
	_invulnerability_time = 0.34
	_dodge_cooldown = DODGE_COOLDOWN_DURATION
	_exit_transition_block_time = maxf(_exit_transition_block_time, _dodge_time + 0.25)
	_update_dash_cooldown_indicator()
	_play_action_animation(&"dodge")
	dodge_started.emit()
	queue_redraw()


func _update_dash_cooldown_indicator() -> void:
	if touch_controls is TouchControls:
		(touch_controls as TouchControls).set_dash_cooldown(
			_dodge_cooldown,
			DODGE_COOLDOWN_DURATION
		)


func is_dodging_or_invulnerable() -> bool:
	return _invulnerability_time > 0.0 or _dodge_time > 0.0


func notify_perfect_dodge() -> void:
	if not is_alive:
		return
	_spawn_pickup_floating_text("PERFECT DODGE!", Color("74f6ff"))
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_phantom_vault")
	queue_redraw()


func take_damage(amount: int, unblockable: bool = false) -> void:
	if not is_alive or _invulnerability_time > 0.0 or amount <= 0:
		return

	if is_blocking():
		if unblockable:
			stop_block()
			_spawn_pickup_floating_text("UNBLOCKABLE!", Color("ff7868"))
		else:
			_handle_shield_blocked_hit(amount)
			return

	var mitigated := maxi(1, roundi(float(amount) * (1.0 - damage_reduction)))
	if _shield_points > 0:
		var absorbed := mini(_shield_points, mitigated)
		_shield_points -= absorbed
		mitigated -= absorbed
		if mitigated <= 0:
			_spawn_pickup_floating_text("BLOCKED", Color("ffe898"))
			queue_redraw()
			return

	health = maxi(0, health - mitigated)
	_cancel_skill_animation()
	health_changed.emit(health, max_health)
	_spawn_pickup_floating_text("-%d" % mitigated, Color("ff5c72"))
	_show_damage_effect()
	queue_redraw()
	if health == 0:
		_end_melee_attack()
		_cancel_basic_attack()
		_cancel_skill_cast(true)
		is_alive = false
		velocity = Vector2.ZERO
		controls_enabled = false
		_death_signal_pending = _play_action_animation(&"death")
		if not _death_signal_pending:
			player_died.emit()
	else:
		if not is_casting_skill() and _basic_attack_windup_time <= 0.0 and not _melee_window_open:
			_play_action_animation(&"hurt")


func _handle_shield_blocked_hit(amount: int) -> void:
	var shield_dir := _facing.normalized() if _facing.length_squared() > 0.01 else Vector2.RIGHT
	var nearest_attacker := _get_auto_aim_target(220.0, false)
	if nearest_attacker != null:
		var to_attacker := nearest_attacker.global_position - global_position
		if to_attacker.length_squared() > 0.01:
			shield_dir = to_attacker.normalized()
			_facing = shield_dir
			_update_facing_direction()
			if absf(_facing.x) > 0.08:
				_last_horizontal_flip = _facing.x < 0.0

	var vfx_origin := global_position + Vector2(0.0, -24.0) + shield_dir * 26.0
	if _block_perfect_time > 0.0:
		_block_stamina = minf(TANK_BLOCK_MAX_STAMINA, _block_stamina + TANK_PERFECT_PARRY_STAMINA_REFUND)
		_block_regen_delay = 0.0
		_invulnerability_time = maxf(_invulnerability_time, 0.22)
		_block_impact_flash = 0.28
		if _basic_attack_windup_time <= 0.0 and not _melee_window_open:
			_play_action_animation(&"block_impact")
		_spawn_tank_block_vfx(&"parry", global_position + Vector2(0.0, -24.0), 0.0, Vector2.ONE * 0.92)
		_apply_perfect_parry_counter(shield_dir)
		if _audio_manager != null:
			_audio_manager.play_sfx("shield_perfect_block")
		_spawn_pickup_floating_text("PERFECT BLOCK!", Color("fff088"))
		_trigger_camera_shake(5.5, 0.16)
		_emit_block_state(true)
		queue_redraw()
		return

	var stamina_cost := clampf(14.0 + float(amount) * 1.6, 16.0, 42.0)
	_block_stamina = maxf(0.0, _block_stamina - stamina_cost)
	_block_regen_delay = TANK_BLOCK_REGEN_DELAY
	if _block_stamina <= 0.01:
		_is_blocking = false
		_block_perfect_time = 0.0
		_block_guard_break_time = TANK_BLOCK_GUARD_BREAK_DURATION
		_invulnerability_time = maxf(_invulnerability_time, 0.28)
		_spawn_tank_block_vfx(&"guard_break", global_position + Vector2(0.0, -24.0), 0.0, Vector2.ONE * 0.90)
		if _audio_manager != null:
			_audio_manager.play_sfx("shield_guard_break")
		_spawn_pickup_floating_text("GUARD BREAK!", Color("ff6a5c"))
		_trigger_camera_shake(6.0, 0.20)
		_play_action_animation(&"hurt")
	else:
		_invulnerability_time = maxf(_invulnerability_time, 0.14)
		_block_impact_flash = 0.22
		if _basic_attack_windup_time <= 0.0 and not _melee_window_open:
			_play_action_animation(&"block_impact")
		_spawn_tank_block_vfx(&"impact", vfx_origin, shield_dir.angle(), Vector2.ONE * 0.78)
		if _audio_manager != null:
			_audio_manager.play_sfx("shield_block")
		_spawn_pickup_floating_text("BLOCKED!", Color("ffe898"))
		_trigger_camera_shake(3.2, 0.12)
	_emit_block_state(true)
	queue_redraw()


func _apply_perfect_parry_counter(fallback_dir: Vector2) -> void:
	var radius_sq := TANK_PERFECT_PARRY_STUN_RADIUS * TANK_PERFECT_PARRY_STUN_RADIUS
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node2D
		if enemy == null or not enemy.is_visible_in_tree():
			continue
		var hp: Variant = enemy.get("health")
		if hp == null or int(hp) <= 0:
			continue
		if enemy.global_position.distance_squared_to(global_position) > radius_sq:
			continue
		if enemy.has_method("apply_stun"):
			enemy.call("apply_stun", TANK_PERFECT_PARRY_STUN_DURATION)
		if enemy.has_method("apply_knockback"):
			var push_dir := enemy.global_position - global_position
			if push_dir.length_squared() <= 0.01:
				push_dir = fallback_dir
			enemy.call("apply_knockback", push_dir.normalized(), TANK_PERFECT_PARRY_KNOCKBACK)


func _show_damage_effect() -> void:
	if not is_instance_valid(_damage_effect):
		return
	if _damage_effect_tween != null and _damage_effect_tween.is_running():
		_damage_effect_tween.kill()
	_damage_effect.visible = true
	_damage_effect.modulate.a = 0.82
	_damage_effect_tween = create_tween()
	_damage_effect_tween.tween_property(_damage_effect, "modulate:a", 0.0, 0.2)
	_damage_effect_tween.tween_callback(func() -> void: _damage_effect.visible = false)


func restore_health(amount: int) -> int:
	if not is_alive or amount <= 0:
		return 0

	var recoverable_health := maxi(0, max_health - health - 1)
	var restored_health := mini(amount, recoverable_health)
	if restored_health <= 0:
		return 0

	health += restored_health
	health_changed.emit(health, max_health)
	_spawn_pickup_floating_text("+%d HP" % restored_health, Color("72f5b4"))
	queue_redraw()
	return restored_health


func add_potion() -> bool:
	if not is_alive:
		return false
	potion_count += 1
	potion_count_changed.emit(potion_count)
	return true


func use_potion() -> bool:
	if potion_count <= 0 or not is_alive:
		return false
	var restored_health := restore_health(roundi(float(max_health) * HEALING_POTION_FRACTION))
	if restored_health <= 0:
		return false
	potion_count -= 1
	potion_count_changed.emit(potion_count)
	_audio_manager.play_sfx("healing")
	_show_healing_effect()
	return true


func play_pickup_animation(pickup_kind: StringName = &"scrap", floating_text: String = "") -> void:
	_pickup_anim_duration = 0.44 if pickup_kind in [&"potion", &"soul"] else 0.36
	_pickup_anim_time = _pickup_anim_duration
	_pickup_anim_color = (
		Color("88deff")
		if pickup_kind == &"soul"
		else Color("ff657a")
		if pickup_kind == &"potion"
		else Color("ffd666")
	)
	if _pickup_tween != null and _pickup_tween.is_running():
		_pickup_tween.kill()
	_pickup_y_offset = 0.0
	_pickup_tween = create_tween()
	_pickup_tween.tween_property(self, "_pickup_y_offset", -8.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pickup_tween.tween_property(self, "_pickup_y_offset", 1.5, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_pickup_tween.tween_property(self, "_pickup_y_offset", 0.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not floating_text.is_empty():
		_spawn_pickup_floating_text(floating_text, _pickup_anim_color)
	queue_redraw()


func _spawn_pickup_floating_text(text: String, tint: Color) -> void:
	var popup := Label.new()
	popup.name = "PickupPopup"
	popup.text = text
	popup.z_index = 12
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = Vector2(-56.0, -86.0)
	popup.size = Vector2(112.0, 22.0)
	popup.add_theme_font_size_override("font_size", 12)
	popup.add_theme_color_override("font_color", tint)
	popup.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.03, 0.95))
	popup.add_theme_constant_override("shadow_offset_x", 1)
	popup.add_theme_constant_override("shadow_offset_y", 1)
	add_child(popup)
	var tween := popup.create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position:y", -124.0, 0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "modulate:a", 0.0, 0.68).set_delay(0.18)
	tween.chain().tween_callback(popup.queue_free)


func _show_healing_effect() -> void:
	if not is_instance_valid(_healing_effect):
		return
	if _healing_effect_tween != null and _healing_effect_tween.is_running():
		_healing_effect_tween.kill()
	_healing_effect.visible = true
	_healing_effect.modulate = Color.WHITE
	_healing_effect.scale = Vector2.ONE * 0.04
	_healing_effect_tween = create_tween()
	_healing_effect_tween.set_parallel(true)
	_healing_effect_tween.tween_property(_healing_effect, "modulate:a", 0.0, 0.55)
	_healing_effect_tween.tween_property(_healing_effect, "scale", Vector2.ONE * 0.085, 0.55)
	_healing_effect_tween.chain().tween_callback(func() -> void: _healing_effect.visible = false)


func build_run_record() -> Dictionary:
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	var weapon := _current_weapon()
	var is_ranged := is_ranged_class()
	var atk_cooldown := get_basic_attack_delay()
	var atk_windup := maxf(0.03, float(cdef.get("attack_windup", weapon.windup_time)))
	var atk_recovery := maxf(0.05, float(cdef.get("attack_recovery", 0.12)))
	var atk_range := float(cdef.get("attack_range", weapon.projectile_range if is_ranged else 120.0))
	return {
		"player_class": player_class,
		"max_health": max_health,
		"attack_damage": attack_damage,
		"move_speed": movement_speed,
		"damage_reduction": damage_reduction,
		"weapon_damage_multiplier": _sword_damage_multiplier,
		"sword_damage_multiplier": _sword_damage_multiplier,
		"crossbow_damage_multiplier": _crossbow_damage_multiplier,
		"resource_regen_multiplier": _resource_regen_multiplier,
		"is_ranged": is_ranged,
		"attack_cooldown": atk_cooldown,
		"attack_windup": atk_windup,
		"attack_recovery": atk_recovery,
		"attack_range": atk_range,
		"projectile_speed": weapon.projectile_speed,
		"projectile_range": weapon.projectile_range,
		"skill_levels": _skill_upgrade_levels.duplicate(true),
		"skill_upgrades": _skill_upgrade_levels.duplicate(true),
		"equipped_skills": equipped_skills.duplicate(),
		"weapon_archetypes": ["warden_crossbow" if is_ranged else "dungeon_edge"],
	}


func _physics_process(delta: float) -> void:
	_weapon_pose_time += delta
	if _shield_time > 0.0:
		_shield_time = maxf(0.0, _shield_time - delta)
		if _shield_time <= 0.0:
			_shield_points = 0
		queue_redraw()
	if _warcry_buff_time > 0.0:
		_warcry_buff_time = maxf(0.0, _warcry_buff_time - delta)
		queue_redraw()
	var buff_tenth := int(ceilf(_warcry_buff_time * 10.0))
	if _shield_points != _last_emitted_shield or buff_tenth != _last_emitted_buff_tenth:
		_last_emitted_shield = _shield_points
		_last_emitted_buff_tenth = buff_tenth
		combat_status_changed.emit(_shield_points, max_health, _warcry_buff_time)
	if _locked_target != null and (not is_instance_valid(_locked_target) or int(_locked_target.get("health")) <= 0):
		set_locked_target(null)
	for weapon_id in _weapon_cooldowns:
		_weapon_cooldowns[weapon_id] = maxf(0.0, float(_weapon_cooldowns[weapon_id]) - delta)
	if _basic_attack_cooldown > 0.0:
		_basic_attack_cooldown = maxf(0.0, _basic_attack_cooldown - delta)
	if _basic_attack_windup_time > 0.0:
		_basic_attack_windup_time = maxf(0.0, _basic_attack_windup_time - delta)
		if _basic_attack_windup_time <= 0.0:
			_release_basic_attack()
	if _basic_attack_recovery_time > 0.0:
		_basic_attack_recovery_time = maxf(0.0, _basic_attack_recovery_time - delta)
	if _low_resource_popup_cooldown > 0.0:
		_low_resource_popup_cooldown = maxf(0.0, _low_resource_popup_cooldown - delta)
	if _skill_cast_phase != &"":
		_skill_cast_timer = maxf(0.0, _skill_cast_timer - delta)
		if _skill_cast_phase == &"foreswing":
			if _skill_cast_timer <= 0.0:
				_finish_skill_foreswing()
			else:
				skill_cast_state_changed.emit(&"foreswing", _skill_cast_timer, _skill_cast_foreswing_total, _pending_skill_id)
		elif _skill_cast_phase == &"backswing":
			if _skill_cast_timer <= 0.0:
				_cancel_skill_cast(true)
			else:
				skill_cast_state_changed.emit(&"backswing", _skill_cast_timer, _skill_cast_backswing_total, _pending_skill_id)
		queue_redraw()
	var skill_cooldown_changed := false
	for skill_index in range(_slot_cooldowns.size()):
		var prev_cd := float(_slot_cooldowns[skill_index])
		var rem_cd := maxf(0.0, prev_cd - delta)
		_slot_cooldowns[skill_index] = rem_cd
		if prev_cd > 0.0 and (ceili(prev_cd) != ceili(rem_cd) or rem_cd == 0.0):
			skill_cooldown_changed = true
	if skill_cooldown_changed:
		_emit_skill_state()
	_update_reload_indicator()
	_update_attack_cooldown_indicator()
	if _melee_windup_time > 0.0:
		_melee_windup_time = maxf(0.0, _melee_windup_time - delta)
		if _melee_windup_time == 0.0 and controls_enabled and is_alive:
			_melee_window_open = true
			_melee_active_time = _current_weapon().active_time
			_melee_hitbox.set_deferred("monitoring", true)
			_apply_melee_cone_hits()
	if _melee_window_open:
		_apply_melee_cone_hits()
		_melee_active_time = maxf(0.0, _melee_active_time - delta)
		if _melee_active_time == 0.0:
			_end_melee_attack()
	if is_alive and controls_enabled:
		if _resource_regen_pause_time > 0.0:
			_resource_regen_pause_time = maxf(0.0, _resource_regen_pause_time - delta)
		elif class_resource < max_class_resource and _resource_regen_per_sec > 0.0:
			class_resource = minf(max_class_resource, class_resource + _resource_regen_per_sec * delta)
			_emit_resource_state(false)
	_dodge_cooldown = maxf(0.0, _dodge_cooldown - delta)
	_exit_transition_block_time = maxf(0.0, _exit_transition_block_time - delta)
	_update_dash_cooldown_indicator()
	_invulnerability_time = maxf(0.0, _invulnerability_time - delta)
	_block_impact_flash = maxf(0.0, _block_impact_flash - delta)
	if _block_guard_break_time > 0.0:
		_block_guard_break_time = maxf(0.0, _block_guard_break_time - delta)
		if _block_guard_break_time <= 0.0:
			_block_stamina = maxf(_block_stamina, TANK_BLOCK_MAX_STAMINA * 0.45)
			_emit_block_state(true)
	_footstep_time = maxf(0.0, _footstep_time - delta)
	_slash_time = maxf(0.0, _slash_time - delta)
	_melee_impact_time = maxf(0.0, _melee_impact_time - delta)
	var slash_progress := 1.0 - _slash_time / 0.18
	_slash_effect.modulate.a = (1.0 - slash_progress) * 0.92
	var slash_max_scale := 0.092 if player_class == "swordsman" else 0.076
	_slash_effect.scale = Vector2.ONE * lerpf(0.032, slash_max_scale, sin(slash_progress * PI * 0.5))
	_slash_effect.rotation = _facing.angle() - 0.4 + slash_progress * 0.8
	var impact_progress := 1.0 - _melee_impact_time / 0.16
	var impact_scale := 1.0 + sin(impact_progress * PI * 0.5) * 0.8
	_melee_impact_effect.modulate.a = 1.0 - impact_progress
	_melee_impact_effect.scale = Vector2.ONE * 0.045 * impact_scale
	if _slash_time == 0.0:
		_slash_effect.visible = false
	if _melee_impact_time == 0.0:
		_melee_impact_effect.visible = false
	if _pickup_anim_time > 0.0:
		_pickup_anim_time = maxf(0.0, _pickup_anim_time - delta)
		queue_redraw()
	var base_tint := Color("d3fff2") if _invulnerability_time > 0.0 else Color.WHITE
	if _pickup_anim_time > 0.0:
		var pickup_flash := clampf(_pickup_anim_time / maxf(_pickup_anim_duration, 0.01), 0.0, 1.0)
		base_tint = base_tint.lerp(_pickup_anim_color.lightened(0.45), pickup_flash * 0.55)
	_animated_sprite.modulate = base_tint
	_directional_sprite.modulate = base_tint
	if _skill_sprite != null:
		_skill_sprite.modulate = base_tint

	if not controls_enabled or not is_alive:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_facing_pose(delta)
		_update_sprite_animation()
		queue_redraw()
		return

	var movement := _movement_input()
	if (
		movement.length_squared() > 0.01
		and not is_casting_skill()
		and _basic_attack_windup_time <= 0.0
		and not _melee_window_open
	):
		_facing = movement.normalized()

	if Input.is_action_just_pressed("dodge"):
		_buffered_dodge_time = 0.14
	if Input.is_action_just_pressed("skill_1"):
		_buffered_skill_slot = 0
		_buffered_skill_time = 0.14
	elif Input.is_action_just_pressed("skill_2"):
		_buffered_skill_slot = 1
		_buffered_skill_time = 0.14
	elif Input.is_action_just_pressed("skill_3"):
		_buffered_skill_slot = 2
		_buffered_skill_time = 0.14

	if _buffered_dodge_time > 0.0:
		_buffered_dodge_time = maxf(0.0, _buffered_dodge_time - delta)
		if not is_casting_skill() and _dodge_cooldown <= 0.0:
			_buffered_dodge_time = 0.0
			request_dodge()

	if _buffered_skill_time > 0.0 and _buffered_skill_slot >= 0:
		_buffered_skill_time = maxf(0.0, _buffered_skill_time - delta)
		if activate_skill(_buffered_skill_slot):
			_buffered_skill_slot = -1
			_buffered_skill_time = 0.0
		elif _buffered_skill_time <= 0.0:
			_buffered_skill_slot = -1

	if Input.is_action_pressed("attack") or _touch_attack_held:
		request_attack()

	var block_action_pressed := InputMap.has_action("block") and Input.is_action_pressed("block")
	var wants_block := can_block() and (block_action_pressed or _touch_block_held)
	if wants_block:
		if not _is_blocking and _block_guard_break_time <= 0.0 and _block_stamina >= TANK_BLOCK_MIN_STAMINA_TO_RAISE:
			start_block()
	elif _is_blocking:
		stop_block()

	if _is_blocking:
		_block_perfect_time = maxf(0.0, _block_perfect_time - delta)
		_block_stamina = maxf(0.0, _block_stamina - TANK_BLOCK_HOLD_DRAIN_PER_SEC * delta)
		_block_regen_delay = TANK_BLOCK_REGEN_DELAY
		if _block_stamina <= 0.01:
			stop_block()
		queue_redraw()
	elif can_block():
		_block_perfect_time = 0.0
		if _block_guard_break_time <= 0.0:
			if _block_regen_delay > 0.0:
				_block_regen_delay = maxf(0.0, _block_regen_delay - delta)
			elif _block_stamina < TANK_BLOCK_MAX_STAMINA:
				_block_stamina = minf(TANK_BLOCK_MAX_STAMINA, _block_stamina + TANK_BLOCK_REGEN_PER_SEC * delta)
				queue_redraw()
		else:
			queue_redraw()
	_emit_block_state(false)

	var was_dashing := _dodge_time > 0.0 or _skill_dash_time > 0.0
	var speed_boost := 1.25 if _warcry_buff_time > 0.0 else 1.0
	if _dodge_time > 0.0:
		_dodge_time = maxf(0.0, _dodge_time - delta)
		velocity = _dodge_direction * movement_speed * 3.2
	elif _skill_dash_time > 0.0:
		_skill_dash_time = maxf(0.0, _skill_dash_time - delta)
		var dash_progress := 1.0 - _skill_dash_time / maxf(_skill_dash_duration, 0.01)
		var speed_curve := lerpf(1.24, 0.36, dash_progress * dash_progress)
		velocity = _skill_dash_direction * _skill_dash_speed * speed_curve
		_skill_afterimage_timer -= delta
		if _skill_afterimage_timer <= 0.0:
			_skill_afterimage_timer = 0.045
			var ghost_tint: Color = ClassSkillCatalog.get_class_def(player_class).get("accent", Color(1.0, 0.24, 0.42, 0.54))
			_spawn_skill_afterimage(Color(ghost_tint.r, ghost_tint.g, ghost_tint.b, 0.52))
	elif not _active_skill_id.is_empty():
		var skill_move_factor := 0.45 if _active_skill_id == &"spinning_blade" else 0.18
		velocity = movement * movement_speed * skill_move_factor * speed_boost
	elif _skill_cast_phase == &"foreswing":
		velocity = movement * movement_speed * SKILL_FORESWING_MOVE_SPEED_MULT * speed_boost
	elif _skill_cast_phase == &"backswing":
		velocity = movement * movement_speed * SKILL_BACKSWING_MOVE_SPEED_MULT * speed_boost
	elif _is_blocking:
		velocity = movement * movement_speed * TANK_BLOCK_MOVE_SPEED_MULTIPLIER * speed_boost
	elif _basic_attack_windup_time > 0.0 or _basic_attack_recovery_time > 0.0:
		velocity = movement * movement_speed * BASIC_ATTACK_ACTIVE_MOVE_SPEED_MULT * speed_boost
	else:
		velocity = movement * movement_speed * speed_boost

	move_and_slide()
	if was_dashing:
		global_position = _clamp_mobility_position_to_room(global_position, true)
	_update_facing_pose(delta)
	_update_equipped_sprites()
	_update_sprite_animation()
	if velocity.length_squared() > 900.0 and _dodge_time <= 0.0 and _footstep_time <= 0.0:
		_audio_manager.play_sfx("footstep")
		_footstep_time = 0.38
	if _dodge_time > 0.0:
		queue_redraw()


func _movement_input() -> Vector2:
	var keyboard_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_controls is TouchControls:
		var controls := touch_controls as TouchControls
		controls.set_keyboard_movement(keyboard_vector)
		var joystick_vector := controls.get_movement_vector()
		if joystick_vector.length_squared() > 0.0025:
			return joystick_vector
	return keyboard_vector


func _update_facing_pose(_delta: float) -> void:
	if _facing.length_squared() < 0.01:
		return
	if absf(_facing.x) > 0.08:
		_last_horizontal_flip = _facing.x < 0.0
	_update_facing_direction()
	if not _active_skill_id.is_empty():
		_animated_sprite.visible = false
		_directional_sprite.visible = false
		if _skill_sprite != null:
			_skill_sprite.visible = true
		return
	if _uses_custom_class_rig():
		_directional_sprite.visible = false
		_animated_sprite.visible = true
		_animated_sprite.rotation = 0.0
		_animated_sprite.scale = CUSTOM_RIG_SCALE
		_animated_sprite.flip_h = _last_horizontal_flip
		var walking_c := velocity.length_squared() > 0.01 and _action_animation == &""
		var bob_c := absf(sin(_weapon_pose_time * 11.0)) * 1.4 if walking_c else 0.0
		_animated_sprite.position = CUSTOM_RIG_POSITION + Vector2(0.0, -bob_c + _pickup_y_offset)
		return
	var uses_directional_animation := (
		_action_animation == &"" or PLAYER_DIRECTIONAL_ANIMATIONS.has(_action_animation)
	)
	_animated_sprite.rotation = 0.0
	_animated_sprite.position = Vector2(0.0, -35.0 + _pickup_y_offset)
	_animated_sprite.scale = Vector2(0.165, 0.165)
	_animated_sprite.flip_h = false
	_animated_sprite.visible = not uses_directional_animation
	_directional_sprite.scale = Vector2(1.15, 1.15)
	_directional_sprite.visible = uses_directional_animation
	if uses_directional_animation:
		var animation := _action_animation
		if animation == &"":
			animation = &"walk" if velocity.length_squared() > 0.01 else &"idle"
		_play_directional_animation(animation)
		var walking := velocity.length_squared() > 0.01
		var bob := absf(sin(_weapon_pose_time * 12.0)) * 1.1 if walking else 0.0
		_directional_sprite.position = Vector2(0.0, -29.0 - bob + _pickup_y_offset)


func _update_facing_direction() -> void:
	if absf(_facing.x) > absf(_facing.y):
		_facing_direction = &"left" if _facing.x < 0.0 else &"right"
	else:
		_facing_direction = &"up" if _facing.y < 0.0 else &"down"


func _play_directional_animation(animation: StringName) -> void:
	var directional_animation := StringName("%s_%s" % [animation, _facing_direction])
	if not _directional_sprite.sprite_frames.has_animation(directional_animation):
		push_error("Player directional animation is unavailable: %s" % directional_animation)
		return
	if _directional_sprite.animation != directional_animation or not _directional_sprite.is_playing():
		_directional_sprite.play(directional_animation)


func _spawn_skill_afterimage(tint: Color) -> void:
	if not is_instance_valid(_skill_sprite) or not _skill_sprite.visible or get_parent() == null:
		return
	var current_tex := _skill_sprite.sprite_frames.get_frame_texture(_skill_sprite.animation, _skill_sprite.frame)
	if current_tex == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = current_tex
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.global_position = _skill_sprite.global_position
	ghost.scale = _skill_sprite.scale
	ghost.flip_h = _skill_sprite.flip_h
	ghost.modulate = tint
	ghost.z_index = 1
	get_parent().add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(ghost.queue_free)


func _build_skill_sprite_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation("default")
	for skill_id in SKILL_DEDICATED_SHEETS:
		var sheet := SKILL_DEDICATED_SHEETS[skill_id] as Texture2D
		var animation_name := StringName("skill_%s" % skill_id)
		var frame_durations: Array = SKILL_FRAME_DURATIONS.get(skill_id, [])
		sprite_frames.add_animation(animation_name)
		sprite_frames.set_animation_speed(animation_name, float(SKILL_ANIMATION_SPEEDS[skill_id]))
		sprite_frames.set_animation_loop(animation_name, false)
		for frame_index in range(8):
			var frame := AtlasTexture.new()
			frame.atlas = sheet
			frame.region = Rect2(
				float(frame_index) * SKILL_FRAME_WIDTH,
				0.0,
				SKILL_FRAME_WIDTH,
				SKILL_FRAME_HEIGHT
			)
			var duration := float(frame_durations[frame_index]) if frame_index < frame_durations.size() else 1.0
			sprite_frames.add_frame(animation_name, frame, duration)
	for skill_id in SKILL_ANIMATION_ROWS:
		var row := int(SKILL_ANIMATION_ROWS[skill_id])
		var animation_name := StringName("skill_%s" % skill_id)
		var frame_durations: Array = SKILL_FRAME_DURATIONS.get(skill_id, [])
		sprite_frames.add_animation(animation_name)
		sprite_frames.set_animation_speed(animation_name, float(SKILL_ANIMATION_SPEEDS[skill_id]))
		sprite_frames.set_animation_loop(animation_name, false)
		for frame_index in range(8):
			var frame := AtlasTexture.new()
			frame.atlas = SKILL_ANIMATION_SHEET
			frame.region = Rect2(
				float(frame_index) * SKILL_FRAME_WIDTH,
				float(row) * SKILL_FRAME_HEIGHT,
				SKILL_FRAME_WIDTH,
				SKILL_FRAME_HEIGHT
			)
			var duration := float(frame_durations[frame_index]) if frame_index < frame_durations.size() else 1.0
			sprite_frames.add_frame(animation_name, frame, duration)
	return sprite_frames


func _build_skill_vfx_frames() -> SpriteFrames:
	var vfx_frames := SpriteFrames.new()
	if vfx_frames.has_animation("default"):
		vfx_frames.remove_animation("default")
	var vfx_specs := [
		{"name": "rending_dash", "sheet": RENDING_DASH_VFX_SHEET, "fps": 22.0},
		{"name": "phantom_vault", "sheet": PHANTOM_VAULT_VFX_SHEET, "fps": 22.0},
	]
	for spec in vfx_specs:
		var anim_name := str(spec["name"])
		var sheet := spec["sheet"] as Texture2D
		vfx_frames.add_animation(anim_name)
		vfx_frames.set_animation_speed(anim_name, float(spec["fps"]))
		vfx_frames.set_animation_loop(anim_name, false)
		for i in range(8):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(float(i) * 320.0, 0.0, 320.0, 240.0)
			vfx_frames.add_frame(anim_name, atlas)
	return vfx_frames


func get_skill_cooldowns(_weapon_id: StringName = &"") -> Array[float]:
	return _slot_cooldowns.duplicate()


func _build_directional_sprite_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation("default")
	for animation_key in PLAYER_DIRECTIONAL_ANIMATIONS:
		var configuration: Dictionary = PLAYER_DIRECTIONAL_ANIMATIONS[animation_key]
		var durations: Array = configuration.get("durations", [])
		var frame_x_spans: Array = configuration.get("frame_x_spans", [])
		var logical_width := float(configuration["frame_width"])
		var frame_height := float(configuration["frame_height"])
		for direction_index in PLAYER_DIRECTIONS.size():
			var animation_name := StringName("%s_%s" % [animation_key, PLAYER_DIRECTIONS[direction_index]])
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, float(configuration["fps"]))
			sprite_frames.set_animation_loop(animation_name, bool(configuration["loop"]))
			for frame_index in int(configuration["frames"]):
				var frame := AtlasTexture.new()
				frame.atlas = PLAYER_MASTER_SHEET
				var row_y := float(configuration["row_y"][direction_index])
				if frame_index < frame_x_spans.size():
					var span: Array = frame_x_spans[frame_index]
					var span_x := float(span[0])
					var span_width := float(span[1]) - span_x
					frame.region = Rect2(span_x, row_y, span_width, frame_height)
					var pad_x := maxf(0.0, logical_width - span_width)
					if pad_x > 0.0:
						frame.margin = Rect2(pad_x * 0.5, 0.0, pad_x, 0.0)
				else:
					frame.region = Rect2(
						float(configuration["x"]) + float(frame_index) * float(configuration["step_x"]),
						row_y,
						logical_width,
						frame_height
					)
				var duration := float(durations[frame_index]) if frame_index < durations.size() else 1.0
				sprite_frames.add_frame(animation_name, frame, duration)
	return sprite_frames


func _build_sprite_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	sprite_frames.remove_animation("default")

	for animation_key in PLAYER_ANIMATIONS:
		var animation_name := StringName(animation_key)
		var config: Dictionary = PLAYER_ANIMATIONS[animation_key]
		var texture := load(str(config["path"])) as Texture2D
		if texture == null:
			push_error("Could not load player animation sheet: %s" % config["path"])
			continue

		sprite_frames.add_animation(animation_name)
		sprite_frames.set_animation_speed(animation_name, float(config["fps"]))
		sprite_frames.set_animation_loop(animation_name, bool(config["loop"]))
		var frame_count := int(config["frames"])
		var center_offsets: Array = config.get("center_offsets", [])
		var durations: Array = config.get("durations", [])
		var max_abs_offset := 0.0
		for offset_value in center_offsets:
			max_abs_offset = maxf(max_abs_offset, absf(float(offset_value)))
		for frame_index in frame_count:
			var start_x := floori(float(frame_index) * texture.get_width() / frame_count)
			var end_x := floori(float(frame_index + 1) * texture.get_width() / frame_count)
			var frame := AtlasTexture.new()
			frame.atlas = texture
			frame.region = Rect2(start_x, 0, end_x - start_x, texture.get_height())
			if max_abs_offset > 0.0:
				var shift_x := float(center_offsets[frame_index]) if frame_index < center_offsets.size() else 0.0
				# Keep every frame centered in an identical virtual canvas width to eliminate horizontal loop drift.
				frame.margin = Rect2(max_abs_offset + shift_x, 0.0, max_abs_offset * 2.0, 0.0)
			var duration := float(durations[frame_index]) if frame_index < durations.size() else 1.0
			sprite_frames.add_frame(animation_name, frame, duration)

	if not sprite_frames.has_animation("idle"):
		push_error("The player idle animation is unavailable.")
	return sprite_frames


func _uses_custom_class_rig() -> bool:
	return CLASS_CUSTOM_SHEETS.has(player_class)


static func _get_custom_class_frames(class_id: String) -> SpriteFrames:
	if _class_body_frames_cache.has(class_id):
		return _class_body_frames_cache[class_id] as SpriteFrames
	if not CLASS_CUSTOM_SHEETS.has(class_id):
		return null
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	var anims: Dictionary = CLASS_CUSTOM_SHEETS[class_id] as Dictionary
	for anim_key in anims:
		var cfg: Dictionary = anims[anim_key] as Dictionary
		var tex := load(str(cfg["path"])) as Texture2D
		if tex == null:
			push_error("Could not load class animation sheet: %s" % str(cfg["path"]))
			continue
		var anim_name := StringName(anim_key)
		var count := int(cfg["frames"])
		var fw := float(tex.get_width()) / float(maxi(1, count))
		var fh := float(tex.get_height())
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(cfg["fps"]))
		sf.set_animation_loop(anim_name, bool(cfg["loop"]))
		for i in range(count):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(float(i) * fw, 0.0, fw, fh)
			sf.add_frame(anim_name, at)
	_class_body_frames_cache[class_id] = sf
	return sf


func _apply_class_rig_visuals() -> void:
	if _animated_sprite == null:
		return
	if _uses_custom_class_rig():
		var custom_frames := _get_custom_class_frames(player_class)
		if custom_frames != null:
			_animated_sprite.sprite_frames = custom_frames
		_animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_animated_sprite.position = CUSTOM_RIG_POSITION
		_animated_sprite.scale = CUSTOM_RIG_SCALE
		_animated_sprite.flip_h = _last_horizontal_flip
		_animated_sprite.visible = true
		if _directional_sprite != null:
			_directional_sprite.visible = false
		_animated_sprite.play("idle")
	else:
		if _default_body_frames != null:
			_animated_sprite.sprite_frames = _default_body_frames
		_animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_animated_sprite.position = Vector2(0.0, -35.0)
		_animated_sprite.scale = Vector2(0.165, 0.165)
		_animated_sprite.visible = false
		if _directional_sprite != null:
			_directional_sprite.visible = true
			_directional_sprite.play("idle_down")
	_update_equipped_sprites()


func _play_action_animation(animation: StringName) -> bool:
	if _animated_sprite.sprite_frames == null or not _animated_sprite.sprite_frames.has_animation(animation):
		push_error("Player animation is not available: %s" % animation)
		return false
	_action_animation = animation
	_update_facing_direction()
	if _uses_custom_class_rig():
		_directional_sprite.visible = false
		_animated_sprite.visible = true
		_animated_sprite.rotation = 0.0
		_animated_sprite.position = CUSTOM_RIG_POSITION + Vector2(0.0, _pickup_y_offset)
		_animated_sprite.scale = CUSTOM_RIG_SCALE
		_animated_sprite.flip_h = _last_horizontal_flip
		_animated_sprite.speed_scale = 1.0
		_animated_sprite.frame = 0
		_animated_sprite.play(animation)
		_update_equipped_sprites()
		return true
	_animated_sprite.rotation = 0.0
	_animated_sprite.position = Vector2(0.0, -35.0)
	_animated_sprite.scale = Vector2(0.165, 0.165)
	var use_directional_animation := PLAYER_DIRECTIONAL_ANIMATIONS.has(animation)
	_directional_sprite.scale = Vector2(1.15, 1.15)
	_directional_sprite.visible = use_directional_animation
	_animated_sprite.visible = not use_directional_animation
	if use_directional_animation:
		_directional_sprite.speed_scale = 1.0
		var directional_animation := StringName("%s_%s" % [animation, _facing_direction])
		if _directional_sprite.sprite_frames != null and _directional_sprite.sprite_frames.has_animation(directional_animation):
			_directional_sprite.frame = 0
			_directional_sprite.play(directional_animation)
		else:
			_play_directional_animation(animation)
	else:
		_directional_sprite.visible = false
		_animated_sprite.speed_scale = 1.0
		_animated_sprite.play(animation)
	_update_equipped_sprites()
	return true


func _update_sprite_animation() -> void:
	if not _active_skill_id.is_empty() or _action_animation != &"":
		return
	var is_moving := velocity.length_squared() > 0.01
	var next_animation: StringName = &"walk" if is_moving else &"idle"
	if _is_blocking and _uses_custom_class_rig() and _animated_sprite.sprite_frames != null:
		var block_anim: StringName = &"block_walk" if is_moving else &"block_hold"
		if _animated_sprite.sprite_frames.has_animation(block_anim):
			next_animation = block_anim
	var animation_speed := (
		clampf(velocity.length() / maxf(movement_speed, 1.0), 0.55, 1.35)
		if next_animation == &"walk"
		else clampf(velocity.length() / maxf(movement_speed * TANK_BLOCK_MOVE_SPEED_MULTIPLIER, 1.0), 0.65, 1.25)
		if next_animation == &"block_walk"
		else 1.0
	)
	if _uses_custom_class_rig():
		_directional_sprite.visible = false
		_animated_sprite.visible = true
		_animated_sprite.scale = CUSTOM_RIG_SCALE
		_animated_sprite.flip_h = _last_horizontal_flip
		_animated_sprite.speed_scale = animation_speed
		if _animated_sprite.animation != next_animation or not _animated_sprite.is_playing():
			_animated_sprite.play(next_animation)
		return
	_directional_sprite.visible = true
	_animated_sprite.visible = false
	_directional_sprite.scale = Vector2(1.15, 1.15)
	_directional_sprite.speed_scale = animation_speed
	_play_directional_animation(next_animation)


func _on_sprite_animation_finished() -> void:
	if _action_animation == &"death":
		if _death_signal_pending:
			_death_signal_pending = false
			player_died.emit()
		return
	_action_animation = &""
	_update_facing_pose(0.0)
	_update_equipped_sprites()
	_update_sprite_animation()


func _draw() -> void:
	draw_circle(Vector2(0, 7), 22, Color(0.008, 0.016, 0.022, 0.48))
	if can_block() and is_alive:
		if _is_blocking:
			var guard_angle := _facing.angle()
			var perfect_glow := _block_perfect_time > 0.0
			var impact_boost := clampf(_block_impact_flash / 0.25, 0.0, 1.0)
			var pulse := 0.80 + 0.20 * sin(_weapon_pose_time * 9.0)
			var arc_radius := 38.0 + impact_boost * 6.0
			var outer_col := (
				Color(1.0, 0.96, 0.68, 0.92)
				if perfect_glow
				else Color(0.98, 0.76, 0.28, (0.68 + impact_boost * 0.30) * pulse)
			)
			var inner_col := (
				Color(1.0, 0.98, 0.85, 0.30)
				if perfect_glow
				else Color(1.0, 0.82, 0.36, 0.16 + impact_boost * 0.18)
			)
			draw_circle(Vector2(0.0, -24.0), 34.0, inner_col)
			draw_arc(
				Vector2(0.0, -24.0),
				arc_radius,
				guard_angle - PI * 0.44,
				guard_angle + PI * 0.44,
				28,
				outer_col,
				4.5 if (perfect_glow or impact_boost > 0.1) else 3.2,
				true
			)
			draw_arc(
				Vector2(0.0, -24.0),
				arc_radius + 5.0,
				guard_angle - PI * 0.36,
				guard_angle + PI * 0.36,
				24,
				Color(1.0, 0.95, 0.75, (0.55 if perfect_glow else 0.28) * pulse),
				1.8,
				true
			)
		if _is_blocking or _block_stamina < TANK_BLOCK_MAX_STAMINA - 0.5 or _block_guard_break_time > 0.0:
			var bar_w := 44.0
			var bar_h := 5.0
			var bar_pos := Vector2(-bar_w * 0.5, 16.0)
			var frac := clampf(_block_stamina / TANK_BLOCK_MAX_STAMINA, 0.0, 1.0)
			var broken := _block_guard_break_time > 0.0
			if broken:
				frac = 1.0 - clampf(_block_guard_break_time / TANK_BLOCK_GUARD_BREAK_DURATION, 0.0, 1.0)
			draw_rect(Rect2(bar_pos - Vector2(1.0, 1.0), Vector2(bar_w + 2.0, bar_h + 2.0)), Color(0.04, 0.03, 0.05, 0.88), true)
			var fill_col := Color("ff5c5c") if broken else (Color("fff090") if _block_perfect_time > 0.0 else Color("f2b844"))
			if frac > 0.01:
				draw_rect(Rect2(bar_pos, Vector2(bar_w * frac, bar_h)), fill_col, true)
	if _shield_points > 0:
		draw_arc(Vector2(0.0, -24.0), 34.0, 0.0, TAU, 36, Color(1.0, 0.86, 0.45, 0.78), 3.0, true)
		draw_circle(Vector2(0.0, -24.0), 32.0, Color(1.0, 0.86, 0.45, 0.14))
	if _warcry_buff_time > 0.0:
		draw_arc(Vector2(0.0, -24.0), 40.0, 0.0, TAU, 36, Color(0.45, 1.0, 0.72, 0.65), 2.5, true)
	if _dodge_time > 0.0:
		draw_arc(Vector2.ZERO, 25, 0.0, TAU, 28, Color(0.43, 0.9, 0.78, 0.8), 2.0, true)
	if _skill_cast_phase != &"" and is_alive:
		var cast_color: Color = _pending_skill_def.get("color", _resource_color) as Color
		var cast_glow: Color = _pending_skill_def.get("secondary", Color.WHITE) as Color
		if _skill_cast_phase == &"foreswing":
			var progress := 1.0 - clampf(_skill_cast_timer / maxf(_skill_cast_foreswing_total, 0.01), 0.0, 1.0)
			var ring_r := lerpf(38.0, 22.0, progress)
			draw_arc(Vector2(0.0, -24.0), ring_r, -PI * 0.5, -PI * 0.5 + TAU * progress, 32, Color(cast_glow.r, cast_glow.g, cast_glow.b, 0.88), 3.0, true)
			draw_circle(Vector2(0.0, -24.0), lerpf(10.0, 24.0, progress), Color(cast_color.r, cast_color.g, cast_color.b, 0.18 + progress * 0.18))
		elif _skill_cast_phase == &"backswing":
			var rem_frac := clampf(_skill_cast_timer / maxf(_skill_cast_backswing_total, 0.01), 0.0, 1.0)
			draw_arc(Vector2(0.0, -24.0), lerpf(36.0, 26.0, rem_frac), -PI * 0.5, -PI * 0.5 + TAU * rem_frac, 28, Color(cast_color.r, cast_color.g, cast_color.b, 0.45 * rem_frac), 2.2, true)
	if _pickup_anim_time > 0.0:
		var progress := 1.0 - (_pickup_anim_time / maxf(_pickup_anim_duration, 0.01))
		var fade := 1.0 - progress
		var ring_radius := lerpf(16.0, 52.0, progress)
		var ring_color := Color(_pickup_anim_color.r, _pickup_anim_color.g, _pickup_anim_color.b, fade * 0.88)
		draw_arc(Vector2(0.0, -18.0), ring_radius, 0.0, TAU, 32, ring_color, maxf(1.5, 3.5 * fade), true)
		var inner_color := Color(1.0, 0.96, 0.82, fade * 0.32)
		draw_circle(Vector2(0.0, -24.0), lerpf(12.0, 30.0, progress), inner_color)
		for mote_index in 6:
			var angle := TAU * float(mote_index) / 6.0 + progress * 1.4
			var mote_dist := lerpf(10.0, 34.0, progress)
			var mote_pos := Vector2(cos(angle) * mote_dist, -12.0 - progress * 44.0 + sin(angle) * 8.0)
			var mote_size := maxf(1.5, 3.6 * fade)
			draw_rect(
				Rect2(mote_pos - Vector2.ONE * mote_size * 0.5, Vector2.ONE * mote_size),
				Color(1.0, 0.96, 0.78, fade * 0.95)
			)
