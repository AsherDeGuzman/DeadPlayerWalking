extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _execute_assertions()
	if _failed:
		push_error("Previous-self parity test failed.")
		quit(1)
	else:
		print("ALL PREVIOUS-SELF STAT & SKILL PARITY TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	var player_scene := load("res://scenes/actors/player.tscn") as PackedScene
	var echo_scene := load("res://scenes/actors/previous_self.tscn") as PackedScene
	var manager := PersistentRunManager.new()
	root.add_child(manager)
	await process_frame

	# 1. Fresh death with NO skills unlocked -> echo has exact Run 1 stats and 0 skills
	var arena := Node2D.new()
	root.add_child(arena)
	var live_player := player_scene.instantiate() as RunnerController
	var target_player := player_scene.instantiate() as RunnerController
	var echo := echo_scene.instantiate() as FacilityEnemy
	arena.add_child(live_player)
	arena.add_child(target_player)
	arena.add_child(echo)
	await process_frame

	live_player.configure({
		"player_class": "swordsman",
		"max_health": 75,
		"attack_damage": 8,
		"move_speed": 200.0,
		"damage_reduction": 0.10,
		"weapon_damage_multiplier": 1.0,
		"skill_levels": {},
		"equipped_skills": ["", "", ""],
	}, null)
	var raw_fresh := live_player.build_run_record()
	var sanitized_fresh: Dictionary = manager.call("_sanitize_snapshot", raw_fresh)
	echo.configure_player(target_player, sanitized_fresh)
	_expect(echo.get_echo_unlocked_skills().is_empty(), "Echo from a Run 1 death with no skills should have 0 skills.")
	_expect(
		echo.max_health == 75
		and echo.attack_damage == 8
		and is_equal_approx(echo.movement_speed, 200.0)
		and is_equal_approx(echo.get_echo_damage_reduction(), 0.10)
		and is_equal_approx(echo.get_echo_attack_cooldown(), 0.54)
		and is_equal_approx(echo.get_echo_attack_windup(), 0.09)
		and is_equal_approx(echo.get_echo_attack_recovery(), 0.12)
		and is_equal_approx(echo.get_echo_attack_range(), 134.0),
		"Swordsman Run 1 echo should match exact player stats and basic attack timing."
	)

	# 2. Verify basic attack cadence matches exact player attack_cooldown (not slow 1.49s!)
	target_player.configure({
		"player_class": "tank",
		"max_health": 500,
		"attack_damage": 10,
		"move_speed": 172.0,
		"damage_reduction": 0.0,
		"weapon_damage_multiplier": 1.0,
		"skill_levels": {},
		"equipped_skills": ["", "", ""],
	}, null)
	echo.global_position = Vector2(300.0, 300.0)
	target_player.global_position = Vector2(360.0, 300.0)
	var hp_before_cadence := target_player.health
	var hit_count := 0
	var last_hp := hp_before_cadence
	var dt := 0.02
	# Over 1.25s with 0.54s cooldown & 0.09s windup, Swordsman should land 3 hits (at ~0.11s, ~0.65s, ~1.19s)
	for _step in range(64):
		echo._physics_process(dt)
		if target_player.health < last_hp:
			hit_count += 1
			last_hp = target_player.health
	_expect(
		hit_count >= 2,
		"Swordsman echo should swing at exact 0.54s cadence (expected >=2 hits in 1.28s, got %d)." % hit_count
	)

	# 3. Verify all 4 classes preserve exact upgraded stats, equipped skills, and ranks
	var class_cases := [
		{
			"player_class": "swordsman",
			"max_health": 155,
			"attack_damage": 16,
			"move_speed": 230.0,
			"weapon_damage_multiplier": 1.4,
			"skill_levels": {"sw_rending_dash": 3, "sw_blood_tempest": 2, "sw_heaven_splitter": 1, "sw_pommel_strike": 4},
			"equipped_skills": ["sw_rending_dash", "sw_blood_tempest", ""],
		},
		{
			"player_class": "marksman",
			"max_health": 100,
			"attack_damage": 13,
			"move_speed": 242.0,
			"weapon_damage_multiplier": 1.3,
			"skill_levels": {"mk_phantom_vault": 2, "mk_quick_volley": 4, "mk_hawks_eye": 3},
			"equipped_skills": ["mk_phantom_vault", "mk_quick_volley", "mk_hawks_eye"],
		},
		{
			"player_class": "tank",
			"max_health": 240,
			"attack_damage": 15,
			"move_speed": 192.0,
			"weapon_damage_multiplier": 1.5,
			"skill_levels": {"tk_iron_bulwark": 3, "tk_fortify_roar": 2},
			"equipped_skills": ["tk_iron_bulwark", "tk_fortify_roar", ""],
		},
		{
			"player_class": "mage",
			"max_health": 95,
			"attack_damage": 17,
			"move_speed": 212.0,
			"weapon_damage_multiplier": 1.6,
			"skill_levels": {"mg_arcane_bolt": 2, "mg_soul_siphon": 3, "mg_astral_cataclysm": 1},
			"equipped_skills": ["mg_arcane_bolt", "mg_soul_siphon", "mg_astral_cataclysm"],
		},
	]

	for spec in class_cases:
		var cid := str(spec["player_class"])
		var cdef := ClassSkillCatalog.get_class_def(cid)
		live_player.configure(spec, null)
		var rec := live_player.build_run_record()
		var clean_rec: Dictionary = manager.call("_sanitize_snapshot", rec)
		echo.configure_player(target_player, clean_rec)
		_expect(
			echo.max_health == int(spec["max_health"])
			and echo.attack_damage == int(spec["attack_damage"])
			and is_equal_approx(echo.movement_speed, float(spec["move_speed"]))
			and is_equal_approx(echo.get_echo_damage_reduction(), float(cdef["damage_reduction"]))
			and is_equal_approx(echo.get_echo_attack_cooldown(), float(cdef["attack_cooldown"]))
			and is_equal_approx(echo.get_echo_attack_windup(), float(cdef["attack_windup"]))
			and is_equal_approx(echo.get_echo_attack_recovery(), float(cdef["attack_recovery"]))
			and is_equal_approx(echo.get_echo_attack_range(), float(cdef["attack_range"]))
			and echo._has_crossbow == bool(cdef["is_ranged"]),
			"Class %s echo should preserve every combat stat from death snapshot." % cid
		)
		var expected_equipped: Array = spec["equipped_skills"]
		var actual_unlocked := echo.get_echo_unlocked_skills()
		var expected_non_empty := 0
		for sid_v in expected_equipped:
			var sid := str(sid_v)
			if not sid.is_empty():
				expected_non_empty += 1
				_expect(
					StringName(sid) in actual_unlocked
					and echo.get_echo_skill_level(StringName(sid)) == int((spec["skill_levels"] as Dictionary)[sid]),
					"Class %s echo should equip %s at exact rank %d." % [cid, sid, int((spec["skill_levels"] as Dictionary)[sid])]
				)
		_expect(
			actual_unlocked.size() == expected_non_empty,
			"Class %s echo should only use skills equipped at death (expected %d, got %d)." % [cid, expected_non_empty, actual_unlocked.size()]
		)

	# 4. Verify Tank echo damage reduction & shield skill execution
	var tank_spec: Dictionary = class_cases[2]
	live_player.configure(tank_spec, null)
	echo.configure_player(target_player, manager.call("_sanitize_snapshot", live_player.build_run_record()))
	echo.global_position = Vector2(300.0, 300.0)
	target_player.global_position = Vector2(380.0, 300.0)
	var tank_hp_before := echo.health
	echo.take_damage(100)
	var expected_mitigated := roundi(100.0 * (1.0 - 0.28))
	_expect(
		tank_hp_before - echo.health == expected_mitigated,
		"Tank echo should mitigate incoming damage by its exact 28%% damage reduction (expected -%d, got -%d)." % [expected_mitigated, tank_hp_before - echo.health]
	)
	# Step echo so it casts tk_iron_bulwark (equipped slot 0) and gains its shield
	for _s in range(30):
		echo._physics_process(0.02)
		if echo.get_echo_skill_cast_count() > 0:
			break
	_expect(
		echo.get_echo_skill_cast_count() >= 1 and echo.get_echo_shield_points() > 0,
		"Tank echo with Iron Bulwark equipped should cast it and gain a shield barrier."
	)

	arena.queue_free()
	manager.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("ASSERTION FAILED: %s" % message)
