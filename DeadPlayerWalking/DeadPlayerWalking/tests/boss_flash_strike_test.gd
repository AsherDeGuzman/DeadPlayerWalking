extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _execute_assertions()
	if _failed:
		push_error("Boss Flash Strike test failed.")
		quit(1)
	else:
		print("ALL BOSS FLASH STRIKE TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	var arena := Node2D.new()
	arena.name = "BossFlashStrikeTestArena"
	root.add_child(arena)

	var player_scene := load("res://scenes/actors/player.tscn") as PackedScene
	var boss_scene := load("res://scenes/dungeon/boss.tscn") as PackedScene
	_expect(player_scene != null and boss_scene != null, "Player and Boss scenes should load.")
	if player_scene == null or boss_scene == null:
		return

	var player := player_scene.instantiate() as RunnerController
	arena.add_child(player)
	var boss := boss_scene.instantiate() as DungeonBoss
	arena.add_child(boss)
	await process_frame

	# Build list of ALL bosses: all 9 floor mini-bosses + Floor 10 Hollow Warden + fallback Previous Self
	var all_boss_configs: Array[Dictionary] = []
	for mini_id in DungeonBoss.MINI_BOSS_CATALOG.keys():
		all_boss_configs.append({"id": mini_id as StringName, "final": false, "floor": 5})
	all_boss_configs.append({"id": &"hollow_warden", "final": true, "floor": 10})
	all_boss_configs.append({"id": &"previous_self", "final": false, "floor": 5})

	var seen_flash_ids: Dictionary = {}
	for entry in all_boss_configs:
		var bid: StringName = entry["id"] as StringName
		var is_final: bool = bool(entry["final"])
		var floor_num: int = int(entry["floor"])

		player.configure({
			"player_class": "swordsman",
			"max_health": 400,
			"attack_damage": 20,
			"move_speed": 200.0,
		}, null)
		boss.configure(player, {}, is_final, floor_num, bid, "medium")
		boss.start_encounter()

		var skill_ids := boss.get_skill_ids()
		var flash_id := boss.get_flash_strike_skill_id()
		_expect(
			flash_id != &"" and skill_ids.has(flash_id) and boss.is_flash_strike_skill(flash_id),
			"Boss %s should expose a valid flash-strike skill in its skill list (got %s)." % [bid, flash_id]
		)
		if boss.is_mini_boss:
			_expect(
				skill_ids.size() == 4,
				"Mini-boss %s should have 4 total skills including its flash-strike skill." % bid
			)
			_expect(
				not seen_flash_ids.has(flash_id),
				"Mini-boss %s should have a unique flash-strike skill id (%s)." % [bid, flash_id]
			)
			seen_flash_ids[flash_id] = true
		elif is_final:
			_expect(
				skill_ids.size() == 5 and flash_id == &"abyssal_judgment",
				"Final boss Hollow Warden should have 5 skills including abyssal_judgment."
			)

		# 1) Unavoidable by walking (even at max speed 360 px/s!)
		player.global_position = Vector2(540.0, 420.0)
		boss.global_position = Vector2(300.0, 260.0)
		player._invulnerability_time = 0.0
		player._dodge_time = 0.0
		player._dodge_cooldown = 0.0
		var hp_before_walk := player.health
		boss.begin_attack_telegraph(flash_id)
		var flash_windup := boss._windup_duration
		_expect(
			flash_windup <= DungeonBoss.FLASH_STRIKE_WINDUP + 0.001,
			"Boss %s flash strike windup (%.2fs) should be fast (<= %.2fs)." % [bid, flash_windup, DungeonBoss.FLASH_STRIKE_WINDUP]
		)
		var entered_dodge_window := false
		var dt := 0.02
		var elapsed := 0.0
		while boss.is_attack_telegraphed() and elapsed < 1.5:
			# Simulate player continuously walking straight away at 360 px/s (near engine cap)
			player.global_position += Vector2(360.0 * dt, 0.0)
			if boss.is_in_dodge_window():
				entered_dodge_window = true
			boss._physics_process(dt)
			elapsed += dt
		_expect(
			entered_dodge_window,
			"Boss %s flash strike should pass through its tight dodge window before impact." % bid
		)
		_expect(
			player.health < hp_before_walk,
			"Boss %s flash strike must be unavoidable by walking alone (hp %d -> %d)." % [bid, hp_before_walk, player.health]
		)

		# 2) Cleanly avoided by dashing inside the small dodge window
		player.health = player.max_health
		player.global_position = Vector2(540.0, 420.0)
		boss.global_position = Vector2(300.0, 260.0)
		player._invulnerability_time = 0.0
		player._dodge_time = 0.0
		player._dodge_cooldown = 0.0
		var hp_before_dash := player.health
		boss.begin_attack_telegraph(flash_id)
		var dashed := false
		elapsed = 0.0
		while boss.is_attack_telegraphed() and elapsed < 1.5:
			if not dashed and boss.is_in_dodge_window():
				player.request_dodge()
				dashed = true
			player._physics_process(dt)
			boss._physics_process(dt)
			elapsed += dt
		_expect(
			dashed and player.health == hp_before_dash,
			"Boss %s flash strike should deal 0 damage when the player dashes in the dodge window (hp %d -> %d)." % [bid, hp_before_dash, player.health]
		)

	# 3) Verify early panic-dash (at t=0 of windup) STILL gets caught because tracking persists until snap-lock!
	player.configure({
		"player_class": "swordsman",
		"max_health": 400,
		"attack_damage": 20,
		"move_speed": 200.0,
	}, null)
	boss.configure(player, {}, false, 1, &"frost_matriarch", "medium")
	boss.start_encounter()
	player.global_position = Vector2(540.0, 420.0)
	boss.global_position = Vector2(300.0, 260.0)
	player._invulnerability_time = 0.0
	player._dodge_time = 0.0
	player._dodge_cooldown = 0.0
	var hp_before_early_dash := player.health
	boss.begin_attack_telegraph(boss.get_flash_strike_skill_id())
	player.request_dodge()  # Panic dash immediately at t=0 (0.56s before impact; i-frames only last 0.34s!)
	var step_dt := 0.02
	var t := 0.0
	while boss.is_attack_telegraphed() and t < 1.5:
		player._physics_process(step_dt)
		boss._physics_process(step_dt)
		t += step_dt
	_expect(
		player.health < hp_before_early_dash,
		"Dashing too early (before the dodge window) should still get caught by the tracking lock-on (hp %d -> %d)." % [hp_before_early_dash, player.health]
	)

	# 4) Verify passive Tank shield block cannot cheese the flash strike (unblockable -> must dash!)
	player.configure({
		"player_class": "tank",
		"max_health": 400,
		"attack_damage": 15,
		"move_speed": 185.0,
	}, null)
	boss.configure(player, {}, true, 10, &"hollow_warden", "medium")
	boss.start_encounter()
	player.global_position = Vector2(540.0, 420.0)
	boss.global_position = Vector2(300.0, 260.0)
	player._invulnerability_time = 0.0
	_expect(player.start_block(), "Tank should raise shield block for unblockable test.")
	player._block_perfect_time = 0.0
	var hp_before_block := player.health
	boss.begin_attack_telegraph(&"abyssal_judgment")
	t = 0.0
	while boss.is_attack_telegraphed() and t < 1.5:
		boss._physics_process(step_dt)
		t += step_dt
	_expect(
		player.health < hp_before_block and not player.is_blocking(),
		"Hollow Warden's Abyssal Judgment should pierce passive Tank block so Tank must dash/dodge (hp %d -> %d)." % [hp_before_block, player.health]
	)

	# 5) Verify Tank CAN dodge Abyssal Judgment cleanly with Dash!
	player.health = player.max_health
	player._invulnerability_time = 0.0
	player._dodge_cooldown = 0.0
	var hp_tank_dash := player.health
	boss.begin_attack_telegraph(&"abyssal_judgment")
	var tank_dashed := false
	t = 0.0
	while boss.is_attack_telegraphed() and t < 1.5:
		if not tank_dashed and boss.is_in_dodge_window():
			player.request_dodge()
			tank_dashed = true
		player._physics_process(step_dt)
		boss._physics_process(step_dt)
		t += step_dt
	_expect(
		tank_dashed and player.health == hp_tank_dash,
		"Tank dashing during the dodge window should avoid Hollow Warden's Abyssal Judgment with 0 damage."
	)

	# 6) Verify Hollow Warden Phase 2 Enrage speeds up Abyssal Judgment windup
	boss.health = boss.max_health
	boss.take_damage(int(boss.max_health * 0.6))
	_expect(boss._is_enraged, "Hollow Warden should enrage below 50% HP.")
	boss.begin_attack_telegraph(&"abyssal_judgment")
	_expect(
		is_equal_approx(boss._windup_duration, DungeonBoss.FLASH_STRIKE_ENRAGED_WINDUP),
		"Enraged Hollow Warden should use faster Abyssal Judgment windup (%.2fs)." % boss._windup_duration
	)

	arena.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: %s" % message)
	else:
		print("  [PASS] %s" % message)
