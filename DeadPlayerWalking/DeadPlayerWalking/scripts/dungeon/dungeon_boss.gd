extends CharacterBody2D
class_name DungeonBoss

signal health_changed(boss_name: String, current: int, maximum: int)
signal defeated(boss_id: StringName)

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

const TELEGRAPH_BEAM_REGION := Rect2(780.0, 174.0, 710.0, 170.0)
const TELEGRAPH_CIRCLE_REGION := Rect2(140.0, 0.0, 520.0, 510.0)
const TELEGRAPH_FAN_REGION := Rect2(80.0, 520.0, 680.0, 480.0)
const TELEGRAPH_BURST_REGION := Rect2(970.0, 520.0, 420.0, 480.0)
const BOSS_SKILL_IDS: Array[StringName] = [&"rift_volley", &"sigil_burst", &"sanguine_sweep", &"abyssal_charge"]
const BOSS_SKILL_NAMES := ["RIFT VOLLEY", "SIGIL BURST", "SANGUINE SWEEP", "ABYSSAL CHARGE"]
const SWEEP_RANGE := 370.0
const SWEEP_HALF_ANGLE := 0.92
const SIGIL_BURST_RADIUS := 108.0
const ABYSSAL_CHARGE_SPEED := 760.0
const ABYSSAL_CHARGE_DURATION := 0.30
const ABYSSAL_CHARGE_CLEAVE_RADIUS := 138.0
const FINAL_BOSS_MAX_HEALTH := 2400
const FINAL_BOSS_ATTACK_DAMAGE := 42
const MID_BOSS_BASE_HEALTH := 550
const MID_BOSS_HEALTH_PER_FLOOR := 100
const MID_BOSS_BASE_DAMAGE := 16
const MID_BOSS_DAMAGE_PER_FLOOR := 3
const BOSS_BASE_SPEED := 118.0
const BOSS_SPEED_PER_FLOOR := 5.0
const HOLLOW_WARDEN_CELL_SIZE := 256.0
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
static var _aura_vfx_frames: SpriteFrames
static var _skill_vfx_frames: SpriteFrames

var target: RunnerController
var boss_id: StringName = &"previous_self"
var boss_name := "THE PREVIOUS SELF"
var is_final_boss := false
var max_health := 220
var health := 220
var attack_damage := 12
var movement_speed := 92.0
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
var _art_sprite: Sprite2D
var _aura_sprite: Sprite2D
var _aura_vfx_sprite: AnimatedSprite2D
var _telegraph_sprite: Sprite2D
var _animation_sprite: AnimatedSprite2D
var _skill_vfx_sprite: AnimatedSprite2D
var _world_skill_vfx_sprite: AnimatedSprite2D
var _target_telegraph: Sprite2D
var _sweep_telegraph: Sprite2D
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
		])
	if _aura_vfx_sprite != null:
		_aura_vfx_sprite.sprite_frames = _aura_vfx_frames
		_aura_vfx_sprite.position = Vector2(0.0, 26.0)
		_aura_vfx_sprite.scale = Vector2(0.56, 0.34)
		_aura_vfx_sprite.modulate = Color(1.0, 0.92, 0.96, 0.78)
		_aura_vfx_sprite.play("aura")
	if _skill_vfx_sprite != null:
		_skill_vfx_sprite.sprite_frames = _skill_vfx_frames
		_skill_vfx_sprite.visible = false
		_skill_vfx_sprite.animation_finished.connect(func() -> void: _skill_vfx_sprite.visible = false)
	if _world_skill_vfx_sprite != null:
		_world_skill_vfx_sprite.sprite_frames = _skill_vfx_frames
		_world_skill_vfx_sprite.visible = false
		_world_skill_vfx_sprite.animation_finished.connect(func() -> void: _world_skill_vfx_sprite.visible = false)


func configure(
	player: RunnerController,
	_source_snapshot: Dictionary = {},
	final_boss: bool = false,
	floor_number: int = 10
) -> void:
	if player == null:
		push_error("A dungeon boss cannot be configured without the current player.")
		return
	target = player
	is_final_boss = final_boss
	boss_id = &"hollow_warden" if is_final_boss else &"previous_self"
	boss_name = "THE HOLLOW WARDEN" if is_final_boss else "THE PREVIOUS SELF"
	var floor_steps := maxi(0, floor_number - 1)
	if is_final_boss:
		max_health = FINAL_BOSS_MAX_HEALTH
		attack_damage = FINAL_BOSS_ATTACK_DAMAGE
		movement_speed = 160.0
	else:
		max_health = maxi(1, MID_BOSS_BASE_HEALTH + floor_steps * MID_BOSS_HEALTH_PER_FLOOR)
		attack_damage = maxi(1, MID_BOSS_BASE_DAMAGE + floor_steps * MID_BOSS_DAMAGE_PER_FLOOR)
		movement_speed = minf(BOSS_BASE_SPEED + float(floor_steps) * BOSS_SPEED_PER_FLOOR, 140.0)
	health = max_health
	_is_dying = false
	_is_enraged = false
	_windup_time = 0.0
	_attack_cooldown = 0.85 if is_final_boss else 1.0
	_skill_effect_time = 0.0
	_hurt_anim_time = 0.0
	_charge_time = 0.0
	_charge_hit_applied = false
	_next_skill_index = 0
	collision_layer = 2
	var body_shape := ($CollisionShape2D as CollisionShape2D).shape as CircleShape2D
	if body_shape != null:
		body_shape.radius = 46.0 if is_final_boss else 36.0
	_hide_skill_telegraphs()
	if is_instance_valid(_skill_vfx_sprite):
		_skill_vfx_sprite.visible = false
	if is_instance_valid(_world_skill_vfx_sprite):
		_world_skill_vfx_sprite.visible = false
	if is_instance_valid(_aura_vfx_sprite):
		_aura_vfx_sprite.visible = true
		_aura_vfx_sprite.modulate = Color(1.0, 0.92, 0.96, 0.82)
		_aura_vfx_sprite.speed_scale = 1.0
		_aura_vfx_sprite.scale = Vector2(0.96, 0.56) if is_final_boss else Vector2(0.68, 0.40)
	if is_instance_valid(_art_sprite):
		_update_art()
	health_changed.emit(boss_name, health, max_health)
	queue_redraw()


func start_encounter() -> void:
	_is_active = true
	set_physics_process(true)


func is_attack_telegraphed() -> bool:
	return _windup_time > 0.0


func begin_attack_telegraph(skill_id: StringName = &"") -> void:
	var skill_pool_size := BOSS_SKILL_IDS.size() if is_final_boss else 3
	if skill_id == &"":
		_active_skill_index = _next_skill_index % skill_pool_size
		_next_skill_index = (_active_skill_index + 1) % skill_pool_size
	else:
		_active_skill_index = BOSS_SKILL_IDS.find(skill_id)
		if _active_skill_index < 0:
			push_error("Unknown boss skill requested: %s" % skill_id)
			return
		_next_skill_index = (_active_skill_index + 1) % skill_pool_size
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
	_skill_target_position = target.global_position if is_instance_valid(target) else global_position
	var target_offset := _skill_target_position - global_position
	_attack_distance = minf(target_offset.length(), 640.0)
	_attack_direction = target_offset.normalized() if target_offset.length_squared() > 0.01 else _facing
	_facing = _attack_direction
	_play_skill_cast_animation(_active_skill_index)
	_audio_manager.play_sfx("boss_attack")
	_update_attack_telegraph()
	queue_redraw()


func _play_skill_cast_animation(skill_index: int) -> void:
	var anim_name := "attack"
	if is_final_boss and _animation_sprite != null and _animation_sprite.sprite_frames != null:
		var candidate := str(BOSS_SKILL_IDS[skill_index])
		if _animation_sprite.sprite_frames.has_animation(candidate):
			anim_name = candidate
	_play_animation(anim_name)


func take_damage(amount: int) -> void:
	if not _is_active or _is_dying or health <= 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	_hit_flash = 0.16
	health_changed.emit(boss_name, health, max_health)

	# Trigger Phase 2 Enrage at 50% HP on the Final Boss
	if is_final_boss and not _is_enraged and health > 0 and health * 2 <= max_health:
		_trigger_phase_enrage()

	if health > 0 and _windup_time <= 0.0 and _charge_time <= 0.0:
		if _animation_sprite != null and _animation_sprite.sprite_frames != null and _animation_sprite.sprite_frames.has_animation("hurt"):
			_hurt_anim_time = 0.24
			_play_animation("hurt")

	queue_redraw()
	if health == 0:
		_is_active = false
		_is_dying = true
		_windup_time = 0.0
		_charge_time = 0.0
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
	var base_aura_scale := (0.20 if _is_enraged else 0.165) if is_final_boss else (0.135 if _is_enraged else 0.115)
	_aura_sprite.modulate.a = (0.48 if _is_enraged else 0.30) + aura_pulse * 0.18
	_aura_sprite.scale = Vector2.ONE * (base_aura_scale + aura_pulse * 0.018)
	if _skill_effect_time > 0.0:
		_skill_effect_time = maxf(0.0, _skill_effect_time - delta)
		_target_telegraph.modulate.a = _skill_effect_time / 0.3
		if _skill_effect_time <= 0.0 and _windup_time <= 0.0:
			_target_telegraph.visible = false
	if target == null or not is_instance_valid(target) or not target.is_alive:
		velocity = Vector2.ZERO
		move_and_slide()
		_hide_skill_telegraphs()
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_hurt_anim_time = maxf(0.0, _hurt_anim_time - delta)
	_art_sprite.modulate = Color("fff0d4") if _hit_flash > 0.0 else Color.WHITE

	# Active Abyssal Charge dash execution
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
	velocity = offset.normalized() * effective_speed if (distance > 210.0 and _windup_time <= 0.0) else Vector2.ZERO
	move_and_slide()
	if _windup_time <= 0.0 and _hurt_anim_time <= 0.0:
		_play_animation("walk" if velocity.length_squared() > 0.0 else "idle")
	elif _animation_sprite != null:
		_animation_sprite.modulate = Color("fff0d4") if _hit_flash > 0.0 else (Color("ffe0e6") if _is_enraged else Color.WHITE)

	if _attack_cooldown <= 0.0 and _windup_time <= 0.0 and distance <= 680.0:
		begin_attack_telegraph()
	if _windup_time > 0.0:
		_update_attack_telegraph()
		_windup_time = maxf(0.0, _windup_time - delta)
		if _windup_time <= 0.0:
			_fire_attack()
			_attack_cooldown = (0.94 if _is_enraged else 1.28) if is_final_boss else 1.65
	queue_redraw()


func _update_attack_telegraph() -> void:
	if _windup_time <= 0.0 or target == null or not is_instance_valid(target):
		_hide_skill_telegraphs()
		return
	var progress := 1.0 - _windup_time / _windup_duration
	var pulse := (sin(_aura_time * 18.0) + 1.0) * 0.5
	_telegraph_sprite.visible = _active_skill_index == 0 or _active_skill_index == 3
	_target_telegraph.visible = _active_skill_index == 1
	_sweep_telegraph.visible = _active_skill_index == 2
	match _active_skill_index:
		0:
			_target_telegraph.texture = _circle_telegraph_texture
			_telegraph_sprite.position = _attack_direction * _attack_distance * 0.5
			_telegraph_sprite.rotation = _attack_direction.angle()
			_telegraph_sprite.scale.x = maxf(_attack_distance, 80.0) / TELEGRAPH_BEAM_REGION.size.x
			_telegraph_sprite.scale.y = 0.38 + progress * 0.16 + pulse * 0.08
			_telegraph_sprite.modulate = Color(1.0, 0.85, 0.90, 0.62 + progress * 0.28 + pulse * 0.1)
		1:
			_target_telegraph.texture = _circle_telegraph_texture
			_target_telegraph.global_position = _skill_target_position
			_target_telegraph.scale = Vector2.ONE * (0.3 + progress * 0.06 + pulse * 0.02)
			_target_telegraph.modulate = Color(1.0, 0.28, 0.34, 0.65 + progress * 0.3 + pulse * 0.05)
		2:
			_sweep_telegraph.position = _attack_direction * SWEEP_RANGE * 0.5
			_sweep_telegraph.rotation = _attack_direction.angle() + PI * 0.5
			_sweep_telegraph.scale = Vector2.ONE * (0.63 + progress * 0.04)
			_sweep_telegraph.modulate = Color(1.0, 0.24, 0.32, 0.62 + progress * 0.3 + pulse * 0.08)
		3:
			var charge_dist := clampf(_attack_distance, 180.0, 320.0)
			_telegraph_sprite.position = _attack_direction * charge_dist * 0.5
			_telegraph_sprite.rotation = _attack_direction.angle()
			_telegraph_sprite.scale.x = charge_dist / TELEGRAPH_BEAM_REGION.size.x
			_telegraph_sprite.scale.y = 0.52 + progress * 0.18 + pulse * 0.08
			_telegraph_sprite.modulate = Color(1.0, 0.26, 0.42, 0.66 + progress * 0.26 + pulse * 0.08)


func _fire_attack() -> void:
	match _active_skill_index:
		0:
			_telegraph_sprite.visible = false
			_fire_rift_volley()
		1:
			_telegraph_sprite.visible = false
			_sweep_telegraph.visible = false
			_fire_sigil_burst()
		2:
			_telegraph_sprite.visible = false
			_target_telegraph.visible = false
			_sweep_telegraph.visible = false
			_fire_sanguine_sweep()
		3:
			_telegraph_sprite.visible = false
			_target_telegraph.visible = false
			_sweep_telegraph.visible = false
			_fire_abyssal_charge()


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


func _play_local_skill_vfx(anim_name: String, local_offset: Vector2, rot: float, vfx_scale: Vector2) -> void:
	if not is_instance_valid(_skill_vfx_sprite) or _skill_vfx_sprite.sprite_frames == null:
		return
	if not _skill_vfx_sprite.sprite_frames.has_animation(anim_name):
		return
	_skill_vfx_sprite.position = local_offset
	_skill_vfx_sprite.rotation = rot
	_skill_vfx_sprite.scale = vfx_scale
	_skill_vfx_sprite.visible = true
	_skill_vfx_sprite.frame = 0
	_skill_vfx_sprite.play(anim_name)


func _play_world_skill_vfx(anim_name: String, world_pos: Vector2, rot: float, vfx_scale: Vector2) -> void:
	if not is_instance_valid(_world_skill_vfx_sprite) or _world_skill_vfx_sprite.sprite_frames == null:
		return
	if not _world_skill_vfx_sprite.sprite_frames.has_animation(anim_name):
		return
	_world_skill_vfx_sprite.global_position = world_pos
	_world_skill_vfx_sprite.rotation = rot
	_world_skill_vfx_sprite.scale = vfx_scale
	_world_skill_vfx_sprite.visible = true
	_world_skill_vfx_sprite.frame = 0
	_world_skill_vfx_sprite.play(anim_name)


func _hide_skill_telegraphs() -> void:
	if is_instance_valid(_telegraph_sprite):
		_telegraph_sprite.visible = false
	if is_instance_valid(_target_telegraph):
		_target_telegraph.visible = false
	if is_instance_valid(_sweep_telegraph):
		_sweep_telegraph.visible = false


func _create_telegraph_texture(region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = BOSS_TELEGRAPH_ART
	texture.region = region
	return texture


func _update_art() -> void:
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
			_animation_sprite.position = Vector2(0.0, -56.0)
		else:
			if _previous_self_frames == null:
				_previous_self_frames = _build_previous_self_frames()
			_animation_sprite.sprite_frames = _previous_self_frames
			_animation_sprite.scale = Vector2.ONE * (target_height / 196.0)
			_animation_sprite.position = Vector2(0.0, -20.0)
		_art_sprite.visible = false
		_play_animation("idle")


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
		else (1.15 if _is_enraged else 1.0)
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
	var ring_radius := 88.0 if is_final_boss else 68.0
	var name_y := -136.0 if is_final_boss else -94.0
	var skill_y := -152.0 if is_final_boss else -110.0
	if is_attack_telegraphed():
		var progress := 1.0 - _windup_time / _windup_duration
		var telegraph_color := Color(1.0, 0.35, 0.50, 0.55 + progress * 0.45) if _is_enraged else Color(1.0, 0.75, 0.38, 0.45 + progress * 0.5)
		draw_arc(Vector2(0.0, -14.0 if is_final_boss else 0.0), ring_radius + progress * 16.0, 0.0, TAU, 44, telegraph_color, 4.5, true)
	var font := ThemeDB.fallback_font
	var title := "%s  [ENRAGED]" % boss_name if _is_enraged else boss_name
	draw_string(font, Vector2(-116.0, name_y), title, HORIZONTAL_ALIGNMENT_CENTER, 232.0, 11, Color("ff8fa2") if _is_enraged else Color("f5d9e8"))
	if is_attack_telegraphed():
		draw_string(
			font,
			Vector2(-120.0, skill_y),
			BOSS_SKILL_NAMES[_active_skill_index],
			HORIZONTAL_ALIGNMENT_CENTER,
			240.0,
			11,
			Color("ff8996")
		)
