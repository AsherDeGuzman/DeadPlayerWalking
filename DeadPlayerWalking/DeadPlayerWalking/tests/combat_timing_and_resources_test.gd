extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _execute_assertions()
	if _failed:
		push_error("Combat timing & resources test failed.")
		quit(1)
	else:
		print("ALL COMBAT TIMING & RESOURCE TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	# 1. Verify ClassSkillCatalog defines distinct attack speeds/delays & resources for every class
	var expected_resources := {
		"swordsman": {"id": "stamina", "name": "STAMINA"},
		"mage": {"id": "mana", "name": "MANA"},
		"tank": {"id": "vigor", "name": "VIGOR"},
		"marksman": {"id": "ammo_energy", "name": "AMMO ENERGY"},
	}
	for cid in expected_resources:
		var cdef := ClassSkillCatalog.get_class_def(cid)
		var rdef := ClassSkillCatalog.get_class_resource_def(cid)
		var exp: Dictionary = expected_resources[cid] as Dictionary
		_expect(
			str(rdef["id"]) == str(exp["id"]) and str(rdef["name"]) == str(exp["name"]),
			"Class %s should define resource %s (%s), got %s (%s)." % [cid, exp["name"], exp["id"], rdef["name"], rdef["id"]]
		)
		_expect(
			float(cdef.get("attack_cooldown", 0.0)) > 0.2
			and float(cdef.get("attack_speed", 0.0)) > 0.5
			and float(cdef.get("attack_windup", 0.0)) > 0.0
			and float(cdef.get("attack_recovery", 0.0)) > 0.0,
			"Class %s should define valid basic attack speed, delay, windup, and recovery." % cid
		)
		_expect(
			float(rdef["regen_per_sec"]) > 0.0 and float(rdef["on_basic_attack"]) > 0.0,
			"Class %s resource should regenerate both over time and via basic attacks." % cid
		)

	var mk_cd := float(ClassSkillCatalog.get_class_def("marksman")["attack_cooldown"])
	var sw_cd := float(ClassSkillCatalog.get_class_def("swordsman")["attack_cooldown"])
	var mg_cd := float(ClassSkillCatalog.get_class_def("mage")["attack_cooldown"])
	var tk_cd := float(ClassSkillCatalog.get_class_def("tank")["attack_cooldown"])
	_expect(
		mk_cd < sw_cd and sw_cd < mg_cd and mg_cd < tk_cd,
		"Basic attack delays should follow class speed hierarchy (Marksman %.2fs < Swordsman %.2fs < Mage %.2fs < Tank %.2fs)." % [mk_cd, sw_cd, mg_cd, tk_cd]
	)

	# 2. Verify every skill defines positive resource_cost, foreswing, and backswing
	for sid in ClassSkillCatalog.SKILLS.keys():
		var cost := ClassSkillCatalog.get_skill_resource_cost(str(sid))
		var fore := ClassSkillCatalog.get_skill_foreswing(str(sid))
		var back := ClassSkillCatalog.get_skill_backswing(str(sid))
		_expect(
			cost > 0.0 and fore > 0.05 and back > 0.05,
			"Skill %s should define positive resource_cost (%.1f), foreswing (%.2fs), and backswing (%.2fs)." % [sid, cost, fore, back]
		)

	# 3. Instantiate Player + HUD + Dummy Enemy in a test arena
	var arena := Node2D.new()
	arena.name = "CombatTestArena"
	root.add_child(arena)

	var player_scene := load("res://scenes/actors/player.tscn") as PackedScene
	var hud_scene := load("res://scenes/ui/hud.tscn") as PackedScene
	var enemy_scene := load("res://scenes/actors/basic_enemy.tscn") as PackedScene
	_expect(player_scene != null and hud_scene != null and enemy_scene != null, "Player, HUD, and Enemy scenes should load.")
	if player_scene == null or hud_scene == null or enemy_scene == null:
		return

	var hud := hud_scene.instantiate() as CanvasLayer
	arena.add_child(hud)
	var player := player_scene.instantiate() as RunnerController
	arena.add_child(player)
	var enemy := enemy_scene.instantiate() as FacilityEnemy
	arena.add_child(enemy)
	await process_frame

	var touch_controls := hud.call("get_touch_controls") as TouchControls
	player.resource_changed.connect(Callable(hud, "set_class_resource"))
	player.resource_insufficient.connect(Callable(hud, "flash_insufficient_resource"))
	player.skill_cast_state_changed.connect(Callable(hud, "set_skill_cast_state"))
	player.skill_state_changed.connect(Callable(hud, "set_skill_state"))

	enemy.set_physics_process(false)
	enemy.health = 500
	enemy.max_health = 500
	player.global_position = Vector2(300.0, 300.0)
	enemy.global_position = Vector2(370.0, 300.0)

	# 4. Verify each class configures its resource, HUD label, and basic attack delay
	var res_panel := hud.find_child("ClassResourcePanel", true, false) as Panel
	var res_name_lbl := hud.find_child("ResourceNameLabel", true, false) as Label
	var cast_panel := hud.find_child("SkillCastPanel", true, false) as Panel
	_expect(res_panel != null and res_name_lbl != null and cast_panel != null, "HUD should expose ClassResourcePanel, ResourceNameLabel, and SkillCastPanel.")

	for cid in ["swordsman", "mage", "tank", "marksman"]:
		var skills_for_class := ClassSkillCatalog.get_skill_ids_for_class(cid)
		var eq: Array[String] = [skills_for_class[0], skills_for_class[1], skills_for_class[2]]
		var lvls := {eq[0]: 1, eq[1]: 1, eq[2]: 1}
		player.configure({
			"player_class": cid,
			"equipped_skills": eq,
			"skill_levels": lvls,
		}, touch_controls)
		hud.call("set_class_loadout", cid, eq, lvls)
		hud.call("set_class_resource", player.get_class_resource(), player.get_max_class_resource(), player.get_class_resource_name(), player.get_class_resource_color())
		await process_frame

		var exp_name := str((expected_resources[cid] as Dictionary)["name"])
		_expect(
			player.get_class_resource_name() == exp_name and res_name_lbl.text == exp_name,
			"Class %s should display resource name %s on player & HUD (got %s / %s)." % [cid, exp_name, player.get_class_resource_name(), res_name_lbl.text]
		)
		var exp_delay := float(ClassSkillCatalog.get_class_def(cid)["attack_cooldown"])
		_expect(
			is_equal_approx(player.get_basic_attack_delay(), exp_delay),
			"Class %s should use basic attack delay %.2fs." % [cid, exp_delay]
		)

		# Verify basic attack delay prevents immediate second attack
		var attack_state := {"count": 0}
		var atk_cb := func() -> void: attack_state["count"] = int(attack_state["count"]) + 1
		player.attack_performed.connect(atk_cb)
		player.request_attack()
		_expect(
			is_equal_approx(player.get_basic_attack_cooldown_remaining(), exp_delay),
			"Class %s request_attack() should start its %.2fs basic attack delay." % [cid, exp_delay]
		)
		# Immediate repeat should be rejected
		player.request_attack()
		# Step past windup so the first attack releases
		var windup := float(ClassSkillCatalog.get_class_def(cid)["attack_windup"])
		player._physics_process(windup + 0.02)
		_expect(int(attack_state["count"]) == 1, "Class %s should release exactly one basic attack after windup (got %d)." % [cid, int(attack_state["count"])])
		# Still on cooldown: another request_attack must not trigger a new attack
		player.request_attack()
		player._physics_process(0.05)
		_expect(int(attack_state["count"]) == 1, "Class %s should reject basic attacks while basic attack delay is active." % cid)
		# Wait out the remainder of the attack delay and verify next attack succeeds
		player._physics_process(exp_delay + 0.05)
		player.request_attack()
		player._physics_process(windup + 0.02)
		_expect(int(attack_state["count"]) == 2, "Class %s should allow a new basic attack once its delay expires (got %d)." % [cid, int(attack_state["count"])])
		player.attack_performed.disconnect(atk_cb)

	# 5. Verify Skill Foreswing, Backswing, Resource Consumption, Insufficient Resource, and Regen
	var sw_eq: Array[String] = ["sw_crescent_arc", "sw_pommel_strike", "sw_blade_flurry"]
	var sw_lvls := {"sw_crescent_arc": 1, "sw_pommel_strike": 1, "sw_blade_flurry": 1}
	player.configure({
		"player_class": "swordsman",
		"equipped_skills": sw_eq,
		"skill_levels": sw_lvls,
	}, touch_controls)
	hud.call("set_class_loadout", "swordsman", sw_eq, sw_lvls)
	hud.call("set_class_resource", player.get_class_resource(), player.get_max_class_resource(), player.get_class_resource_name(), player.get_class_resource_color())
	await process_frame

	var cost_0 := ClassSkillCatalog.get_skill_resource_cost("sw_crescent_arc")
	var fore_0 := ClassSkillCatalog.get_skill_foreswing("sw_crescent_arc")
	var back_0 := ClassSkillCatalog.get_skill_backswing("sw_crescent_arc")
	var hp_before_skill := enemy.health
	var res_before_skill := player.get_class_resource()

	_expect(player.activate_skill(0), "Swordsman should cast slot 0 skill when Stamina is full.")
	_expect(
		is_equal_approx(player.get_class_resource(), res_before_skill - cost_0),
		"Casting skill should consume %.1f Stamina (before=%.1f, after=%.1f)." % [cost_0, res_before_skill, player.get_class_resource()]
	)
	_expect(
		player.get_skill_cast_phase() == &"foreswing" and player.is_casting_skill(),
		"Activating a skill should enter foreswing phase before executing."
	)
	_expect(cast_panel.visible, "HUD SkillCastPanel should be visible during skill foreswing.")
	_expect(
		enemy.health == hp_before_skill,
		"Skill damage should NOT apply before foreswing completes."
	)
	_expect(
		not player.activate_skill(1),
		"Another skill cannot be cast while the current skill is in foreswing."
	)

	# Advance half of foreswing: still foreswing, still no damage
	player._physics_process(fore_0 * 0.5)
	_expect(
		player.get_skill_cast_phase() == &"foreswing" and enemy.health == hp_before_skill,
		"Mid-foreswing should still wait to unleash the skill effect."
	)

	# Complete foreswing -> effect executes and enters backswing
	player._physics_process(fore_0 * 0.5 + 0.02)
	_expect(
		enemy.health < hp_before_skill,
		"Completing foreswing should unleash the skill effect and damage the enemy."
	)
	_expect(
		player.get_skill_cast_phase() == &"backswing" and player.is_casting_skill(),
		"After foreswing executes the skill, player should enter backswing recovery."
	)
	_expect(
		not player.activate_skill(1),
		"Cannot cast another skill during backswing (enforcing delay between casts)."
	)

	# Complete backswing -> cast finishes and second skill becomes castable
	player._physics_process(back_0 + 0.02)
	_expect(
		player.get_skill_cast_phase() == &"" and not player.is_casting_skill(),
		"After backswing elapses, skill cast state should clear."
	)
	_expect(not cast_panel.visible, "HUD SkillCastPanel should hide once backswing finishes.")
	_expect(player.activate_skill(1), "Player should be able to cast the next skill once backswing finishes.")
	# Finish slot 1 cast
	var fore_1 := ClassSkillCatalog.get_skill_foreswing("sw_pommel_strike")
	var back_1 := ClassSkillCatalog.get_skill_backswing("sw_pommel_strike")
	player._physics_process(fore_1 + 0.02)
	player._physics_process(back_1 + 0.02)

	# 6. Verify insufficient resource blocks skill cast & emits resource_insufficient
	var insufficient_state := {"emitted": false}
	player.resource_insufficient.connect(func(_n: String, _req: float, _cur: float) -> void: insufficient_state["emitted"] = true)
	player.class_resource = 5.0
	_expect(not player.activate_skill(2), "Casting a skill with insufficient resource should fail.")
	_expect(bool(insufficient_state["emitted"]), "Insufficient resource attempt should emit resource_insufficient signal.")
	_expect(is_equal_approx(float(player._slot_cooldowns[2]), 0.0), "Failed cast due to low resource must not trigger cooldown.")

	# 7. Verify passive regeneration over time
	player._resource_regen_pause_time = 0.0
	var res_before_regen := player.get_class_resource()
	player._physics_process(1.0)
	_expect(
		player.get_class_resource() > res_before_regen + 5.0,
		"Class resource should passively regenerate over time (%.1f -> %.1f)." % [res_before_regen, player.get_class_resource()]
	)

	# 8. Verify basic attacks regenerate resource (melee Swordsman + ranged Marksman)
	player.class_resource = 20.0
	player._basic_attack_cooldown = 0.0
	player._weapon_cooldowns[&"dungeon_edge"] = 0.0
	player._resource_regen_pause_time = 1.0  # Freeze passive regen so we isolate basic-attack regen!
	var res_before_melee := player.get_class_resource()
	player.request_attack()
	player._physics_process(float(ClassSkillCatalog.get_class_def("swordsman")["attack_windup"]) + 0.02)
	_expect(
		player.get_class_resource() > res_before_melee + 8.0,
		"Melee basic attack should regenerate Stamina immediately (%.1f -> %.1f)." % [res_before_melee, player.get_class_resource()]
	)

	# Now test ranged Marksman Ammo Energy regen on basic attack
	var mk_eq: Array[String] = ["mk_phantom_vault", "mk_piercing_bolt", "mk_quick_volley"]
	var mk_lvls := {"mk_phantom_vault": 1, "mk_piercing_bolt": 1, "mk_quick_volley": 1}
	player.configure({
		"player_class": "marksman",
		"equipped_skills": mk_eq,
		"skill_levels": mk_lvls,
	}, touch_controls)
	await process_frame
	player.class_resource = 25.0
	player._resource_regen_pause_time = 1.0  # Freeze passive regen to isolate basic-attack regen
	var res_before_ranged := player.get_class_resource()
	player.request_attack()
	player._physics_process(float(ClassSkillCatalog.get_class_def("marksman")["attack_windup"]) + 0.02)
	_expect(
		player.get_class_resource() > res_before_ranged + 6.0,
		"Marksman ranged basic attack should regenerate Ammo Energy (%.1f -> %.1f)." % [res_before_ranged, player.get_class_resource()]
	)

	arena.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: %s" % message)
	else:
		print("  [PASS] %s" % message)
