extends CharacterBody2D
class_name DungeonBoss

signal health_changed(boss_name: String, current: int, maximum: int)
signal defeated(boss_id: StringName)
signal summon_minions_requested(archetype_ids: Array[StringName], origin: Vector2, tint: Color)

const PREVIOUS_SELF_ART := preload("res://ASSETS/BOSS ASSETS/Asset 23 — Floor 5 boss_ corrupted previous self.png")
const FINAL_BOSS_ART := preload("res://ASSETS/BOSS ASSETS/Asset 25 — Floor 10 final boss.png")
const PREVIOUS_SELF_ANIMATIONS := preload("res://ASSETS/BOSS ASSETS/Asset 24 — Floor 5 boss animations.png")
const HOLLOW_WARDEN_IDLE := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Idle Sheet.png")
const HOLLOW_WARDEN_WALK := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Walk Sheet.png")
const HOLLOW_WARDEN_RIFT_VOLLEY := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Rift Volley Cast Sheet.png")
const HOLLOW_WARDEN_SIGIL_BURST := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Sigil Burst Slam Sheet.png")
const HOLLOW_WARDEN_SANGUINE_SWEEP := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Sanguine Sweep Sheet.png")
const HOLLOW_WARDEN_ABYSSAL_CHARGE := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Abyssal Charge Sheet.png")
const HOLLOW_WARDEN_HURT := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Hurt Sheet.png")
const HOLLOW_WARDEN_DEATH := preload("res://ASSETS/BOSS ASSETS/Hollow Warden/Hollow Warden — Death Sheet.png")

const BOSS_AURA_ART := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Asset 39 — Boss Aura.png")
const BOSS_TELEGRAPH_ART := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Asset 40 — Boss Attack Telegraphs.png")
const BOSS_AURA_RING_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Aura Ring VFX Sheet.png")
const BOSS_RIFT_VOLLEY_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Rift Volley VFX Sheet.png")
const BOSS_SIGIL_BURST_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Sigil Burst VFX Sheet.png")
const BOSS_SANGUINE_SWEEP_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Sanguine Sweep VFX Sheet.png")
const BOSS_ABYSSAL_CHARGE_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Abyssal Charge VFX Sheet.png")
const BOSS_ENRAGE_NOVA_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Boss Skills/Boss Enrage Nova VFX Sheet.png")

const MINI_SUMMON_PORTAL_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Summon Portal VFX Sheet.png")
const MINI_SHOCKWAVE_SLAM_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Shockwave Slam VFX Sheet.png")
const MINI_HEAVY_CLEAVE_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Heavy Cleave VFX Sheet.png")
const MINI_ARMORED_CHARGE_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Armored Charge VFX Sheet.png")
const MINI_FROST_NOVA_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Frost Nova VFX Sheet.png")
const MINI_NECRO_ERUPTION_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Necro Eruption VFX Sheet.png")
const MINI_VENOM_POOL_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Venom Pool VFX Sheet.png")
const MINI_CRIMSON_METEOR_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Crimson Meteor VFX Sheet.png")
const MINI_PHANTOM_BLINK_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Phantom Blink VFX Sheet.png")
const MINI_SNIPER_RAIL_VFX := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Sniper Rail VFX Sheet.png")
const BOSS_CIRCLE_IND_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Indicators/Boss AoE Circle Indicator Sheet.png")
const BOSS_CONE_IND_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Indicators/Boss Cone Sweep Indicator Sheet.png")
const BOSS_LANE_IND_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Indicators/Boss Charge Lane Indicator Sheet.png")

const MINI_BOSS_CATALOG := {
	# Floor 5: ONLY mini-boss that summons dungeon mobs!
	&"ossuary_gaoler": {
		"name": "THE OSSUARY GAOLER",
		"role": &"melee",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor01_OssuaryGaoler",
		"accent": Color("ffa838"),
		"secondary": Color("ffe098"),
		"preferred_distance": 115.0,
		"skills": [
			{"id": &"iron_cleave", "name": "IRON CLEAVE", "telegraph": &"sweep", "vfx": "heavy_cleave"},
			{"id": &"gaolers_leap", "name": "GAOLER'S LEAP", "telegraph": &"circle", "vfx": "shockwave_slam"},
			{"id": &"call_condemned", "name": "CALL THE CONDEMNED", "telegraph": &"self", "vfx": "summon_portal", "summons": [&"skeleton", &"skeleton"]},
			{"id": &"executioners_flash", "name": "EXECUTIONER'S FLASH", "telegraph": &"flash_snap", "vfx": "heavy_cleave"},
		],
	},
	&"crypt_marksman": {
		"name": "WATCHMAN VEYR",
		"role": &"ranged",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor02_CryptMarksman",
		"accent": Color("ff7a30"),
		"secondary": Color("84bcff"),
		"preferred_distance": 280.0,
		"skills": [
			{"id": &"cinder_volley", "name": "CINDER VOLLEY", "telegraph": &"beam", "vfx": "rift_volley"},
			{"id": &"sniper_lock", "name": "SNIPER LOCK", "telegraph": &"beam", "vfx": "sniper_rail"},
			{"id": &"ricochet_flares", "name": "RICOCHET FLARES", "telegraph": &"sweep", "vfx": "sniper_rail"},
			{"id": &"deadeye_snap", "name": "DEADEYE SNAP", "telegraph": &"flash_snap", "vfx": "sniper_rail"},
		],
	},
	&"bone_cantor": {
		"name": "THE BONE CANTOR",
		"role": &"mage",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor03_BoneCantor",
		"accent": Color("44e894"),
		"secondary": Color("e4f0d4"),
		"preferred_distance": 265.0,
		"skills": [
			{"id": &"soul_lances", "name": "SOUL LANCES", "telegraph": &"beam", "vfx": "rift_volley"},
			{"id": &"grave_eruption", "name": "GRAVE ERUPTION", "telegraph": &"circle", "vfx": "necro_eruption"},
			{"id": &"requiem_ring", "name": "REQUIEM RING", "telegraph": &"self", "vfx": "necro_eruption"},
			{"id": &"soul_sever", "name": "SOUL SEVER", "telegraph": &"flash_snap", "vfx": "necro_eruption"},
		],
	},
	&"iron_juggernaut": {
		"name": "GATEKEEPER KARN",
		"role": &"melee",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor04_IronJuggernaut",
		"accent": Color("ff6c24"),
		"secondary": Color("ffce6c"),
		"preferred_distance": 115.0,
		"skills": [
			{"id": &"forge_charge", "name": "FORGE CHARGE", "telegraph": &"charge", "vfx": "armored_charge"},
			{"id": &"portcullis_slam", "name": "PORTCULLIS SLAM", "telegraph": &"self", "vfx": "shockwave_slam"},
			{"id": &"iron_whirlwind", "name": "IRON WHIRLWIND", "telegraph": &"sweep", "vfx": "heavy_cleave"},
			{"id": &"crushing_flash", "name": "CRUSHING FLASH", "telegraph": &"flash_snap", "vfx": "shockwave_slam"},
		],
	},
	&"frost_matriarch": {
		"name": "LADY VESPERS",
		"role": &"mage",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor05_FrostMatriarch",
		"accent": Color("6cdaff"),
		"secondary": Color("dcf6ff"),
		"preferred_distance": 270.0,
		"skills": [
			{"id": &"glacial_shards", "name": "GLACIAL SHARDS", "telegraph": &"self", "vfx": "frost_nova"},
			{"id": &"abyssal_rime", "name": "ABYSSAL RIME", "telegraph": &"circle", "vfx": "frost_nova"},
			{"id": &"cryo_tempest", "name": "CRYO TEMPEST", "telegraph": &"circle", "vfx": "frost_nova"},
			{"id": &"flash_freeze_snap", "name": "FLASH FREEZE", "telegraph": &"flash_snap", "vfx": "frost_nova"},
		],
	},
	&"plague_harvester": {
		"name": "THE DREDGE STALKER",
		"role": &"ranged",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor06_PlagueHarvester",
		"accent": Color("6aec5c"),
		"secondary": Color("b6ff9c"),
		"preferred_distance": 270.0,
		"skills": [
			{"id": &"venom_barrage", "name": "VENOM BARRAGE", "telegraph": &"beam", "vfx": "rift_volley"},
			{"id": &"miasma_pool", "name": "MIASMA POOL", "telegraph": &"circle", "vfx": "venom_pool"},
			{"id": &"acid_flank", "name": "ACID FLANK", "telegraph": &"charge", "vfx": "venom_pool"},
			{"id": &"blight_ambush", "name": "BLIGHT AMBUSH", "telegraph": &"flash_snap", "vfx": "venom_pool"},
		],
	},
	&"crimson_archon": {
		"name": "ARCHON MALAKOR",
		"role": &"mage",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor07_CrimsonArchon",
		"accent": Color("ff3056"),
		"secondary": Color("ffb65c"),
		"preferred_distance": 265.0,
		"skills": [
			{"id": &"rift_meteors", "name": "RIFT METEORS", "telegraph": &"circle", "vfx": "crimson_meteor"},
			{"id": &"blood_spiral", "name": "BLOOD SPIRAL", "telegraph": &"self", "vfx": "enrage_nova"},
			{"id": &"solar_cataclysm", "name": "SOLAR CATACLYSM", "telegraph": &"beam", "vfx": "crimson_meteor"},
			{"id": &"crimson_verdict", "name": "CRIMSON VERDICT", "telegraph": &"flash_snap", "vfx": "crimson_meteor"},
		],
	},
	&"grave_hunter": {
		"name": "THE GRAVE HUNTRESS",
		"role": &"ranged",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor08_GraveHunter",
		"accent": Color("ce52ff"),
		"secondary": Color("ff5c9c"),
		"preferred_distance": 285.0,
		"skills": [
			{"id": &"phantom_fan", "name": "PHANTOM FAN", "telegraph": &"beam", "vfx": "rift_volley"},
			{"id": &"execution_shot", "name": "EXECUTION SHOT", "telegraph": &"beam", "vfx": "sniper_rail"},
			{"id": &"mirror_step", "name": "MIRROR STEP", "telegraph": &"self", "vfx": "phantom_blink"},
			{"id": &"phantom_sever", "name": "PHANTOM SEVER", "telegraph": &"flash_snap", "vfx": "phantom_blink"},
		],
	},
	&"chain_warden": {
		"name": "WARDEN OF CHAINS",
		"role": &"melee",
		"folder": "res://ASSETS/BOSS ASSETS/MiniBosses/Floor09_ChainWarden",
		"accent": Color("ff4a30"),
		"secondary": Color("ffc660"),
		"preferred_distance": 125.0,
		"skills": [
			{"id": &"chain_whirl", "name": "CHAIN WHIRL", "telegraph": &"sweep", "vfx": "heavy_cleave"},
			{"id": &"abyssal_hook_leap", "name": "ABYSSAL HOOK-LEAP", "telegraph": &"circle", "vfx": "shockwave_slam"},
			{"id": &"hellchain_stampede", "name": "HELLCHAIN STAMPEDE", "telegraph": &"charge", "vfx": "armored_charge"},
			{"id": &"chain_judgment", "name": "CHAIN JUDGMENT", "telegraph": &"flash_snap", "vfx": "heavy_cleave"},
		],
	},
}

const TELEGRAPH_BEAM_REGION := Rect2(780.0, 174.0, 710.0, 170.0)
const TELEGRAPH_CIRCLE_REGION := Rect2(140.0, 0.0, 520.0, 510.0)
const TELEGRAPH_FAN_REGION := Rect2(80.0, 520.0, 680.0, 480.0)
const TELEGRAPH_BURST_REGION := Rect2(970.0, 520.0, 420.0, 480.0)
const BOSS_SKILL_IDS: Array[StringName] = [&"rift_volley", &"sigil_burst", &"sanguine_sweep", &"abyssal_charge", &"abyssal_judgment"]
const BOSS_SKILL_NAMES := ["RIFT VOLLEY", "SIGIL BURST", "SANGUINE SWEEP", "ABYSSAL CHARGE", "ABYSSAL JUDGMENT"]
const PREVIOUS_SELF_SKILL_IDS: Array[StringName] = [&"rift_volley", &"sigil_burst", &"sanguine_sweep", &"abyssal_judgment"]
const SWEEP_RANGE := 370.0
const SWEEP_HALF_ANGLE := 0.92
const SIGIL_BURST_RADIUS := 108.0
const ABYSSAL_CHARGE_SPEED := 760.0
const ABYSSAL_CHARGE_DURATION := 0.30
const ABYSSAL_CHARGE_CLEAVE_RADIUS := 138.0
const FLASH_STRIKE_WINDUP := 0.56
const FLASH_STRIKE_FINAL_WINDUP := 0.50
const FLASH_STRIKE_ENRAGED_WINDUP := 0.44
const FLASH_STRIKE_LOCK_WINDOW := 0.16
const FLASH_STRIKE_RADIUS := 178.0
const FLASH_STRIKE_DAMAGE_MULT := 1.35
const FLASH_AFTERGLOW_DURATION := 0.28
const FINAL_BOSS_MAX_HEALTH := 2400
const FINAL_BOSS_ATTACK_DAMAGE := 42
const MINI_BOSS_BASE_HEALTH := 260
const MINI_BOSS_HEALTH_PER_FLOOR := 148
const MINI_BOSS_BASE_DAMAGE := 12
const MINI_BOSS_DAMAGE_PER_FLOOR := 3
const BOSS_BASE_SPEED := 118.0
const BOSS_SPEED_PER_FLOOR := 5.0
const HOLLOW_WARDEN_CELL_SIZE := 256.0
const MINI_BOSS_CELL_SIZE := 256.0
const BOSS_ANIMATION_LAYOUT := {
	"idle": {
		"y": 0.0,
		"height": 216.0,
		"centers": [122.0, 311.0, 504.0, 687.0, 858.0, 1042.0, 1240.0, 1423.0],
		"speed": 5.0,
	},
	"walk": {
		"y": 212.0,
		"height": 202.0,
		"centers": [116.0, 303.0, 483.0, 665.0, 846.0, 1030.0, 1212.0, 1390.0],
		"speed": 7.0,
	},
	"attack": {
		"y": 414.0,
		"height": 196.0,
		"centers": [164.0, 430.0, 700.0, 930.0, 1130.0, 1400.0],
		"speed": 8.0,
	},
}
const BOSS_FRAME_WIDTH := 182.0

static var _previous_self_frames: SpriteFrames
static var _final_boss_frames: SpriteFrames
static var _mini_boss_frames_cache: Dictionary = {}
static var _aura_vfx_frames: SpriteFrames
static var _skill_vfx_frames: SpriteFrames
static var _indicator_vfx_frames: SpriteFrames
static var _additive_vfx_material: CanvasItemMaterial

var target: RunnerController
var boss_id: StringName = &"previous_self"
var boss_name := "THE PREVIOUS SELF"
var boss_role: StringName = &"boss"
var is_final_boss := false
var is_mini_boss := false
var max_health := 220
var health := 220
var attack_damage := 12
var movement_speed := 92.0
var difficulty_id: String = DifficultyCatalog.DEFAULT_DIFFICULTY
var _difficulty_cooldown_mult := 1.0
var _accent_color := Color("ff4c64")
var _secondary_color := Color("ffcad4")
var _preferred_distance := 210.0
var _mini_boss_config: Dictionary = {}
var _audio_manager: GameAudioManager
var _is_active := false
var _is_dying := false
var _is_enraged := false
var _windup_time := 0.0
var _attack_cooldown := 1.0
var _facing := Vector2.DOWN
var _hit_flash := 0.0
var _hurt_anim_time := 0.0
var _charge_time := 0.0
var _charge_hit_applied := false
var _leap_time := 0.0
var _leap_duration := 0.36
var _leap_start := Vector2.ZERO
var _leap_destination := Vector2.ZERO
var _leap_vfx_name := "shockwave_slam"
var _leap_damage_mult := 1.25
var _leap_radius := 130.0
var _base_anim_offset := Vector2(0.0, -40.0)
var _art_sprite: Sprite2D
var _aura_sprite: Sprite2D
var _aura_vfx_sprite: AnimatedSprite2D
var _telegraph_sprite: Sprite2D
var _animation_sprite: AnimatedSprite2D
var _skill_vfx_sprite: AnimatedSprite2D
var _world_skill_vfx_sprite: AnimatedSprite2D
var _target_telegraph: Sprite2D
var _sweep_telegraph: Sprite2D
var _animated_telegraph: AnimatedSprite2D
var _circle_telegraph_texture: AtlasTexture
var _burst_telegraph_texture: AtlasTexture
var _aura_time := 0.0
var _windup_duration := 1.0
var _attack_direction := Vector2.DOWN
var _attack_distance := 0.0
var _skill_target_position := Vector2.ZERO
var _skill_effect_time := 0.0
var _active_skill_index := 0
var _next_skill_index := 0
var _active_skill_id: StringName = &""
var _active_skill_name := ""
var _active_skill_is_flash_strike := false
var _flash_strike_locked := false
var _flash_afterglow_time := 0.0
var _flash_origin_pos := Vector2.ZERO
var _flash_impact_pos := Vector2.ZERO


func _ready() -> void:
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_aura_sprite = $Aura as Sprite2D
	_aura_vfx_sprite = get_node_or_null("AuraVfx") as AnimatedSprite2D
	_art_sprite = $Art as Sprite2D
	_telegraph_sprite = $Telegraph as Sprite2D
	_target_telegraph = $TargetTelegraph as Sprite2D
	_sweep_telegraph = $SweepTelegraph as Sprite2D
	_animation_sprite = get_node_or_null("Animation") as AnimatedSprite2D
	_skill_vfx_sprite = get_node_or_null("SkillVfx") as AnimatedSprite2D
	_world_skill_vfx_sprite = get_node_or_null("WorldSkillVfx") as AnimatedSprite2D

	_aura_sprite.texture = BOSS_AURA_ART
	_aura_sprite.scale = Vector2.ONE * 0.1
	_aura_sprite.modulate = Color(1.0, 1.0, 1.0, 0.36)

	_setup_vfx_sprites()

	_telegraph_sprite.texture = _create_telegraph_texture(TELEGRAPH_BEAM_REGION)
	_telegraph_sprite.scale.y = 0.45
	_circle_telegraph_texture = _create_telegraph_texture(TELEGRAPH_CIRCLE_REGION)
	_burst_telegraph_texture = _create_telegraph_texture(TELEGRAPH_BURST_REGION)
	_target_telegraph.texture = _circle_telegraph_texture
	_sweep_telegraph.texture = _create_telegraph_texture(TELEGRAPH_FAN_REGION)
	_update_art()
	add_to_group("enemies")
	set_physics_process(false)


func _setup_vfx_sprites() -> void:
	if _aura_vfx_frames == null:
		_aura_vfx_frames = _build_strip_frames([
			{"name": "aura", "texture": BOSS_AURA_RING_VFX, "frames": 8, "w": 256.0, "h": 256.0, "fps": 10.0, "loop": true},
		])
	if _skill_vfx_frames == null:
		_skill_vfx_frames = _build_strip_frames([
			{"name": "rift_volley", "texture": BOSS_RIFT_VOLLEY_VFX, "frames": 8, "w": 384.0, "h": 160.0, "fps": 18.0, "loop": false},
			{"name": "sigil_burst", "texture": BOSS_SIGIL_BURST_VFX, "frames": 8, "w": 288.0, "h": 288.0, "fps": 16.0, "loop": false},
			{"name": "sanguine_sweep", "texture": BOSS_SANGUINE_SWEEP_VFX, "frames": 8, "w": 384.0, "h": 320.0, "fps": 18.0, "loop": false},
			{"name": "abyssal_charge", "texture": BOSS_ABYSSAL_CHARGE_VFX, "frames": 8, "w": 320.0, "h": 224.0, "fps": 18.0, "loop": false},
			{"name": "enrage_nova", "texture": BOSS_ENRAGE_NOVA_VFX, "frames": 8, "w": 320.0, "h": 320.0, "fps": 16.0, "loop": false},
			{"name": "summon_portal", "texture": MINI_SUMMON_PORTAL_VFX, "frames": 16, "w": 256.0, "h": 256.0, "fps": 25.0, "loop": false},
			{"name": "shockwave_slam", "texture": MINI_SHOCKWAVE_SLAM_VFX, "frames": 16, "w": 320.0, "h": 320.0, "fps": 26.0, "loop": false},
			{"name": "heavy_cleave", "texture": MINI_HEAVY_CLEAVE_VFX, "frames": 16, "w": 384.0, "h": 320.0, "fps": 26.0, "loop": false},
			{"name": "armored_charge", "texture": MINI_ARMORED_CHARGE_VFX, "frames": 16, "w": 320.0, "h": 224.0, "fps": 26.0, "loop": false},
			{"name": "frost_nova", "texture": MINI_FROST_NOVA_VFX, "frames": 16, "w": 320.0, "h": 320.0, "fps": 25.0, "loop": false},
			{"name": "necro_eruption", "texture": MINI_NECRO_ERUPTION_VFX, "frames": 16, "w": 288.0, "h": 288.0, "fps": 25.0, "loop": false},
			{"name": "venom_pool", "texture": MINI_VENOM_POOL_VFX, "frames": 16, "w": 288.0, "h": 288.0, "fps": 25.0, "loop": false},
			{"name": "crimson_meteor", "texture": MINI_CRIMSON_METEOR_VFX, "frames": 16, "w": 288.0, "h": 320.0, "fps": 26.0, "loop": false},
			{"name": "phantom_blink", "texture": MINI_PHANTOM_BLINK_VFX, "frames": 16, "w": 256.0, "h": 256.0, "fps": 26.0, "loop": false},
			{"name": "sniper_rail", "texture": MINI_SNIPER_RAIL_VFX, "frames": 16, "w": 384.0, "h": 160.0, "fps": 26.0, "loop": false},
		])
	if _aura_vfx_sprite != null:
		_aura_vfx_sprite.sprite_frames = _aura_vfx_frames
		_aura_vfx_sprite.position = Vector2(0.0, 26.0)
		_aura_vfx_sprite.scale = Vector2(0.56, 0.34)
		_aura_vfx_sprite.modulate = Color(1.0, 0.92, 0.96, 0.78)
		_aura_vfx_sprite.play("aura")
	if _skill_vfx_sprite != null:
		_skill_vfx_sprite.sprite_frames = _skill_vfx_frames
		_skill_vfx_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_skill_vfx_sprite.visible = false
		_ensure_bloom_overlay(_skill_vfx_sprite)
		_skill_vfx_sprite.animation_finished.connect(func() -> void: _skill_vfx_sprite.visible = false)
	if _world_skill_vfx_sprite != null:
		_world_skill_vfx_sprite.sprite_frames = _skill_vfx_frames
		_world_skill_vfx_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_world_skill_vfx_sprite.visible = false
		_ensure_bloom_overlay(_world_skill_vfx_sprite)
		_world_skill_vfx_sprite.animation_finished.connect(func() -> void: _world_skill_vfx_sprite.visible = false)
	if _indicator_vfx_frames == null:
		_indicator_vfx_frames = _build_strip_frames([
			{"name": "circle", "texture": BOSS_CIRCLE_IND_SHEET, "frames": 10, "w": 256.0, "h": 256.0, "fps": 12.0, "loop": true},
			{"name": "cone", "texture": BOSS_CONE_IND_SHEET, "frames": 10, "w": 320.0, "h": 256.0, "fps": 12.0, "loop": true},
			{"name": "lane", "texture": BOSS_LANE_IND_SHEET, "frames": 10, "w": 384.0, "h": 160.0, "fps": 14.0, "loop": true},
		])
	_animated_telegraph = AnimatedSprite2D.new()
	_animated_telegraph.name = "AnimatedTelegraphIndicator"
	_animated_telegraph.sprite_frames = _indicator_vfx_frames
	_animated_telegraph.visible = false
	_animated_telegraph.z_index = 1
	add_child(_animated_telegraph)


func configure(
	player: RunnerController,
	_source_snapshot: Dictionary = {},
	final_boss: bool = false,
	floor_number: int = 10,
	requested_boss_id: StringName = &"",
	run_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> void:
	if player == null:
		push_error("A dungeon boss cannot be configured without the current player.")
		return
	target = player
	is_final_boss = final_boss or requested_boss_id == &"hollow_warden"
	_mini_boss_config = {}
	is_mini_boss = false
	difficulty_id = DifficultyCatalog.normalize_difficulty(run_difficulty)
	var ddef := DifficultyCatalog.get_difficulty_def(difficulty_id)
	var hp_mult := float(ddef.get("mob_health_mult", 1.0))
	var dmg_mult := float(ddef.get("mob_damage_mult", 1.0))
	var spd_mult := float(ddef.get("mob_speed_mult", 1.0))
	_difficulty_cooldown_mult = float(ddef.get("mob_cooldown_mult", 1.0))

	var floor_steps := maxi(0, floor_number - 1)
	if is_final_boss:
		boss_id = &"hollow_warden"
		boss_name = "THE HOLLOW WARDEN"
		boss_role = &"final_boss"
		_accent_color = Color("ff3550")
		_secondary_color = Color("ffcad4")
		_preferred_distance = 210.0
		max_health = maxi(1, roundi(float(FINAL_BOSS_MAX_HEALTH) * hp_mult))
		attack_damage = maxi(1, roundi(float(FINAL_BOSS_ATTACK_DAMAGE) * dmg_mult))
		movement_speed = minf(160.0 * spd_mult, 240.0)
	elif MINI_BOSS_CATALOG.has(requested_boss_id):
		is_mini_boss = true
		boss_id = requested_boss_id
		_mini_boss_config = MINI_BOSS_CATALOG[requested_boss_id] as Dictionary
		boss_name = str(_mini_boss_config["name"])
		boss_role = _mini_boss_config["role"] as StringName
		_accent_color = _mini_boss_config["accent"] as Color
		_secondary_color = _mini_boss_config["secondary"] as Color
		_preferred_distance = float(_mini_boss_config.get("preferred_distance", 180.0))
		max_health = maxi(1, roundi(float(MINI_BOSS_BASE_HEALTH + floor_steps * MINI_BOSS_HEALTH_PER_FLOOR) * hp_mult))
		attack_damage = maxi(1, roundi(float(MINI_BOSS_BASE_DAMAGE + floor_steps * MINI_BOSS_DAMAGE_PER_FLOOR) * dmg_mult))
		var role_base_speed := 122.0 if boss_role == &"melee" else (112.0 if boss_role == &"ranged" else 106.0)
		movement_speed = minf((role_base_speed + float(floor_steps) * 4.5) * spd_mult, 220.0)
	else:
		boss_id = &"previous_self"
		boss_name = "THE PREVIOUS SELF"
		boss_role = &"boss"
		_accent_color = Color("ff4c64")
		_secondary_color = Color("f5d9e8")
		_preferred_distance = 210.0
		max_health = maxi(1, roundi(float(MINI_BOSS_BASE_HEALTH + floor_steps * MINI_BOSS_HEALTH_PER_FLOOR) * hp_mult))
		attack_damage = maxi(1, roundi(float(MINI_BOSS_BASE_DAMAGE + floor_steps * MINI_BOSS_DAMAGE_PER_FLOOR) * dmg_mult))
		movement_speed = minf((BOSS_BASE_SPEED + float(floor_steps) * BOSS_SPEED_PER_FLOOR) * spd_mult, 200.0)

	health = max_health
	_is_dying = false
	_is_enraged = false
	_windup_time = 0.0
	_attack_cooldown = maxf(0.55, (0.85 if is_final_boss else 1.05) * _difficulty_cooldown_mult)
	_skill_effect_time = 0.0
	_hurt_anim_time = 0.0
	_charge_time = 0.0
	_charge_hit_applied = false
	_leap_time = 0.0
	_next_skill_index = 0
	_active_skill_index = 0
	_active_skill_id = &""
	_active_skill_name = ""
	_active_skill_is_flash_strike = false
	_flash_strike_locked = false
	_flash_afterglow_time = 0.0
	_flash_origin_pos = Vector2.ZERO
	_flash_impact_pos = Vector2.ZERO
	collision_layer = 2
	var collision_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	var body_shape := collision_node.shape as CircleShape2D if collision_node != null else null
	if body_shape != null:
		body_shape.radius = 46.0 if is_final_boss else 36.0
	_hide_skill_telegraphs()
	if is_instance_valid(_skill_vfx_sprite):
		_skill_vfx_sprite.visible = false
	if is_instance_valid(_world_skill_vfx_sprite):
		_world_skill_vfx_sprite.visible = false
	if is_instance_valid(_aura_vfx_sprite):
		_aura_vfx_sprite.visible = true
		_aura_vfx_sprite.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.84)
		_aura_vfx_sprite.speed_scale = 1.0
		_aura_vfx_sprite.scale = Vector2(0.96, 0.56) if is_final_boss else Vector2(0.74, 0.44)
	if is_instance_valid(_art_sprite):
		_update_art()
	health_changed.emit(boss_name, health, max_health)
	queue_redraw()


func get_boss_role() -> StringName:
	return boss_role


func get_skill_ids() -> Array[StringName]:
	if is_mini_boss:
		var ids: Array[StringName] = []
		for skill_def in _mini_boss_config.get("skills", []):
			ids.append((skill_def as Dictionary)["id"] as StringName)
		return ids
	if is_final_boss:
		return BOSS_SKILL_IDS.duplicate()
	return PREVIOUS_SELF_SKILL_IDS.duplicate()


func get_skill_display_names() -> Array[String]:
	if is_mini_boss:
		var names: Array[String] = []
		for skill_def in _mini_boss_config.get("skills", []):
			names.append(str((skill_def as Dictionary)["name"]))
		return names
	var out: Array[String] = []
	for sid in get_skill_ids():
		var idx := BOSS_SKILL_IDS.find(sid)
		if idx >= 0 and idx < BOSS_SKILL_NAMES.size():
			out.append(BOSS_SKILL_NAMES[idx])
	return out


func get_flash_strike_skill_id() -> StringName:
	if is_mini_boss:
		for skill_def in _mini_boss_config.get("skills", []):
			var def_dict := skill_def as Dictionary
			if (def_dict.get("telegraph", &"") as StringName) == &"flash_snap":
				return def_dict["id"] as StringName
		return &""
	return &"abyssal_judgment"


func is_flash_strike_skill(skill_id: StringName) -> bool:
	if skill_id == &"abyssal_judgment":
		return true
	if is_mini_boss:
		for skill_def in _mini_boss_config.get("skills", []):
			var def_dict := skill_def as Dictionary
			if (def_dict["id"] as StringName) == skill_id:
				return (def_dict.get("telegraph", &"") as StringName) == &"flash_snap"
	return false


func is_in_dodge_window() -> bool:
	return is_attack_telegraphed() and _active_skill_is_flash_strike and _windup_time <= FLASH_STRIKE_LOCK_WINDOW


func start_encounter() -> void:
	_is_active = true
	set_physics_process(true)


func is_attack_telegraphed() -> bool:
	return _windup_time > 0.0


func begin_attack_telegraph(skill_id: StringName = &"") -> void:
	if is_mini_boss:
		_begin_mini_boss_telegraph(skill_id)
		return
	var pool: Array[StringName] = BOSS_SKILL_IDS if is_final_boss else PREVIOUS_SELF_SKILL_IDS
	var pool_size := pool.size()
	var chosen_id: StringName
	if skill_id == &"":
		var pool_idx := _next_skill_index % pool_size
		chosen_id = pool[pool_idx]
		_next_skill_index = (pool_idx + 1) % pool_size
	else:
		var pool_idx := pool.find(skill_id)
		if pool_idx < 0 and BOSS_SKILL_IDS.find(skill_id) < 0:
			push_error("Unknown boss skill requested: %s" % skill_id)
			return
		chosen_id = skill_id
		_next_skill_index = ((pool_idx if pool_idx >= 0 else 0) + 1) % pool_size
	_active_skill_index = BOSS_SKILL_IDS.find(chosen_id)
	_active_skill_id = chosen_id
	_active_skill_name = BOSS_SKILL_NAMES[_active_skill_index]
	_active_skill_is_flash_strike = _active_skill_id == &"abyssal_judgment"
	_flash_strike_locked = false
	if _active_skill_is_flash_strike:
		_windup_duration = (
			(FLASH_STRIKE_ENRAGED_WINDUP if _is_enraged else FLASH_STRIKE_FINAL_WINDUP)
			if is_final_boss
			else FLASH_STRIKE_WINDUP
		)
	else:
		_windup_duration = (0.62 if _is_enraged else 0.78) if is_final_boss else 0.92
		if _active_skill_index == 1:
			_windup_duration += 0.12
		elif _active_skill_index == 2:
			_windup_duration += 0.08
		elif _active_skill_index == 3:
			_windup_duration += 0.06
	_windup_time = _windup_duration
	_skill_effect_time = 0.0
	_hurt_anim_time = 0.0
	_skill_target_position = _clamp_world_position_to_room(target.global_position) if is_instance_valid(target) else global_position
	var target_offset := _skill_target_position - global_position
	_attack_distance = minf(target_offset.length(), 720.0 if _active_skill_is_flash_strike else 640.0)
	_attack_direction = target_offset.normalized() if target_offset.length_squared() > 0.01 else _facing
	_facing = _attack_direction
	_play_skill_cast_animation(_active_skill_index)
	if _audio_manager != null:
		if _active_skill_is_flash_strike:
			_audio_manager.play_sfx("hazard")
		_audio_manager.play_sfx("boss_attack")
	_update_attack_telegraph()
	queue_redraw()


func _begin_mini_boss_telegraph(requested_skill_id: StringName) -> void:
	var skills: Array = _mini_boss_config.get("skills", [])
	if skills.is_empty():
		return
	var chosen_index := _next_skill_index % skills.size()
	if requested_skill_id != &"":
		chosen_index = -1
		for i in range(skills.size()):
			if ((skills[i] as Dictionary)["id"] as StringName) == requested_skill_id:
				chosen_index = i
				break
		if chosen_index < 0:
			push_error("Unknown mini-boss skill requested for %s: %s" % [boss_id, requested_skill_id])
			return
	_active_skill_index = chosen_index
	_next_skill_index = (chosen_index + 1) % skills.size()
	var skill_def: Dictionary = skills[chosen_index] as Dictionary
	_active_skill_id = skill_def["id"] as StringName
	_active_skill_name = str(skill_def["name"])
	var telegraph_kind: StringName = skill_def.get("telegraph", &"beam")
	_active_skill_is_flash_strike = telegraph_kind == &"flash_snap"
	_flash_strike_locked = false
	if _active_skill_is_flash_strike:
		_windup_duration = FLASH_STRIKE_WINDUP
	else:
		_windup_duration = 0.88 if telegraph_kind in [&"circle", &"charge", &"self"] else 0.76
		if _active_skill_id in [&"sniper_lock", &"execution_shot"]:
			_windup_duration = 0.92
	_windup_time = _windup_duration
	_skill_effect_time = 0.0
	_hurt_anim_time = 0.0
	_skill_target_position = _clamp_world_position_to_room(target.global_position) if is_instance_valid(target) else global_position
	var target_offset := _skill_target_position - global_position
	_attack_distance = minf(target_offset.length(), 720.0 if _active_skill_is_flash_strike else 660.0)
	_attack_direction = target_offset.normalized() if target_offset.length_squared() > 0.01 else _facing
	_facing = _attack_direction
	_play_animation("attack")
	if _audio_manager != null:
		if _active_skill_is_flash_strike:
			_audio_manager.play_sfx("hazard")
		_audio_manager.play_sfx("boss_attack")
	_update_attack_telegraph()
	queue_redraw()


func _play_skill_cast_animation(skill_index: int) -> void:
	var anim_name := "attack"
	if is_final_boss and _animation_sprite != null and _animation_sprite.sprite_frames != null:
		var candidate := str(BOSS_SKILL_IDS[skill_index])
		if _animation_sprite.sprite_frames.has_animation(candidate):
			anim_name = candidate
		elif candidate == "abyssal_judgment" and _animation_sprite.sprite_frames.has_animation("abyssal_charge"):
			anim_name = "abyssal_charge"
	_play_animation(anim_name)


func take_damage(amount: int) -> void:
	if not _is_active or _is_dying or health <= 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	_hit_flash = 0.16
	_spawn_boss_damage_popup(amount)
	health_changed.emit(boss_name, health, max_health)

	# Trigger Phase 2 Enrage at 50% HP on the Final Boss
	if is_final_boss and not _is_enraged and health > 0 and health * 2 <= max_health:
		_trigger_phase_enrage()

	if health > 0 and _windup_time <= 0.0 and _charge_time <= 0.0 and _leap_time <= 0.0:
		if _animation_sprite != null and _animation_sprite.sprite_frames != null and _animation_sprite.sprite_frames.has_animation("hurt"):
			_hurt_anim_time = 0.24
			_play_animation("hurt")

	queue_redraw()
	if health == 0:
		_is_active = false
		_is_dying = true
		_windup_time = 0.0
		_charge_time = 0.0
		_leap_time = 0.0
		_active_skill_is_flash_strike = false
		_flash_strike_locked = false
		_flash_afterglow_time = 0.0
		if is_instance_valid(_animation_sprite):
			_animation_sprite.position = _base_anim_offset
		collision_layer = 0
		set_physics_process(false)
		_hide_skill_telegraphs()
		if is_instance_valid(_aura_sprite):
			_aura_sprite.visible = false
		if is_instance_valid(_aura_vfx_sprite):
			_aura_vfx_sprite.visible = false
		if is_instance_valid(_skill_vfx_sprite):
			_skill_vfx_sprite.visible = false
		defeated.emit(boss_id)
		if (
			is_instance_valid(_animation_sprite)
			and _animation_sprite.sprite_frames != null
			and _animation_sprite.sprite_frames.has_animation("death")
			and is_inside_tree()
		):
			_animation_sprite.modulate = Color.WHITE
			_animation_sprite.play("death")
			_animation_sprite.animation_finished.connect(queue_free, CONNECT_ONE_SHOT)
		else:
			queue_free()


func _spawn_boss_damage_popup(amount: int) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var popup := Label.new()
	popup.name = "BossDamagePopup"
	popup.text = "-%d" % amount
	popup.z_index = 15
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var is_heavy := amount >= 18
	popup.global_position = global_position + Vector2(-48.0 + randf_range(-20.0, 20.0), -116.0)
	popup.size = Vector2(96.0, 24.0)
	popup.add_theme_font_size_override("font_size", 16 if is_heavy else 13)
	popup.add_theme_color_override("font_color", Color("ffd86e") if is_heavy else Color("fff0e6"))
	popup.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.03, 0.96))
	popup.add_theme_constant_override("shadow_offset_x", 1)
	popup.add_theme_constant_override("shadow_offset_y", 1)
	get_parent().add_child(popup)
	var tw := popup.create_tween()
	tw.set_parallel(true)
	tw.tween_property(popup, "global_position:y", popup.global_position.y - 40.0, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(popup, "modulate:a", 0.0, 0.62).set_delay(0.20)
	tw.chain().tween_callback(popup.queue_free)


func _trigger_phase_enrage() -> void:
	_is_enraged = true
	if is_instance_valid(_aura_vfx_sprite):
		_aura_vfx_sprite.modulate = Color(1.0, 0.48, 0.58, 0.98)
		_aura_vfx_sprite.speed_scale = 1.75
		_aura_vfx_sprite.scale = Vector2(1.22, 0.70) if is_final_boss else Vector2(0.84, 0.48)
	_play_local_skill_vfx("enrage_nova", Vector2(0.0, -32.0), 0.0, Vector2.ONE * 1.38)
	if _audio_manager != null:
		_audio_manager.play_sfx("boss_entrance")


func _physics_process(delta: float) -> void:
	_aura_time += delta
	var aura_pulse := (sin(_aura_time * (4.4 if _is_enraged else 2.4)) + 1.0) * 0.5
	var base_aura_scale := (0.20 if _is_enraged else 0.165) if is_final_boss else (0.135 if _is_enraged else 0.12)
	_aura_sprite.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, (0.48 if _is_enraged else 0.30) + aura_pulse * 0.18)
	_aura_sprite.scale = Vector2.ONE * (base_aura_scale + aura_pulse * 0.018)
	if _skill_effect_time > 0.0:
		_skill_effect_time = maxf(0.0, _skill_effect_time - delta)
		_target_telegraph.modulate.a = _skill_effect_time / 0.3
		if _skill_effect_time <= 0.0 and _windup_time <= 0.0:
			_target_telegraph.visible = false
	if _flash_afterglow_time > 0.0:
		_flash_afterglow_time = maxf(0.0, _flash_afterglow_time - delta)
	if target == null or not is_instance_valid(target) or not target.is_alive:
		velocity = Vector2.ZERO
		move_and_slide()
		_active_skill_is_flash_strike = false
		_flash_strike_locked = false
		_hide_skill_telegraphs()
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_hurt_anim_time = maxf(0.0, _hurt_anim_time - delta)
	_art_sprite.modulate = Color("fff0d4") if _hit_flash > 0.0 else Color.WHITE

	# Active Leap skill execution (e.g. Gaoler's Leap / Abyssal Hook-Leap)
	if _leap_time > 0.0:
		_leap_time = maxf(0.0, _leap_time - delta)
		var progress := 1.0 - (_leap_time / maxf(_leap_duration, 0.01))
		global_position = _leap_start.lerp(_leap_destination, progress)
		if is_instance_valid(_animation_sprite):
			var arc_height := sin(progress * PI) * 96.0
			_animation_sprite.position = _base_anim_offset + Vector2(0.0, -arc_height)
		if _leap_time <= 0.0:
			global_position = _leap_destination
			if is_instance_valid(_animation_sprite):
				_animation_sprite.position = _base_anim_offset
			_finish_boss_leap()
		queue_redraw()
		return

	# Active Charge dash execution (Abyssal Charge / Forge Charge)
	if _charge_time > 0.0:
		_charge_time = maxf(0.0, _charge_time - delta)
		velocity = _attack_direction * ABYSSAL_CHARGE_SPEED
		move_and_slide()
		if not _charge_hit_applied and is_instance_valid(target):
			if global_position.distance_to(target.global_position) <= ABYSSAL_CHARGE_CLEAVE_RADIUS:
				_charge_hit_applied = true
				target.take_damage(attack_damage)
		if _charge_time <= 0.0:
			velocity = Vector2.ZERO
			if not _charge_hit_applied and is_instance_valid(target):
				if global_position.distance_to(target.global_position) <= ABYSSAL_CHARGE_CLEAVE_RADIUS:
					_charge_hit_applied = true
					target.take_damage(attack_damage)
		queue_redraw()
		return

	var offset := target.global_position - global_position
	var distance := offset.length()
	if distance > 0.01 and _windup_time <= 0.0:
		_facing = offset.normalized()
	var effective_speed := movement_speed * (1.24 if _is_enraged else 1.0)
	if _windup_time > 0.0:
		velocity = Vector2.ZERO
	elif is_mini_boss and boss_role in [&"ranged", &"mage"] and distance < _preferred_distance * 0.52:
		# Ranged and mage mini-bosses gracefully reposition away if crowded
		velocity = -offset.normalized() * effective_speed * 0.78
	elif distance > _preferred_distance:
		velocity = offset.normalized() * effective_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if _windup_time <= 0.0 and _hurt_anim_time <= 0.0:
		_play_animation("walk" if velocity.length_squared() > 0.0 else "idle")
	elif _animation_sprite != null:
		_animation_sprite.modulate = Color("fff0d4") if _hit_flash > 0.0 else (Color("ffe0e6") if _is_enraged else Color.WHITE)

	if _attack_cooldown <= 0.0 and _windup_time <= 0.0 and distance <= 680.0:
		begin_attack_telegraph()
	if _windup_time > 0.0:
		if _active_skill_is_flash_strike and is_instance_valid(target):
			if _windup_time > FLASH_STRIKE_LOCK_WINDOW:
				_skill_target_position = _clamp_world_position_to_room(target.global_position)
				var track_offset := _skill_target_position - global_position
				_attack_distance = minf(track_offset.length(), 720.0)
				if track_offset.length_squared() > 0.01:
					_attack_direction = track_offset.normalized()
					_facing = _attack_direction
			elif not _flash_strike_locked:
				_flash_strike_locked = true
				_skill_target_position = _clamp_world_position_to_room(target.global_position)
				var snap_offset := _skill_target_position - global_position
				_attack_distance = minf(snap_offset.length(), 720.0)
				if snap_offset.length_squared() > 0.01:
					_attack_direction = snap_offset.normalized()
					_facing = _attack_direction
				if _audio_manager != null:
					_audio_manager.play_sfx("skill_quick_draw")
		_update_attack_telegraph()
		_windup_time = maxf(0.0, _windup_time - delta)
		if _windup_time <= 0.0:
			_fire_attack()
			var base_boss_cd := (0.94 if _is_enraged else 1.28) if is_final_boss else 1.55
			_attack_cooldown = maxf(0.62, base_boss_cd * _difficulty_cooldown_mult)
	queue_redraw()


func _update_attack_telegraph() -> void:
	if _windup_time <= 0.0 or target == null or not is_instance_valid(target):
		_hide_skill_telegraphs()
		return
	var progress := 1.0 - _windup_time / maxf(_windup_duration, 0.01)
	var pulse := (sin(_aura_time * 18.0) + 1.0) * 0.5

	if is_mini_boss:
		var skills: Array = _mini_boss_config.get("skills", [])
		if _active_skill_index < 0 or _active_skill_index >= skills.size():
			_hide_skill_telegraphs()
			return
		var telegraph_kind: StringName = (skills[_active_skill_index] as Dictionary).get("telegraph", &"beam")
		_telegraph_sprite.visible = telegraph_kind in [&"beam", &"charge", &"flash_snap"]
		_target_telegraph.visible = telegraph_kind in [&"circle", &"self", &"flash_snap"]
		_sweep_telegraph.visible = telegraph_kind == &"sweep"
		match telegraph_kind:
			&"flash_snap":
				_update_flash_strike_telegraph(progress, pulse)
			&"beam":
				var beam_len := maxf(_attack_distance, 260.0)
				_telegraph_sprite.position = _attack_direction * beam_len * 0.5
				_telegraph_sprite.rotation = _attack_direction.angle()
				_telegraph_sprite.scale.x = beam_len / TELEGRAPH_BEAM_REGION.size.x
				_telegraph_sprite.scale.y = 0.28 + progress * 0.14 + pulse * 0.06
				_telegraph_sprite.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.65 + progress * 0.28 + pulse * 0.07)
			&"charge":
				var charge_dist := clampf(_attack_distance, 190.0, 340.0)
				_telegraph_sprite.position = _attack_direction * charge_dist * 0.5
				_telegraph_sprite.rotation = _attack_direction.angle()
				_telegraph_sprite.scale.x = charge_dist / TELEGRAPH_BEAM_REGION.size.x
				_telegraph_sprite.scale.y = 0.50 + progress * 0.18 + pulse * 0.08
				_telegraph_sprite.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.68 + progress * 0.26 + pulse * 0.06)
			&"circle":
				_target_telegraph.texture = _circle_telegraph_texture
				_target_telegraph.global_position = _skill_target_position
				_target_telegraph.scale = Vector2.ONE * (0.32 + progress * 0.07 + pulse * 0.02)
				_target_telegraph.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.68 + progress * 0.28 + pulse * 0.04)
			&"self":
				_target_telegraph.texture = _circle_telegraph_texture
				_target_telegraph.global_position = global_position
				_target_telegraph.scale = Vector2.ONE * (0.38 + progress * 0.10 + pulse * 0.03)
				_target_telegraph.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.62 + progress * 0.30 + pulse * 0.06)
			&"sweep":
				_sweep_telegraph.position = _attack_direction * (SWEEP_RANGE * 0.46)
				_sweep_telegraph.rotation = _attack_direction.angle() + PI * 0.5
				_sweep_telegraph.scale = Vector2.ONE * (0.60 + progress * 0.05)
				_sweep_telegraph.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.64 + progress * 0.28 + pulse * 0.08)
		_update_animated_indicator(telegraph_kind, progress)
		return

	_telegraph_sprite.visible = _active_skill_index == 0 or _active_skill_index == 3 or _active_skill_index == 4
	_target_telegraph.visible = _active_skill_index == 1 or _active_skill_index == 4
	_sweep_telegraph.visible = _active_skill_index == 2
	match _active_skill_index:
		0:
			_target_telegraph.texture = _circle_telegraph_texture
			_telegraph_sprite.position = _attack_direction * _attack_distance * 0.5
			_telegraph_sprite.rotation = _attack_direction.angle()
			_telegraph_sprite.scale.x = maxf(_attack_distance, 80.0) / TELEGRAPH_BEAM_REGION.size.x
			_telegraph_sprite.scale.y = 0.38 + progress * 0.16 + pulse * 0.08
			_telegraph_sprite.modulate = Color(1.0, 0.85, 0.90, 0.62 + progress * 0.28 + pulse * 0.1)
			_update_animated_indicator(&"beam", progress)
		1:
			_target_telegraph.texture = _circle_telegraph_texture
			_target_telegraph.global_position = _skill_target_position
			_target_telegraph.scale = Vector2.ONE * (0.3 + progress * 0.06 + pulse * 0.02)
			_target_telegraph.modulate = Color(1.0, 0.28, 0.34, 0.65 + progress * 0.3 + pulse * 0.05)
			_update_animated_indicator(&"circle", progress)
		2:
			_sweep_telegraph.position = _attack_direction * SWEEP_RANGE * 0.5
			_sweep_telegraph.rotation = _attack_direction.angle() + PI * 0.5
			_sweep_telegraph.scale = Vector2.ONE * (0.63 + progress * 0.04)
			_sweep_telegraph.modulate = Color(1.0, 0.24, 0.32, 0.62 + progress * 0.3 + pulse * 0.08)
			_update_animated_indicator(&"sweep", progress)
		3:
			var charge_dist := clampf(_attack_distance, 180.0, 320.0)
			_telegraph_sprite.position = _attack_direction * charge_dist * 0.5
			_telegraph_sprite.rotation = _attack_direction.angle()
			_telegraph_sprite.scale.x = charge_dist / TELEGRAPH_BEAM_REGION.size.x
			_telegraph_sprite.scale.y = 0.52 + progress * 0.18 + pulse * 0.08
			_telegraph_sprite.modulate = Color(1.0, 0.26, 0.42, 0.66 + progress * 0.26 + pulse * 0.08)
			_update_animated_indicator(&"charge", progress)
		4:
			_update_flash_strike_telegraph(progress, pulse)
			_update_animated_indicator(&"flash_snap", progress)


func _update_flash_strike_telegraph(progress: float, pulse: float) -> void:
	var in_lock := _flash_strike_locked or _windup_time <= FLASH_STRIKE_LOCK_WINDOW
	var to_target := _skill_target_position - global_position
	var dist := maxf(to_target.length(), 48.0)
	var dir := to_target.normalized() if to_target.length_squared() > 0.01 else _attack_direction
	_telegraph_sprite.position = dir * dist * 0.5
	_telegraph_sprite.rotation = dir.angle()
	_telegraph_sprite.scale.x = dist / TELEGRAPH_BEAM_REGION.size.x
	_telegraph_sprite.scale.y = (0.28 + pulse * 0.08) if in_lock else (0.14 + progress * 0.08)
	_telegraph_sprite.modulate = (
		Color(1.0, 0.96, 0.72, 0.94)
		if in_lock
		else Color(1.0, 0.32, 0.36, 0.62 + progress * 0.26)
	)
	_target_telegraph.texture = _circle_telegraph_texture
	_target_telegraph.global_position = _skill_target_position
	var ring_scale := (FLASH_STRIKE_RADIUS * 2.0) / TELEGRAPH_CIRCLE_REGION.size.x
	_target_telegraph.scale = Vector2.ONE * (ring_scale * (1.03 if in_lock else (1.08 - progress * 0.06)))
	_target_telegraph.modulate = (
		Color(1.0, 0.94, 0.66, 0.94)
		if in_lock
		else Color(1.0, 0.24, 0.32, 0.66 + progress * 0.26 + pulse * 0.06)
	)


func _update_animated_indicator(telegraph_kind: StringName, progress: float) -> void:
	if not is_instance_valid(_animated_telegraph) or _animated_telegraph.sprite_frames == null:
		return
	var frame_idx := clampi(int(progress * 9.99), 0, 9)
	_animated_telegraph.visible = true
	_animated_telegraph.modulate = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.85)
	match telegraph_kind:
		&"flash_snap":
			var in_lock := _flash_strike_locked or _windup_time <= FLASH_STRIKE_LOCK_WINDOW
			_animated_telegraph.animation = "circle"
			_animated_telegraph.frame = frame_idx
			_animated_telegraph.global_position = _skill_target_position
			_animated_telegraph.rotation = 0.0
			_animated_telegraph.scale = Vector2.ONE * 1.48
			_animated_telegraph.modulate = Color(1.0, 0.95, 0.68, 0.96) if in_lock else Color(1.0, 0.28, 0.36, 0.90)
		&"circle":
			_animated_telegraph.animation = "circle"
			_animated_telegraph.frame = frame_idx
			_animated_telegraph.global_position = _skill_target_position
			_animated_telegraph.rotation = 0.0
			_animated_telegraph.scale = Vector2.ONE * 1.18
		&"self":
			_animated_telegraph.animation = "circle"
			_animated_telegraph.frame = frame_idx
			_animated_telegraph.global_position = global_position
			_animated_telegraph.rotation = 0.0
			_animated_telegraph.scale = Vector2.ONE * 1.32
		&"sweep":
			_animated_telegraph.animation = "cone"
			_animated_telegraph.frame = frame_idx
			_animated_telegraph.position = _attack_direction * (SWEEP_RANGE * 0.45)
			_animated_telegraph.rotation = _attack_direction.angle()
			_animated_telegraph.scale = Vector2.ONE * 1.05
		_:
			var lane_dist := clampf(_attack_distance, 210.0, 360.0)
			_animated_telegraph.animation = "lane"
			_animated_telegraph.frame = frame_idx
			_animated_telegraph.position = _attack_direction * (lane_dist * 0.5)
			_animated_telegraph.rotation = _attack_direction.angle()
			_animated_telegraph.scale = Vector2(lane_dist / 350.0, 0.65 if telegraph_kind == &"beam" else 0.92)


func _fire_attack() -> void:
	_hide_skill_telegraphs()
	var fired_flash := _active_skill_is_flash_strike
	_active_skill_is_flash_strike = false
	_flash_strike_locked = false
	if is_mini_boss:
		_fire_mini_boss_skill(_active_skill_id)
		return
	match _active_skill_index:
		0:
			_fire_rift_volley()
		1:
			_fire_sigil_burst()
		2:
			_fire_sanguine_sweep()
		3:
			_fire_abyssal_charge()
		4:
			_fire_abyssal_judgment()
		_:
			if fired_flash:
				_fire_abyssal_judgment()


func _fire_mini_boss_skill(skill_id: StringName) -> void:
	match skill_id:
		# Floor 5: THE OSSUARY GAOLER (Melee — ONLY mini-boss that summons mobs!)
		&"iron_cleave":
			_execute_cone_cleave("heavy_cleave", 320.0, 0.95, 1.15, _accent_color)
		&"gaolers_leap":
			_begin_boss_leap(_skill_target_position, "shockwave_slam", 1.25, 128.0)
		&"call_condemned":
			_execute_summon_skill([&"skeleton", &"skeleton"], "summon_portal", false)
		&"executioners_flash":
			_execute_flash_strike("heavy_cleave", true, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 2: WATCHMAN VEYR (Ranged)
		&"cinder_volley":
			_execute_projectile_spread([-0.24, 0.0, 0.24], 520.0, 640.0, 1.0, 0, "rift_volley")
		&"sniper_lock":
			_execute_sniper_rail_shot(840.0, 740.0, 1.45, 2)
		&"ricochet_flares":
			_execute_evasive_vault(-_attack_direction, 128.0)
			_execute_projectile_spread([-0.48, -0.24, 0.0, 0.24, 0.48], 560.0, 680.0, 0.92, 1, "sniper_rail")
		&"deadeye_snap":
			_execute_flash_strike("sniper_rail", false, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 3: THE BONE CANTOR (Mage)
		&"soul_lances":
			_execute_projectile_spread([-0.34, -0.17, 0.0, 0.17, 0.34], 470.0, 640.0, 0.9, 0, "rift_volley")
		&"grave_eruption":
			_execute_ground_eruption(_skill_target_position, "necro_eruption", 116.0, 1.2, 2)
		&"requiem_ring":
			_execute_self_nova("necro_eruption", 178.0, 1.1)
			_execute_radial_projectile_nova(10, 410.0, 620.0, 0.88, "necro_eruption")
		&"soul_sever":
			_execute_flash_strike("necro_eruption", false, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 4: GATEKEEPER KARN (Melee)
		&"forge_charge":
			_charge_time = ABYSSAL_CHARGE_DURATION + 0.04
			_charge_hit_applied = false
			_play_local_skill_vfx("armored_charge", _attack_direction * 54.0 + Vector2(0.0, -24.0), _attack_direction.angle(), Vector2.ONE * 1.15, _accent_color)
			if _audio_manager != null:
				_audio_manager.play_sfx("dash")
		&"portcullis_slam":
			_execute_self_nova("shockwave_slam", 195.0, 1.3)
		&"iron_whirlwind":
			_execute_cone_cleave("heavy_cleave", 340.0, 1.25, 1.25, _accent_color)
			_execute_radial_projectile_nova(6, 460.0, 560.0, 0.85, "shockwave_slam")
		&"crushing_flash":
			_execute_flash_strike("shockwave_slam", true, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 1: LADY VESPERS (Mage)
		&"glacial_shards":
			_execute_radial_projectile_nova(8, 430.0, 620.0, 0.95, "frost_nova")
		&"abyssal_rime":
			_execute_ground_eruption(_skill_target_position, "frost_nova", 124.0, 1.25, 0)
		&"cryo_tempest":
			_execute_ground_eruption(_skill_target_position, "frost_nova", 118.0, 1.15, 2)
			_execute_arena_blink("phantom_blink")
		&"flash_freeze_snap":
			_execute_flash_strike("frost_nova", false, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 6: THE DREDGE STALKER (Ranged)
		&"venom_barrage":
			_execute_projectile_spread([-0.30, -0.10, 0.10, 0.30], 540.0, 650.0, 0.95, 0, "rift_volley")
		&"miasma_pool":
			_execute_ground_eruption(_skill_target_position, "venom_pool", 122.0, 1.2, 1)
		&"acid_flank":
			_execute_evasive_vault(_attack_direction.orthogonal(), 155.0)
			_execute_self_nova("venom_pool", 168.0, 1.05)
			_execute_radial_projectile_nova(6, 460.0, 600.0, 0.88, "venom_pool")
		&"blight_ambush":
			_execute_flash_strike("venom_pool", false, FLASH_STRIKE_DAMAGE_MULT)

		# Floor 7: ARCHON MALAKOR (Mage)
		&"rift_meteors":
			_execute_ground_eruption(_skill_target_position, "crimson_meteor", 124.0, 1.35, 2)
		&"blood_spiral":
			_execute_radial_projectile_nova(10, 450.0, 640.0, 0.95, "enrage_nova")
		&"solar_cataclysm":
			_execute_sniper_rail_shot(820.0, 740.0, 1.35, 2)
			var mid_lane := _clamp_world_position_to_room(global_position + _attack_direction * 195.0)
			_execute_ground_eruption(mid_lane, "crimson_meteor", 118.0, 1.2, 2)
		&"crimson_verdict":
			_execute_flash_strike("crimson_meteor", false, FLASH_STRIKE_DAMAGE_MULT + 0.05)

		# Floor 8: THE GRAVE HUNTRESS (Ranged)
		&"phantom_fan":
			_execute_projectile_spread([-0.34, -0.17, 0.0, 0.17, 0.34], 560.0, 660.0, 0.95, 0, "rift_volley")
		&"execution_shot":
			_execute_sniper_rail_shot(890.0, 760.0, 1.5, 3)
		&"mirror_step":
			var origin_blast := global_position
			_execute_arena_blink("phantom_blink")
			_execute_ground_eruption(origin_blast, "phantom_blink", 132.0, 1.15, 0)
			if is_instance_valid(target):
				var re_aim := target.global_position - global_position
				if re_aim.length_squared() > 0.01:
					_attack_direction = re_aim.normalized()
			_execute_projectile_spread([-0.12, 0.12], 780.0, 720.0, 1.15, 2, "sniper_rail")
		&"phantom_sever":
			_execute_flash_strike("phantom_blink", true, FLASH_STRIKE_DAMAGE_MULT + 0.05)

		# Floor 9: WARDEN OF CHAINS (Melee)
		&"chain_whirl":
			_execute_cone_cleave("heavy_cleave", 355.0, 1.05, 1.25, _accent_color)
		&"abyssal_hook_leap":
			_begin_boss_leap(_skill_target_position, "shockwave_slam", 1.35, 142.0)
		&"hellchain_stampede":
			_charge_time = ABYSSAL_CHARGE_DURATION + 0.06
			_charge_hit_applied = false
			_play_local_skill_vfx("armored_charge", _attack_direction * 58.0 + Vector2(0.0, -24.0), _attack_direction.angle(), Vector2.ONE * 1.22, _accent_color)
			_execute_radial_projectile_nova(8, 490.0, 600.0, 0.92, "shockwave_slam")
			if _audio_manager != null:
				_audio_manager.play_sfx("dash")
		&"chain_judgment":
			_execute_flash_strike("heavy_cleave", true, FLASH_STRIKE_DAMAGE_MULT + 0.05)
		_:
			_fire_rift_volley()


func _execute_flash_strike(vfx_name: String, blink_to_target: bool, dmg_mult: float) -> void:
	var strike_pos := _clamp_world_position_to_room(_skill_target_position)
	_flash_origin_pos = global_position
	_flash_impact_pos = strike_pos
	_flash_afterglow_time = FLASH_AFTERGLOW_DURATION

	var to_strike := strike_pos - global_position
	var strike_dir := to_strike.normalized() if to_strike.length_squared() > 0.01 else _attack_direction
	_facing = strike_dir

	if blink_to_target:
		_spawn_transient_vfx("phantom_blink", global_position + Vector2(0.0, -24.0), Vector2.ONE * 0.92, _accent_color)
		global_position = _clamp_world_position_to_room(strike_pos - strike_dir * 48.0)

	_target_telegraph.texture = _burst_telegraph_texture
	_target_telegraph.global_position = strike_pos
	_target_telegraph.scale = Vector2.ONE * 0.56
	_target_telegraph.modulate = Color(1.0, 0.94, 0.72, 1.0)
	_target_telegraph.visible = true
	_skill_effect_time = 0.28

	var vfx_rot := strike_dir.angle() if vfx_name in ["heavy_cleave", "sniper_rail", "sanguine_sweep"] else 0.0
	_play_world_skill_vfx(vfx_name, strike_pos + Vector2(0.0, -22.0), vfx_rot, Vector2.ONE * 1.28, _accent_color.lightened(0.18))
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_shadow_impact")

	if is_instance_valid(target):
		var dist := target.global_position.distance_to(strike_pos)
		if dist <= FLASH_STRIKE_RADIUS:
			if target.is_dodging_or_invulnerable():
				target.notify_perfect_dodge()
			else:
				var dmg := maxi(1, roundi(float(attack_damage) * dmg_mult))
				target.take_damage(dmg, true)
		elif target.is_dodging_or_invulnerable():
			target.notify_perfect_dodge()
	queue_redraw()


func _execute_cone_cleave(vfx_name: String, reach: float, half_angle: float, dmg_mult: float, tint: Color) -> void:
	_play_local_skill_vfx(vfx_name, _attack_direction * 98.0 + Vector2(0.0, -28.0), _attack_direction.angle(), Vector2.ONE * 1.08, tint)
	if _audio_manager != null:
		_audio_manager.play_sfx("melee_impact")
	if not is_instance_valid(target):
		return
	var offset := target.global_position - global_position
	if (
		offset.length() <= reach
		and offset.length_squared() > 0.01
		and absf(_attack_direction.angle_to(offset.normalized())) <= half_angle
	):
		target.take_damage(maxi(1, roundi(float(attack_damage) * dmg_mult)))


func _begin_boss_leap(destination: Vector2, vfx_name: String, dmg_mult: float, radius: float) -> void:
	var clamped_dest := _clamp_world_position_to_room(destination)
	_leap_start = global_position
	_leap_destination = clamped_dest
	_leap_duration = 0.36
	_leap_time = _leap_duration
	_leap_vfx_name = vfx_name
	_leap_damage_mult = dmg_mult
	_leap_radius = radius
	if _audio_manager != null:
		_audio_manager.play_sfx("dash")


func _finish_boss_leap() -> void:
	_play_local_skill_vfx(_leap_vfx_name, Vector2(0.0, -14.0), 0.0, Vector2.ONE * 1.05, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_ground_impact")
	if is_instance_valid(target) and target.global_position.distance_to(global_position) <= _leap_radius:
		target.take_damage(maxi(1, roundi(float(attack_damage) * _leap_damage_mult)))


func _execute_projectile_spread(angles: Array, speed: float, max_range: float, dmg_mult: float, pierce: int, vfx_name: String) -> void:
	_play_local_skill_vfx(vfx_name, _attack_direction * 94.0 + Vector2(0.0, -28.0), _attack_direction.angle(), Vector2.ONE * 0.88, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("crossbow_fire")
	var dmg := maxi(1, roundi(float(attack_damage) * dmg_mult))
	for angle in angles:
		_spawn_boss_projectile(_attack_direction.rotated(float(angle)), dmg, speed, max_range, pierce, 1.12, vfx_name)


func _execute_sniper_rail_shot(speed: float, max_range: float, dmg_mult: float, pierce: int) -> void:
	_play_local_skill_vfx("sniper_rail", _attack_direction * 154.0 + Vector2(0.0, -26.0), _attack_direction.angle(), Vector2.ONE * 1.05, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_shadow_shot")
	var dmg := maxi(1, roundi(float(attack_damage) * dmg_mult))
	_spawn_boss_projectile(_attack_direction, dmg, speed, max_range, pierce, 1.32, "sniper_rail")


func _execute_radial_projectile_nova(count: int, speed: float, max_range: float, dmg_mult: float, vfx_name: String) -> void:
	_play_local_skill_vfx(vfx_name, Vector2(0.0, -24.0), 0.0, Vector2.ONE * 1.12, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_volley")
	var dmg := maxi(1, roundi(float(attack_damage) * dmg_mult))
	for i in range(count):
		var ang := (TAU * float(i) / float(maxi(1, count))) + _aura_time * 0.4
		_spawn_boss_projectile(Vector2(cos(ang), sin(ang)), dmg, speed, max_range, 0, 1.08, vfx_name)


func _execute_ground_eruption(center: Vector2, vfx_name: String, radius: float, dmg_mult: float, extra_blasts: int) -> void:
	_target_telegraph.texture = _burst_telegraph_texture
	_target_telegraph.global_position = center
	_target_telegraph.scale = Vector2.ONE * 0.42
	_target_telegraph.modulate = _accent_color
	_target_telegraph.visible = true
	_skill_effect_time = 0.3
	_play_world_skill_vfx(vfx_name, center + Vector2(0.0, -24.0), 0.0, Vector2.ONE * 1.05, Color.WHITE)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_ground_impact")
	var blast_centers: Array[Vector2] = [center]
	for i in range(extra_blasts):
		var ang := _attack_direction.angle() + (0.95 if i % 2 == 0 else -0.95)
		var extra_pos := _clamp_world_position_to_room(center + Vector2(cos(ang), sin(ang)) * 124.0)
		blast_centers.append(extra_pos)
		_spawn_transient_vfx(vfx_name, extra_pos + Vector2(0.0, -20.0), Vector2.ONE * 0.86, Color.WHITE)
	if is_instance_valid(target):
		var dmg := maxi(1, roundi(float(attack_damage) * dmg_mult))
		for blast_pos in blast_centers:
			if target.global_position.distance_to(blast_pos) <= radius:
				target.take_damage(dmg)
				break


func _execute_self_nova(vfx_name: String, radius: float, dmg_mult: float) -> void:
	_play_local_skill_vfx(vfx_name, Vector2(0.0, -18.0), 0.0, Vector2.ONE * 1.24, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_ground_impact")
	if is_instance_valid(target) and target.global_position.distance_to(global_position) <= radius:
		target.take_damage(maxi(1, roundi(float(attack_damage) * dmg_mult)))


func _execute_summon_skill(archetypes: Array[StringName], vfx_name: String, play_local: bool = true) -> void:
	if play_local:
		_play_local_skill_vfx(vfx_name, Vector2(0.0, -22.0), 0.0, Vector2.ONE * 1.0, _accent_color)
	else:
		_play_world_skill_vfx(vfx_name, global_position + Vector2(0.0, -24.0), 0.0, Vector2.ONE * 1.05, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("echo")
	summon_minions_requested.emit(archetypes, global_position, _accent_color)


func _execute_evasive_vault(direction: Vector2, distance: float) -> void:
	var step_dir := direction.normalized() if direction.length_squared() > 0.01 else Vector2.UP
	var dest := _clamp_world_position_to_room(global_position + step_dir * distance)
	_spawn_transient_vfx("phantom_blink", global_position + Vector2(0.0, -24.0), Vector2.ONE * 0.78, _accent_color)
	global_position = dest
	if _audio_manager != null:
		_audio_manager.play_sfx("dash")


func _execute_arena_blink(vfx_name: String) -> void:
	_spawn_transient_vfx(vfx_name, global_position + Vector2(0.0, -24.0), Vector2.ONE * 0.95, _accent_color)
	var flank_sign := 1.0 if (_next_skill_index % 2 == 0) else -1.0
	var base := target.global_position if is_instance_valid(target) else global_position
	var blink_offset := (_attack_direction.orthogonal() * flank_sign * 210.0) - _attack_direction * 110.0
	global_position = _clamp_world_position_to_room(base + blink_offset)
	_play_local_skill_vfx(vfx_name, Vector2(0.0, -24.0), 0.0, Vector2.ONE * 0.95, _accent_color)
	if _audio_manager != null:
		_audio_manager.play_sfx("skill_phantom_vault")


func _resolve_boss_projectile_style(vfx_name: String = "") -> String:
	match boss_id:
		&"frost_matriarch":
			return "frost_shard"
		&"crypt_marksman":
			return "ember_bolt"
		&"bone_cantor":
			return "soul_wisp"
		&"iron_juggernaut":
			return "ember_bolt"
		&"plague_harvester":
			return "venom_dart"
		&"crimson_archon":
			return "crimson_orb"
		&"grave_hunter":
			return "shadow_bolt" if vfx_name == "sniper_rail" else "soul_wisp"
		&"chain_warden":
			return "ember_bolt"
		&"hollow_warden":
			return "crimson_orb"
		_:
			return "crimson_orb"


func _spawn_boss_projectile(
	direction: Vector2,
	dmg: int,
	speed: float,
	max_range: float,
	pierce: int,
	scale_mult: float,
	vfx_name: String = ""
) -> void:
	var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
	if pool == null:
		push_error("The projectile pool autoload is unavailable.")
		return
	var projectile := pool.spawn(
		get_parent(),
		direction,
		dmg,
		speed,
		max_range,
		"BossProjectile",
		&"player",
		pierce
	)
	if projectile != null:
		projectile.global_position = global_position + direction.normalized() * 40.0
		var style_id := _resolve_boss_projectile_style(vfx_name)
		if not style_id.is_empty() and projectile.has_method("set_projectile_style"):
			projectile.call("set_projectile_style", style_id, scale_mult, _accent_color)
		elif projectile.has_method("set_tinted_visuals"):
			projectile.call("set_tinted_visuals", _secondary_color, _accent_color, _accent_color, scale_mult)


static func _get_additive_vfx_material() -> CanvasItemMaterial:
	if _additive_vfx_material == null:
		_additive_vfx_material = CanvasItemMaterial.new()
		_additive_vfx_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive_vfx_material


func _ensure_bloom_overlay(host: AnimatedSprite2D) -> AnimatedSprite2D:
	var existing := host.get_node_or_null("BloomOverlay") as AnimatedSprite2D
	if existing != null:
		return existing
	var bloom := AnimatedSprite2D.new()
	bloom.name = "BloomOverlay"
	bloom.sprite_frames = _skill_vfx_frames
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.material = _get_additive_vfx_material()
	bloom.scale = Vector2.ONE * 1.14
	bloom.modulate = Color(1.0, 1.0, 1.0, 0.52)
	bloom.z_index = 1
	host.add_child(bloom)
	return bloom


func _spawn_transient_vfx(anim_name: String, world_pos: Vector2, vfx_scale: Vector2, tint: Color) -> void:
	if _skill_vfx_frames == null or not _skill_vfx_frames.has_animation(anim_name) or get_parent() == null:
		return
	var fx := AnimatedSprite2D.new()
	fx.name = "BossSkillBurstVfx"
	fx.sprite_frames = _skill_vfx_frames
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fx.scale = vfx_scale
	fx.modulate = tint
	fx.z_index = 3
	var bloom := _ensure_bloom_overlay(fx)
	get_parent().add_child(fx)
	fx.global_position = world_pos
	fx.animation_finished.connect(fx.queue_free)
	fx.play(anim_name)
	bloom.play(anim_name)


func _clamp_world_position_to_room(world_pos: Vector2) -> Vector2:
	var cursor: Node = get_parent()
	while cursor != null:
		if cursor.has_method("clamp_point_to_playable_area"):
			var room_node := cursor as Node2D
			var local_pt := room_node.to_local(world_pos)
			var clamped_local: Vector2 = cursor.call("clamp_point_to_playable_area", local_pt, 62.0)
			return room_node.to_global(clamped_local)
		cursor = cursor.get_parent()
	return world_pos


func _fire_rift_volley() -> void:
	if target == null or not is_instance_valid(target):
		return
	var vfx_scale := Vector2(1.05, 1.05) if is_final_boss else Vector2(0.78, 0.78)
	_play_local_skill_vfx("rift_volley", _attack_direction * 116.0 + Vector2(0.0, -34.0), _attack_direction.angle(), vfx_scale)
	var spread := (
		[-0.36, -0.18, 0.0, 0.18, 0.36]
		if (is_final_boss and _is_enraged)
		else [-0.22, 0.0, 0.22]
		if is_final_boss
		else [0.0]
	)
	for angle in spread:
		var pool := get_node_or_null("/root/ProjectilePool") as GameProjectilePool
		if pool == null:
			push_error("The projectile pool autoload is unavailable.")
			continue
		var projectile := pool.spawn(
			get_parent(),
			_attack_direction.rotated(angle),
			attack_damage,
			510.0 if is_final_boss else 470.0,
			680.0,
			"BossProjectile",
			&"player"
		)
		if projectile != null:
			projectile.global_position = global_position + _attack_direction * 46.0
			if is_final_boss and projectile.has_method("set_boss_rift_visuals"):
				projectile.call("set_boss_rift_visuals")
			elif projectile.has_method("set_projectile_style"):
				projectile.call("set_projectile_style", _resolve_boss_projectile_style("rift_volley"), 1.05, _accent_color)


func _fire_sigil_burst() -> void:
	_target_telegraph.texture = _burst_telegraph_texture
	_target_telegraph.global_position = _skill_target_position
	_target_telegraph.scale = Vector2.ONE * 0.42
	_target_telegraph.modulate = Color.WHITE
	_target_telegraph.visible = true
	_skill_effect_time = 0.3
	_play_world_skill_vfx("sigil_burst", _skill_target_position + Vector2(0.0, -34.0), 0.0, Vector2.ONE * 1.12)
	if is_instance_valid(target) and target.global_position.distance_to(_skill_target_position) <= SIGIL_BURST_RADIUS:
		target.take_damage(attack_damage)


func _fire_sanguine_sweep() -> void:
	_play_local_skill_vfx("sanguine_sweep", _attack_direction * 106.0 + Vector2(0.0, -30.0), _attack_direction.angle(), Vector2.ONE * (1.24 if is_final_boss else 0.96))
	if not is_instance_valid(target):
		return
	var offset := target.global_position - global_position
	if (
		offset.length() <= SWEEP_RANGE
		and offset.length_squared() > 0.01
		and absf(_attack_direction.angle_to(offset.normalized())) <= SWEEP_HALF_ANGLE
	):
		target.take_damage(attack_damage)


func _fire_abyssal_charge() -> void:
	_charge_time = ABYSSAL_CHARGE_DURATION
	_charge_hit_applied = false
	_play_local_skill_vfx("abyssal_charge", _attack_direction * 58.0 + Vector2(0.0, -28.0), _attack_direction.angle(), Vector2.ONE * 1.22)
	if _audio_manager != null:
		_audio_manager.play_sfx("dash")


func _fire_abyssal_judgment() -> void:
	var vfx_name := "enrage_nova" if _is_enraged else "sanguine_sweep"
	var dmg_mult := (FLASH_STRIKE_DAMAGE_MULT + 0.10) if _is_enraged else FLASH_STRIKE_DAMAGE_MULT
	_execute_flash_strike(vfx_name, true, dmg_mult)


func _play_local_skill_vfx(anim_name: String, local_offset: Vector2, rot: float, vfx_scale: Vector2, tint: Color = Color.WHITE) -> void:
	if not is_instance_valid(_skill_vfx_sprite) or _skill_vfx_sprite.sprite_frames == null:
		return
	if not _skill_vfx_sprite.sprite_frames.has_animation(anim_name):
		return
	_skill_vfx_sprite.position = local_offset
	_skill_vfx_sprite.rotation = rot
	_skill_vfx_sprite.scale = vfx_scale
	_skill_vfx_sprite.modulate = tint
	_skill_vfx_sprite.visible = true
	_skill_vfx_sprite.frame = 0
	_skill_vfx_sprite.play(anim_name)
	var bloom := _skill_vfx_sprite.get_node_or_null("BloomOverlay") as AnimatedSprite2D
	if bloom != null:
		bloom.frame = 0
		bloom.play(anim_name)


func _play_world_skill_vfx(anim_name: String, world_pos: Vector2, rot: float, vfx_scale: Vector2, tint: Color = Color.WHITE) -> void:
	if not is_instance_valid(_world_skill_vfx_sprite) or _world_skill_vfx_sprite.sprite_frames == null:
		return
	if not _world_skill_vfx_sprite.sprite_frames.has_animation(anim_name):
		return
	_world_skill_vfx_sprite.global_position = world_pos
	_world_skill_vfx_sprite.rotation = rot
	_world_skill_vfx_sprite.scale = vfx_scale
	_world_skill_vfx_sprite.modulate = tint
	_world_skill_vfx_sprite.visible = true
	_world_skill_vfx_sprite.frame = 0
	_world_skill_vfx_sprite.play(anim_name)
	var bloom := _world_skill_vfx_sprite.get_node_or_null("BloomOverlay") as AnimatedSprite2D
	if bloom != null:
		bloom.frame = 0
		bloom.play(anim_name)


func _hide_skill_telegraphs() -> void:
	if is_instance_valid(_telegraph_sprite):
		_telegraph_sprite.visible = false
	if is_instance_valid(_target_telegraph):
		_target_telegraph.visible = false
	if is_instance_valid(_sweep_telegraph):
		_sweep_telegraph.visible = false
	if is_instance_valid(_animated_telegraph):
		_animated_telegraph.visible = false


func _create_telegraph_texture(region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = BOSS_TELEGRAPH_ART
	texture.region = region
	return texture


func _update_art() -> void:
	if is_mini_boss:
		var folder := str(_mini_boss_config.get("folder", ""))
		var portrait := load("%s/portrait.png" % folder) as Texture2D
		if portrait != null:
			_art_sprite.texture = portrait
		else:
			_art_sprite.texture = PREVIOUS_SELF_ART
		var art_size := _art_sprite.texture.get_size()
		var target_height := 168.0
		if art_size.y > 0.0:
			_art_sprite.scale = Vector2.ONE * (target_height / art_size.y)
		if _animation_sprite != null:
			_animation_sprite.sprite_frames = _get_mini_boss_frames(boss_id, folder)
			_animation_sprite.scale = Vector2.ONE * (target_height / 192.0)
			_base_anim_offset = Vector2(0.0, -42.0)
			_animation_sprite.position = _base_anim_offset
			_art_sprite.visible = false
			_play_animation("idle")
		return

	_art_sprite.texture = FINAL_BOSS_ART if is_final_boss else PREVIOUS_SELF_ART
	var art_size := _art_sprite.texture.get_size()
	var target_height := 206.0 if is_final_boss else 148.0
	_art_sprite.scale = Vector2.ONE * target_height / art_size.y
	if _animation_sprite != null:
		if is_final_boss:
			if _final_boss_frames == null:
				_final_boss_frames = _build_hollow_warden_frames()
			_animation_sprite.sprite_frames = _final_boss_frames
			_animation_sprite.scale = Vector2.ONE * (target_height / 184.0)
			_base_anim_offset = Vector2(0.0, -56.0)
			_animation_sprite.position = _base_anim_offset
		else:
			if _previous_self_frames == null:
				_previous_self_frames = _build_previous_self_frames()
			_animation_sprite.sprite_frames = _previous_self_frames
			_animation_sprite.scale = Vector2.ONE * (target_height / 196.0)
			_base_anim_offset = Vector2(0.0, -20.0)
			_animation_sprite.position = _base_anim_offset
		_art_sprite.visible = false
		_play_animation("idle")


static func _get_mini_boss_frames(id: StringName, folder: String) -> SpriteFrames:
	if _mini_boss_frames_cache.has(id):
		return _mini_boss_frames_cache[id] as SpriteFrames
	var idle_tex := load("%s/idle_sheet.png" % folder) as Texture2D
	var walk_tex := load("%s/walk_sheet.png" % folder) as Texture2D
	var atk_tex := load("%s/attack_sheet.png" % folder) as Texture2D
	var hurt_tex := load("%s/hurt_sheet.png" % folder) as Texture2D
	var death_tex := load("%s/death_sheet.png" % folder) as Texture2D
	if idle_tex == null or walk_tex == null or atk_tex == null:
		push_error("Mini-boss animation sheets missing in %s" % folder)
		return _build_previous_self_frames()
	var specs := [
		{"name": "idle", "texture": idle_tex, "frames": 10, "w": MINI_BOSS_CELL_SIZE, "h": MINI_BOSS_CELL_SIZE, "fps": 10.5, "loop": true},
		{"name": "walk", "texture": walk_tex, "frames": 10, "w": MINI_BOSS_CELL_SIZE, "h": MINI_BOSS_CELL_SIZE, "fps": 12.5, "loop": true},
		{"name": "attack", "texture": atk_tex, "frames": 12, "w": MINI_BOSS_CELL_SIZE, "h": MINI_BOSS_CELL_SIZE, "fps": 16.0, "loop": false},
	]
	if hurt_tex != null:
		specs.append({"name": "hurt", "texture": hurt_tex, "frames": 6, "w": MINI_BOSS_CELL_SIZE, "h": MINI_BOSS_CELL_SIZE, "fps": 14.0, "loop": false})
	if death_tex != null:
		specs.append({"name": "death", "texture": death_tex, "frames": 10, "w": MINI_BOSS_CELL_SIZE, "h": MINI_BOSS_CELL_SIZE, "fps": 11.5, "loop": false})
	var built := _build_strip_frames(specs)
	_mini_boss_frames_cache[id] = built
	return built


static func _build_hollow_warden_frames() -> SpriteFrames:
	return _build_strip_frames([
		{"name": "idle", "texture": HOLLOW_WARDEN_IDLE, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 7.0, "loop": true},
		{"name": "walk", "texture": HOLLOW_WARDEN_WALK, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 9.0, "loop": true},
		{"name": "attack", "texture": HOLLOW_WARDEN_SANGUINE_SWEEP, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 11.0, "loop": false},
		{"name": "rift_volley", "texture": HOLLOW_WARDEN_RIFT_VOLLEY, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 11.0, "loop": false},
		{"name": "sigil_burst", "texture": HOLLOW_WARDEN_SIGIL_BURST, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 10.0, "loop": false},
		{"name": "sanguine_sweep", "texture": HOLLOW_WARDEN_SANGUINE_SWEEP, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 11.0, "loop": false},
		{"name": "abyssal_charge", "texture": HOLLOW_WARDEN_ABYSSAL_CHARGE, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 13.0, "loop": false},
		{"name": "hurt", "texture": HOLLOW_WARDEN_HURT, "frames": 6, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 14.0, "loop": false},
		{"name": "death", "texture": HOLLOW_WARDEN_DEATH, "frames": 8, "w": HOLLOW_WARDEN_CELL_SIZE, "h": HOLLOW_WARDEN_CELL_SIZE, "fps": 9.0, "loop": false},
	])


static func _build_strip_frames(specs: Array) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	for spec in specs:
		var anim_name := str(spec["name"])
		var tex := spec["texture"] as Texture2D
		var count := int(spec["frames"])
		var fw := float(spec["w"])
		var fh := float(spec["h"])
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(spec["fps"]))
		frames.set_animation_loop(anim_name, bool(spec["loop"]))
		for i in range(count):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = tex
			atlas_frame.region = Rect2(float(i) * fw, 0.0, fw, fh)
			frames.add_frame(anim_name, atlas_frame)
	return frames


static func _build_previous_self_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for animation_name in BOSS_ANIMATION_LAYOUT:
		var layout: Dictionary = BOSS_ANIMATION_LAYOUT[animation_name]
		var centers: Array = layout["centers"]
		var row_y := float(layout["y"])
		var row_height := float(layout["height"])
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, float(layout["speed"]))
		frames.set_animation_loop(animation_name, animation_name != "attack")
		for center_x in centers:
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = PREVIOUS_SELF_ANIMATIONS
			atlas_frame.region = Rect2(
				float(center_x) - BOSS_FRAME_WIDTH * 0.5,
				row_y,
				BOSS_FRAME_WIDTH,
				row_height
			)
			frames.add_frame(animation_name, atlas_frame)
	return frames


func _play_animation(animation_name: String) -> void:
	if _animation_sprite == null or _animation_sprite.sprite_frames == null:
		return
	if not _animation_sprite.sprite_frames.has_animation(animation_name):
		animation_name = "idle"
	if _animation_sprite.animation != animation_name or not _animation_sprite.is_playing():
		_animation_sprite.play(animation_name)
	_animation_sprite.speed_scale = (
		clampf(velocity.length() / maxf(movement_speed, 1.0), 0.7, 1.35)
		if animation_name == "walk"
		else (1.55 if _active_skill_is_flash_strike and is_attack_telegraphed() else (1.15 if _is_enraged else 1.0))
	)
	_animation_sprite.flip_h = _facing.x < -0.15
	_animation_sprite.modulate = (
		Color("fff0d4")
		if _hit_flash > 0.0
		else (Color("ffe0e6") if _is_enraged else Color.WHITE)
	)


func _draw() -> void:
	if _is_dying:
		return
	var ring_radius := 88.0 if is_final_boss else 70.0
	var name_y := -136.0 if is_final_boss else -112.0
	var skill_y := -152.0 if is_final_boss else -128.0
	var font := ThemeDB.fallback_font

	if _flash_afterglow_time > 0.0:
		var glow_alpha := clampf(_flash_afterglow_time / FLASH_AFTERGLOW_DURATION, 0.0, 1.0)
		var local_origin := to_local(_flash_origin_pos) + Vector2(0.0, -24.0)
		var local_impact := to_local(_flash_impact_pos)
		draw_line(local_origin, local_impact, Color(1.0, 0.96, 0.78, glow_alpha * 0.92), 6.0 * glow_alpha + 1.5, true)
		var wave_radius := FLASH_STRIKE_RADIUS * (1.0 + (1.0 - glow_alpha) * 0.34)
		draw_arc(local_impact, wave_radius, 0.0, TAU, 52, Color(_accent_color.r, _accent_color.g, _accent_color.b, glow_alpha * 0.88), 5.0 * glow_alpha + 1.0, true)
		draw_arc(local_impact, FLASH_STRIKE_RADIUS, 0.0, TAU, 48, Color(1.0, 0.95, 0.72, glow_alpha * 0.75), 3.0, true)

	if is_attack_telegraphed():
		var progress := 1.0 - _windup_time / maxf(_windup_duration, 0.01)
		var in_dodge_snap := _active_skill_is_flash_strike and (_flash_strike_locked or _windup_time <= FLASH_STRIKE_LOCK_WINDOW)
		var telegraph_color := (
			Color(1.0, 0.96, 0.62, 0.95)
			if in_dodge_snap
			else (Color(1.0, 0.35, 0.50, 0.55 + progress * 0.45) if _is_enraged else Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.48 + progress * 0.48))
		)
		draw_arc(Vector2(0.0, -14.0 if is_final_boss else -8.0), ring_radius + progress * 16.0, 0.0, TAU, 44, telegraph_color, 5.5 if _active_skill_is_flash_strike else 4.5, true)
		if _active_skill_is_flash_strike:
			var local_target := to_local(_skill_target_position)
			var lock_fill := Color(1.0, 0.92, 0.52, 0.28) if in_dodge_snap else Color(1.0, 0.16, 0.26, 0.16 + progress * 0.12)
			var lock_ring := Color(1.0, 0.98, 0.76, 0.98) if in_dodge_snap else Color(1.0, 0.30, 0.38, 0.88)
			draw_line(Vector2(0.0, -24.0), local_target, lock_ring, 4.0 if in_dodge_snap else 2.2, true)
			draw_circle(local_target, FLASH_STRIKE_RADIUS, lock_fill)
			draw_arc(local_target, FLASH_STRIKE_RADIUS, 0.0, TAU, 56, lock_ring, 4.5 if in_dodge_snap else 3.0, true)
			var timing_radius := lerpf(FLASH_STRIKE_RADIUS * 1.95, FLASH_STRIKE_RADIUS, clampf(progress, 0.0, 1.0))
			draw_arc(local_target, timing_radius, 0.0, TAU, 48, Color(1.0, 0.96, 0.72, 0.92) if in_dodge_snap else Color(1.0, 0.78, 0.36, 0.82), 3.2, true)
			var prompt_text := "DODGE NOW!" if in_dodge_snap else "FLASH LOCK  [DASH]"
			var prompt_color := Color(1.0, 0.98, 0.74, 1.0) if in_dodge_snap else Color(1.0, 0.74, 0.46, 0.95)
			draw_string(font, local_target + Vector2(-96.0, -FLASH_STRIKE_RADIUS - 12.0), prompt_text, HORIZONTAL_ALIGNMENT_CENTER, 192.0, 13 if in_dodge_snap else 11, prompt_color)

	var title := "%s  [ENRAGED]" % boss_name if _is_enraged else boss_name
	draw_string(font, Vector2(-124.0, name_y), title, HORIZONTAL_ALIGNMENT_CENTER, 248.0, 11, Color("ff8fa2") if _is_enraged else _secondary_color)
	if is_attack_telegraphed():
		var display_skill: String = _active_skill_name if not _active_skill_name.is_empty() else str(BOSS_SKILL_NAMES[_active_skill_index % BOSS_SKILL_NAMES.size()])
		if _active_skill_is_flash_strike:
			display_skill = "%s  [DASH!]" % display_skill
		draw_string(
			font,
			Vector2(-126.0, skill_y),
			display_skill,
			HORIZONTAL_ALIGNMENT_CENTER,
			252.0,
			11,
			Color(1.0, 0.96, 0.64, 1.0) if _active_skill_is_flash_strike else _accent_color.lightened(0.25)
		)
