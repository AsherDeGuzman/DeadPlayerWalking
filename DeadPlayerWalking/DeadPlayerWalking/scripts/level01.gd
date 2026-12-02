extends Node2D
class_name Level01Controller

signal choice_requested(choice_kind: String)
signal level_finished(completed: bool, record: Dictionary)
signal pause_requested
signal floor_cleared(floor_number: int)
signal potion_collected(stack_count: int)
signal scrap_collected(amount: int)
signal soul_collected(amount: int)
signal first_kill_soul_claimed
signal echo_revival_observed(echo_node: FacilityEnemy, grave_node: Node2D, record: Dictionary)

@export var player_scene: PackedScene
@export var enemy_scene: PackedScene
@export var previous_self_scene: PackedScene
@export var room_scene: PackedScene
@export var boss_scene: PackedScene

const FLOOR_DEFINITIONS := [
	preload("res://resources/dungeon/floor_01.tres"),
	preload("res://resources/dungeon/floor_02.tres"),
	preload("res://resources/dungeon/floor_03.tres"),
	preload("res://resources/dungeon/floor_04.tres"),
	preload("res://resources/dungeon/floor_05.tres"),
	preload("res://resources/dungeon/floor_06.tres"),
	preload("res://resources/dungeon/floor_07.tres"),
	preload("res://resources/dungeon/floor_08.tres"),
	preload("res://resources/dungeon/floor_09.tres"),
	preload("res://resources/dungeon/floor_10.tres"),
]

var run_stats: Dictionary = {}
var saved_echoes: Array[Dictionary] = []
var run_number: int = 1
var points_total: int = 0
var souls_total: int = 0
var guarantee_first_kill_soul: bool = false
var difficulty_id: String = DifficultyCatalog.DEFAULT_DIFFICULTY

var _player: RunnerController
var _hud: CanvasLayer
var _audio_manager: GameAudioManager
var _touch_controls: TouchControls
var _room_container: Node2D
var _current_room: DungeonRoom
var _previous_room: DungeonRoom
var _preview_room: DungeonRoom
var _floor_index := 0
var _room_index := 0
var _transition_pending := false
var _run_over := false
var _completed_floor_rewards: Dictionary = {}
var _last_known_player_health := -1
var _echo_revival_pending_in_room := false
var _echo_revival_token := 0
var _forge_unlocked := true
var _victory_finale_playing := false


func _process(_delta: float) -> void:
	if _current_room != null and _current_room.is_exit_unlocked():
		_update_cleared_room_guidance()
		if (
			_current_room.is_player_at_exit(_player)
			and not (_player != null and _player.has_method("is_exit_transition_blocked") and bool(_player.call("is_exit_transition_blocked")))
		):
			_on_room_exit_entered()


func _ready() -> void:
	set_process(false)
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_player = $Player as RunnerController
	_hud = $HUD as CanvasLayer
	_hud.visible = false
	_room_container = $Rooms as Node2D
	_preview_room = $Rooms/DungeonRoom as DungeonRoom
	if room_scene == null or enemy_scene == null:
		push_error("The dungeon scene requires room and enemy scenes.")
		return

	if run_stats.is_empty():
		run_stats = {"max_health": 100, "attack_damage": 10, "move_speed": 200.0}

	_touch_controls = _hud.call("get_touch_controls") as TouchControls
	_player.configure(run_stats, _touch_controls)
	_player.set_controls_enabled(false)
	_last_known_player_health = _player.health
	_player.health_changed.connect(func(current: int, maximum: int) -> void:
		_hud.call("set_health", current, maximum)
		_on_player_health_changed(current)
	)
	_player.potion_count_changed.connect(_hud.set_potion_count)
	_player.attack_performed.connect(func() -> void:
		var effect_name := "crossbow_fire" if _player.is_ranged_class() else "attack"
		_audio_manager.play_sfx(effect_name)
	)
	_player.dodge_started.connect(_audio_manager.play_sfx.bind("dash"))
	_player.player_died.connect(_on_player_died)
	_player.weapon_changed.connect(_hud.set_weapon)
	_player.skill_state_changed.connect(_hud.set_skill_state)
	if _player.has_signal("combat_status_changed") and _hud.has_method("set_combat_status"):
		_player.combat_status_changed.connect(_hud.set_combat_status)
	if _player.has_signal("block_state_changed") and _hud.has_method("set_block_state"):
		_player.block_state_changed.connect(_hud.set_block_state)
	if _player.has_signal("resource_changed") and _hud.has_method("set_class_resource"):
		_player.resource_changed.connect(_hud.set_class_resource)
	if _player.has_signal("resource_insufficient") and _hud.has_method("flash_insufficient_resource"):
		_player.resource_insufficient.connect(_hud.flash_insufficient_resource)
	if _player.has_signal("skill_cast_state_changed") and _hud.has_method("set_skill_cast_state"):
		_player.skill_cast_state_changed.connect(_hud.set_skill_cast_state)
	_player.position = Vector2(640.0, 610.0)
	_hud.call("set_health", _player.health, _player.max_health)
	if _hud.has_method("set_class_resource") and _player.has_method("get_class_resource"):
		_hud.call("set_class_resource", _player.get_class_resource(), _player.get_max_class_resource(), _player.get_class_resource_name(), _player.get_class_resource_color())
	_hud.call("set_potion_count", _player.potion_count)
	_hud.call("set_weapon", _player.get_current_weapon_name(), _player.get_current_weapon_id())
	_hud.call("set_skill_state", _player.get_current_weapon_id(), _player.get_skill_cooldowns())
	_hud.call("set_points", points_total)

	if _touch_controls != null:
		_touch_controls.attack_pressed.connect(_player.request_attack)
		if _touch_controls.has_signal("attack_held_changed") and _player.has_method("set_touch_attack_held"):
			_touch_controls.attack_held_changed.connect(_player.set_touch_attack_held)
		if _touch_controls.has_signal("block_held_changed") and _player.has_method("set_touch_block_held"):
			_touch_controls.block_held_changed.connect(_player.set_touch_block_held)
		_touch_controls.dodge_pressed.connect(_player.request_dodge)
		_touch_controls.interact_pressed.connect(_try_interact)
		_touch_controls.target_tapped.connect(_on_target_tapped)
		_hud.pause_pressed.connect(func() -> void: pause_requested.emit())
		if _hud.has_signal("skill_pressed"):
			_hud.skill_pressed.connect(_player.activate_skill)


func begin_run(
	stats: Dictionary,
	echoes: Array[Dictionary],
	new_run_number: int,
	starting_points: int,
	starting_souls: int = 0,
	guarantee_first_soul: bool = false,
	forge_is_unlocked: bool = true,
	run_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> void:
	run_stats = stats.duplicate(true)
	saved_echoes = echoes.duplicate(true)
	run_number = new_run_number
	points_total = starting_points
	souls_total = starting_souls
	guarantee_first_kill_soul = guarantee_first_soul
	_forge_unlocked = forge_is_unlocked
	difficulty_id = DifficultyCatalog.normalize_difficulty(run_difficulty)
	_floor_index = 0
	_room_index = 0
	_transition_pending = false
	_run_over = false
	_victory_finale_playing = false
	_echo_revival_token += 1
	_completed_floor_rewards.clear()
	_player.configure(run_stats, _touch_controls)
	_player.position = Vector2(640.0, 610.0)
	_player.velocity = Vector2.ZERO
	_hud.visible = true
	_last_known_player_health = _player.health
	_hud.call("set_health", _player.health, _player.max_health)
	_hud.call("set_weapon", _player.get_current_weapon_name(), _player.get_current_weapon_id())
	_hud.call("set_points", points_total)
	if _hud.has_method("set_souls"):
		_hud.call("set_souls", souls_total)
	if _hud.has_method("set_forge_unlocked"):
		_hud.call("set_forge_unlocked", _forge_unlocked)
	if _hud.has_method("set_difficulty"):
		_hud.call("set_difficulty", difficulty_id)
	if _hud.has_method("hide_guidance_indicator"):
		_hud.call("hide_guidance_indicator")
	if _hud.has_method("set_class_loadout"):
		var eq_raw: Variant = run_stats.get("equipped_skills", ["", "", ""])
		var eq_arr: Array[String] = ["", "", ""]
		if typeof(eq_raw) == TYPE_ARRAY:
			for i in range(mini(3, (eq_raw as Array).size())):
				eq_arr[i] = str((eq_raw as Array)[i])
		_hud.call("set_class_loadout", str(run_stats.get("player_class", "swordsman")), eq_arr, run_stats.get("skill_levels", {}))
	elif _hud.has_method("set_skill_unlocks"):
		_hud.call("set_skill_unlocks", run_stats.get("skill_upgrades", {}))
	if _hud.has_method("set_block_state") and _player.has_method("get_block_stamina"):
		_hud.call("set_block_state", _player.is_blocking(), _player.get_block_stamina(), _player.get_block_max_stamina(), _player.is_guard_broken())
	if _hud.has_method("set_class_resource") and _player.has_method("get_class_resource"):
		_hud.call("set_class_resource", _player.get_class_resource(), _player.get_max_class_resource(), _player.get_class_resource_name(), _player.get_class_resource_color())
	if _hud.has_method("set_skill_cast_state"):
		_hud.call("set_skill_cast_state", &"", 0.0, 0.0, "")
	_load_current_room()
	_trigger_room_echo_revival_notice_if_any(0.42)


func end_run() -> void:
	_run_over = true
	_echo_revival_token += 1
	set_process(false)
	_hud.visible = false
	if _hud.has_method("hide_guidance_indicator"):
		_hud.call("hide_guidance_indicator")
	if _player != null:
		_player.set_controls_enabled(false)
	if is_instance_valid(_current_room):
		_current_room.queue_free()
	if is_instance_valid(_previous_room):
		_previous_room.queue_free()
	_current_room = null
	_previous_room = null
	_transition_pending = false
	_preview_room = null


func get_current_floor_number() -> int:
	return _floor_index + 1


func get_current_room_number() -> int:
	return _room_index + 1


func get_current_room() -> DungeonRoom:
	return _current_room


func set_choice_paused(paused: bool) -> void:
	if _player != null:
		_player.set_controls_enabled(not paused)


func grant_post_tutorial_grace(duration: float = 0.55) -> void:
	if _player != null and _player.has_method("grant_invulnerability_grace"):
		_player.call("grant_invulnerability_grace", duration)


func set_points_total(value: int) -> void:
	points_total = maxi(0, value)
	if _hud != null:
		_hud.call("set_points", points_total)


func set_souls_total(value: int) -> void:
	souls_total = maxi(0, value)
	if _hud != null and _hud.has_method("set_souls"):
		_hud.call("set_souls", souls_total)


func show_floor_reward(floor_number: int, reward: int) -> void:
	if _hud != null:
		_hud.call("set_zone", "FLOOR %02d CLEARED  /  +%d SCRAP" % [floor_number, reward])


func choose_route(_route: String) -> void:
	push_warning("Route selection is not part of the ten-floor dungeon flow.")


func choose_previous_self(_response: String) -> void:
	push_warning("Previous-self encounters use stat snapshots and do not have a pre-fight response choice.")


func _load_current_room() -> void:
	set_process(false)
	_player.set_locked_target(null)
	var floor_definition := FLOOR_DEFINITIONS[_floor_index] as FloorDefinition
	if is_instance_valid(_preview_room):
		_current_room = _preview_room
		_preview_room = null
	else:
		_current_room = room_scene.instantiate() as DungeonRoom
	if _current_room == null:
		push_error("The configured room scene is not a DungeonRoom.")
		return
	_audio_manager.set_music_theme("combat")
	_current_room.position = Vector2(
		0.0,
		-float(_get_global_room_index()) * DungeonRoom.ROOM_SIZE.y
	)
	_current_room.guarantee_first_kill_soul = guarantee_first_kill_soul
	_current_room.configure(
		floor_definition,
		_room_index,
		_player,
		enemy_scene,
		previous_self_scene,
		boss_scene,
		saved_echoes,
		_get_room_layout_seed(),
		difficulty_id
	)
	_current_room.room_cleared.connect(_on_room_cleared)
	_current_room.exit_entered.connect(_on_room_exit_entered)
	_current_room.potion_collected.connect(_on_potion_collected)
	_current_room.scrap_collected.connect(_on_scrap_collected)
	_current_room.soul_collected.connect(_on_soul_collected)
	_current_room.first_kill_soul_claimed.connect(_on_first_kill_soul_claimed)
	_current_room.boss_encounter_started.connect(_on_boss_encounter_started)
	_current_room.boss_health_changed.connect(_hud.set_boss_health)
	_current_room.boss_defeated.connect(_on_boss_defeated)
	_current_room.remaining_enemies_changed.connect(_on_remaining_enemies_changed)
	if _current_room.get_parent() != _room_container:
		_room_container.add_child(_current_room)
	_player.global_position = _current_room.to_global(Vector2(640.0, 610.0))
	_player.velocity = Vector2.ZERO
	_update_hud_location(floor_definition)
	if _hud.has_method("hide_guidance_indicator"):
		_hud.call("hide_guidance_indicator")
	_on_remaining_enemies_changed(_current_room.get_remaining_enemy_count(), _current_room.is_exit_unlocked())


func _on_remaining_enemies_changed(remaining: int, is_cleared: bool) -> void:
	if _hud != null and _hud.has_method("set_remaining_enemies"):
		_hud.call("set_remaining_enemies", remaining, is_cleared)


func _trigger_room_echo_revival_notice_if_any(delay_seconds: float) -> void:
	if _run_over or _current_room == null:
		return
	var info := _current_room.get_first_reviving_echo_info()
	if info.is_empty():
		return
	var echo_node := info.get("echo") as FacilityEnemy
	var grave_node := info.get("grave") as Node2D
	var record: Dictionary = info.get("record", {}) as Dictionary
	if not is_instance_valid(echo_node) or not is_instance_valid(grave_node):
		return
	_echo_revival_token += 1
	var my_token := _echo_revival_token
	_await_and_emit_echo_revival(my_token, echo_node, grave_node, record, delay_seconds)


func _await_and_emit_echo_revival(
	token: int,
	echo_node: FacilityEnemy,
	grave_node: Node2D,
	record: Dictionary,
	delay_seconds: float
) -> void:
	if delay_seconds > 0.0:
		await get_tree().create_timer(delay_seconds, false).timeout
	if _run_over or token != _echo_revival_token or not is_instance_valid(_current_room):
		return
	if not is_instance_valid(echo_node) or not is_instance_valid(grave_node):
		return
	echo_revival_observed.emit(echo_node, grave_node, record)


func _update_cleared_room_guidance() -> void:
	if _hud == null or not _hud.has_method("set_guidance_indicator") or _current_room == null:
		return
	var target_info := _current_room.get_active_guidance_target()
	if target_info.is_empty():
		_hud.call("hide_guidance_indicator")
		return
	var world_pos: Vector2 = target_info["world_pos"] as Vector2
	var screen_pos := get_viewport().get_canvas_transform() * world_pos
	_hud.call("set_guidance_indicator", screen_pos, str(target_info["kind"]), str(target_info["label"]))


func _on_first_kill_soul_claimed() -> void:
	guarantee_first_kill_soul = false
	first_kill_soul_claimed.emit()


func _on_target_tapped(screen_position: Vector2) -> void:
	if not _player.controls_enabled or _current_room == null:
		return
	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	var enemy_container := _current_room.get_node_or_null("Enemies") as Node2D
	if camera == null or enemy_container == null:
		return
	var nearest_target: Node2D
	var nearest_distance := 72.0
	for candidate in enemy_container.get_children():
		var enemy := candidate as Node2D
		if (
			enemy == null
			or not enemy.is_in_group("enemies")
			or not enemy.has_method("take_damage")
			or int(enemy.get("health")) <= 0
		):
			continue
		var enemy_screen_position := camera.get_canvas_transform() * enemy.global_position
		var distance := screen_position.distance_to(enemy_screen_position)
		if distance < nearest_distance:
			nearest_target = enemy
			nearest_distance = distance
	if nearest_target != null:
		_player.set_locked_target(nearest_target)


func _get_global_room_index() -> int:
	var global_room_index := _room_index
	for previous_floor_index in range(_floor_index):
		var previous_floor := FLOOR_DEFINITIONS[previous_floor_index] as FloorDefinition
		global_room_index += previous_floor.room_count
	return global_room_index


func _get_room_layout_seed() -> int:
	var seed := _room_index
	for previous_floor_index in range(_floor_index):
		var previous_floor := FLOOR_DEFINITIONS[previous_floor_index] as FloorDefinition
		seed += previous_floor.room_count
	return seed


func _on_room_cleared(floor_number: int, room_number: int) -> void:
	var floor_definition := FLOOR_DEFINITIONS[floor_number - 1] as FloorDefinition
	if room_number == floor_definition.room_count:
		_complete_floor(floor_number)
	if _run_over:
		return
	_audio_manager.set_music_theme("exploration")
	set_process(not _run_over)
	if room_number != floor_definition.room_count:
		_hud.call("set_zone", "FLOOR %02d  /  ROOM %02d CLEARED" % [floor_number, room_number])


func _on_boss_encounter_started(boss: DungeonBoss) -> void:
	_audio_manager.set_music_theme("boss")
	_audio_manager.play_sfx("boss_entrance")
	boss.start_encounter()


func _on_boss_defeated(boss_id: StringName) -> void:
	_hud.hide_boss_health()
	if boss_id == &"hollow_warden":
		if _victory_finale_playing or _run_over:
			return
		_victory_finale_playing = true
		call_deferred("_play_final_boss_defeat_sequence")


func _play_final_boss_defeat_sequence() -> void:
	if _run_over:
		return
	set_process(false)
	if _player != null:
		_player.set_controls_enabled(false)
		_player.velocity = Vector2.ZERO
	_audio_manager.play_sfx("boss_descent")

	# Stage A: In-world Hollow Warden shatter shockwave, soul release burst & camera shake
	var burst_origin := _player.global_position + Vector2(0.0, -140.0) if _player != null else Vector2(640.0, 260.0)
	if is_instance_valid(_current_room):
		var boss_node := _current_room.get_node_or_null("Enemies/DungeonBoss") as Node2D
		if boss_node != null and is_instance_valid(boss_node):
			burst_origin = boss_node.global_position
		_spawn_final_boss_shatter_vfx(_current_room, _current_room.to_local(burst_origin))
	if _player != null and _player.has_method("_trigger_camera_shake"):
		_player.call("_trigger_camera_shake", 13.0, 0.72)

	await get_tree().create_timer(1.05, false).timeout
	if _run_over or not is_inside_tree():
		return

	# Stage B: Full-screen 3-beat animated victory finale cutscene
	_audio_manager.set_music_theme("victory")
	var class_name_str := str(ClassSkillCatalog.get_class_def(_player.player_class).get("name", "")) if _player != null else ""
	var diff_name_str := str(DifficultyCatalog.get_difficulty_def(difficulty_id).get("name", "MEDIUM"))
	var victory_banner_tag := ("%s  ·  %s" % [class_name_str, diff_name_str]) if not class_name_str.is_empty() else diff_name_str
	if _hud != null and _hud.has_method("show_victory_finale"):
		await _hud.call("show_victory_finale", victory_banner_tag)
	if _run_over or not is_inside_tree():
		return

	_complete_floor(10)
	_finish_run(true)


func _spawn_final_boss_shatter_vfx(parent_room: Node2D, local_origin: Vector2) -> void:
	var vfx_holder := Node2D.new()
	vfx_holder.name = "FinalBossShatterVfx"
	vfx_holder.position = local_origin
	vfx_holder.z_index = 18
	parent_room.add_child(vfx_holder)

	# Three staggered expanding golden-crimson-cyan shockwave rings
	var ring_specs := [
		{"color": Color("ffe694"), "width": 9.0, "max_scale": 5.4, "delay": 0.0, "dur": 0.85},
		{"color": Color("ff4462"), "width": 7.0, "max_scale": 6.8, "delay": 0.14, "dur": 0.92},
		{"color": Color("82e4ff"), "width": 5.0, "max_scale": 7.6, "delay": 0.28, "dur": 0.96},
	]
	for spec in ring_specs:
		var ring := Line2D.new()
		ring.closed = true
		ring.width = float(spec["width"])
		ring.default_color = spec["color"] as Color
		var pts := PackedVector2Array()
		for i in range(48):
			var ang := TAU * float(i) / 48.0
			pts.append(Vector2(cos(ang) * 44.0, sin(ang) * 32.0))
		ring.points = pts
		ring.scale = Vector2.ONE * 0.25
		ring.modulate.a = 0.0
		vfx_holder.add_child(ring)
		var rt := ring.create_tween()
		rt.tween_interval(float(spec["delay"]))
		rt.tween_property(ring, "modulate:a", 0.95, 0.08)
		rt.parallel().tween_property(ring, "scale", Vector2.ONE * float(spec["max_scale"]), float(spec["dur"])).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		rt.parallel().tween_property(ring, "modulate:a", 0.0, float(spec["dur"]) * 0.72).set_delay(float(spec["dur"]) * 0.28)

	# 18 freed cyan-gold soul orbs bursting outward and rising heavenward
	for idx in range(18):
		var orb := Polygon2D.new()
		var r := 6.0 if idx % 2 == 0 else 4.5
		var poly := PackedVector2Array()
		for k in range(10):
			var a := TAU * float(k) / 10.0
			poly.append(Vector2(cos(a) * r, sin(a) * r))
		orb.polygon = poly
		orb.color = Color("96ecff") if idx % 2 == 0 else Color("ffe088")
		vfx_holder.add_child(orb)
		var angle := TAU * float(idx) / 18.0 + float(idx % 3) * 0.15
		var dist := 90.0 + float(idx % 4) * 48.0
		var target_pos := Vector2(cos(angle) * dist, sin(angle) * dist * 0.65 - 120.0 - float(idx % 3) * 45.0)
		var ot := orb.create_tween().set_parallel(true)
		ot.tween_property(orb, "position", target_pos, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		ot.tween_property(orb, "scale", Vector2.ONE * 1.6, 0.35)
		ot.tween_property(orb, "modulate:a", 0.0, 0.45).set_delay(0.55)

	var cleanup := vfx_holder.create_tween()
	cleanup.tween_interval(1.35)
	cleanup.tween_callback(vfx_holder.queue_free)


func _complete_floor(floor_number: int) -> void:
	if _completed_floor_rewards.has(floor_number):
		return
	_completed_floor_rewards[floor_number] = true
	floor_cleared.emit(floor_number)


func _on_room_exit_entered() -> void:
	if _run_over or _transition_pending or _current_room == null or not _current_room.is_exit_unlocked():
		return
	if _player != null and _player.has_method("is_exit_transition_blocked") and bool(_player.call("is_exit_transition_blocked")):
		return
	_transition_pending = true
	set_process(false)
	call_deferred("_advance_from_exit")


func _advance_from_exit() -> void:
	if _run_over or _current_room == null or not _current_room.is_exit_unlocked():
		_transition_pending = false
		set_process(_current_room != null and _current_room.is_exit_unlocked())
		return
	var floor_definition := FLOOR_DEFINITIONS[_floor_index] as FloorDefinition
	var changes_floor := (
		_room_index + 1 >= floor_definition.room_count
		and _floor_index + 1 < FLOOR_DEFINITIONS.size()
	)
	var changes_room := _room_index + 1 < floor_definition.room_count
	if changes_floor:
		var next_floor := FLOOR_DEFINITIONS[_floor_index + 1] as FloorDefinition
		_player.set_controls_enabled(false)
		await _hud.call("show_floor_transition", next_floor.floor_number, next_floor.floor_name)
	elif changes_room:
		_player.set_controls_enabled(false)
		await _hud.call("show_room_transition")
	if _run_over:
		return

	if _room_index + 1 < floor_definition.room_count:
		_room_index += 1
	elif _floor_index + 1 < FLOOR_DEFINITIONS.size():
		_floor_index += 1
		_room_index = 0
	else:
		_finish_run(true)
		_transition_pending = false
		return
	if is_instance_valid(_previous_room):
		_previous_room.queue_free()
	_previous_room = _current_room
	if is_instance_valid(_previous_room):
		if _previous_room.exit_entered.is_connected(_on_room_exit_entered):
			_previous_room.exit_entered.disconnect(_on_room_exit_entered)
		var prev_exit_trigger := _previous_room.get_node_or_null("ExitTrigger") as Area2D
		if prev_exit_trigger != null:
			prev_exit_trigger.set_deferred("monitoring", false)
	_current_room = null
	_load_current_room()
	if changes_floor:
		await _hud.call("hide_floor_transition")
	elif changes_room:
		await _hud.call("hide_room_transition")
	if _run_over:
		return
	_player.set_controls_enabled(true)
	_transition_pending = false
	_trigger_room_echo_revival_notice_if_any(0.32)


func _update_hud_location(floor_definition: FloorDefinition) -> void:
	_hud.call(
		"set_zone",
		"FLOOR %02d / 10  ·  %s  ·  ROOM %02d / %02d" % [
			floor_definition.floor_number,
			floor_definition.floor_name.to_upper(),
			_room_index + 1,
			floor_definition.room_count,
		]
	)


func _try_interact() -> void:
	if _current_room != null and _current_room.try_open_nearby_chest(_player):
		return
	if _current_room != null and _current_room.is_exit_unlocked() and _current_room.is_player_at_exit(_player):
		_on_room_exit_entered()
		return
	if _player != null:
		if _player.use_potion():
			_hud.call("show_zone_message", "POTION USED  /  %d LEFT" % _player.potion_count)
		elif _player.potion_count <= 0:
			_hud.call("show_zone_message", "NO POTIONS  ·  OPEN ROOM CHESTS FOR POTIONS")
		elif _player.health >= _player.max_health - 1:
			_hud.call("show_zone_message", "HEALTH FULL")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_try_interact()


func _on_player_health_changed(current: int) -> void:
	if current < _last_known_player_health:
		_audio_manager.play_sfx("damage")
	_last_known_player_health = current


func _on_potion_collected(stack_count: int) -> void:
	potion_collected.emit(stack_count)
	_hud.call("show_zone_message", "POTION ACQUIRED  /  USE ×%d" % stack_count)


func _on_scrap_collected(amount: int) -> void:
	scrap_collected.emit(amount)


func _on_soul_collected(amount: int) -> void:
	soul_collected.emit(amount)


func _on_player_died() -> void:
	_finish_run(false)


func _finish_run(completed: bool) -> void:
	if _run_over:
		return
	_run_over = true
	set_process(false)
	_player.set_controls_enabled(false)
	_audio_manager.play_sfx("victory" if completed else "defeat")
	var run_record := _player.build_run_record()
	run_record["reached_floor"] = _floor_index + 1
	run_record["reached_room"] = _room_index + 1
	if not completed and is_instance_valid(_current_room):
		var death_position := _current_room.to_local(_player.global_position)
		run_record["death_floor"] = _floor_index + 1
		run_record["death_room"] = _room_index + 1
		run_record["death_position"] = {"x": death_position.x, "y": death_position.y}
	level_finished.emit(completed, run_record)
