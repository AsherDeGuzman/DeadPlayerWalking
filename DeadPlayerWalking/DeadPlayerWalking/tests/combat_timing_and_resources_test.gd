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

	# 7. Verify slower base passive regeneration over time & all generated upgrade icon assets
	for cid_asset in ["swordsman", "marksman", "tank", "mage"]:
		var rdef_a := ClassSkillCatalog.get_class_resource_def(cid_asset)
		_expect(
			float(rdef_a["regen_per_sec"]) > 1.0 and float(rdef_a["regen_per_sec"]) <= 4.0,
			"Class %s base passive regen (%.1f/s) should be meaningfully slower than before." % [cid_asset, float(rdef_a["regen_per_sec"])]
		)
		var icon_path := str(rdef_a.get("upgrade_icon_path", ""))
		var icon_tex := load(icon_path) as Texture2D
		_expect(
			not icon_path.is_empty() and icon_tex != null,
			"Class %s resource regen upgrade icon should exist and load (%s)." % [cid_asset, icon_path]
		)

	player._resource_regen_pause_time = 0.0
	var sw_base_regen := float(ClassSkillCatalog.get_class_resource_def("swordsman")["regen_per_sec"])
	var res_before_regen := player.get_class_resource()
	player._physics_process(1.0)
	_expect(
		is_equal_approx(player.get_class_resource() - res_before_regen, sw_base_regen),
		"Class resource should passively regenerate at the slower base rate %.1f/s (%.1f -> %.1f)." % [sw_base_regen, res_before_regen, player.get_class_resource()]
	)

	# 7b. Verify Permanent Resource Regen upgrade in PersistentRunManager scales passive & attack regen
	var upg_mgr := PersistentRunManager.new()
	root.add_child(upg_mgr)
	await process_frame
	upg_mgr.forge_unlocked = true
	upg_mgr.player_class = "mage"
	upg_mgr.points = 500
	var base_stats := upg_mgr.get_player_stats()
	_expect(
		is_equal_approx(float(base_stats.get("resource_regen_multiplier", 0.0)), 1.0),
		"Base resource_regen_multiplier at level 0 should be 1.0."
	)
	_expect(
		upg_mgr.purchase_upgrade("resource_regen") and upg_mgr.purchase_upgrade("mana_regen"),
		"Purchasing resource_regen (and mana_regen alias) should succeed in PersistentRunManager."
	)
	var upg_stats := upg_mgr.get_player_stats()
	var exp_mult := 1.0 + 2.0 * PersistentRunManager.RESOURCE_REGEN_STEP
	_expect(
		is_equal_approx(float(upg_stats.get("resource_regen_multiplier", 0.0)), exp_mult),
		"Level 2 resource_regen should grant %.2fx regen multiplier (got %.2f)." % [exp_mult, float(upg_stats.get("resource_regen_multiplier", 0.0))]
	)
	player.configure(upg_stats, touch_controls)
	await process_frame
	var mage_base_regen := float(ClassSkillCatalog.get_class_resource_def("mage")["regen_per_sec"])
	_expect(
		is_equal_approx(player.get_resource_regen_per_sec(), mage_base_regen * exp_mult),
		"Upgraded Mage passive mana regen should scale to %.2f/s (got %.2f/s)." % [mage_base_regen * exp_mult, player.get_resource_regen_per_sec()]
	)
	player.class_resource = 10.0
	player._resource_regen_pause_time = 0.0
	player._physics_process(1.0)
	_expect(
		is_equal_approx(player.get_class_resource(), 10.0 + mage_base_regen * exp_mult),
		"Upgraded Mage should actually regenerate %.2f Mana over 1.0s (got %.2f)." % [mage_base_regen * exp_mult, player.get_class_resource() - 10.0]
	)
	upg_mgr.queue_free()
	await process_frame

	# 8. Verify basic attacks regenerate resource AND Swordsman melee basic attacks deal damage reliably
	player.configure({
		"player_class": "swordsman",
		"max_health": 100,
		"attack_damage": 12,
		"equipped_skills": sw_eq,
		"skill_levels": sw_lvls,
	}, touch_controls)
	await process_frame
	player.global_position = Vector2(300.0, 300.0)
	enemy.global_position = Vector2(370.0, 300.0)
	enemy.max_health = 500
	enemy.health = 500
	player.class_resource = 20.0
	player._basic_attack_cooldown = 0.0
	player._weapon_cooldowns[&"dungeon_edge"] = 0.0
	player._resource_regen_pause_time = 1.0  # Freeze passive regen so we isolate basic-attack regen!
	var res_before_melee := player.get_class_resource()
	var enemy_hp_before_sw := enemy.health
	player.request_attack()
	# Simulate non-fatal hit + facing drift during windup: attack MUST NOT cancel and MUST still deal damage!
	player.take_damage(5)
	player._facing = Vector2.LEFT
	player._physics_process(float(ClassSkillCatalog.get_class_def("swordsman")["attack_windup"]) + 0.02)
	_expect(
		enemy.health == enemy_hp_before_sw - 12,
		"Swordsman basic attack must deal 12 damage even after taking a non-fatal hit or facing drift during windup (enemy hp %d -> %d)." % [enemy_hp_before_sw, enemy.health]
	)
	var sw_rdef := ClassSkillCatalog.get_class_resource_def("swordsman")
	var expected_sw_gain := float(sw_rdef["on_basic_attack"]) + float(sw_rdef["on_basic_hit"])
	_expect(
		is_equal_approx(player.get_class_resource() - res_before_melee, expected_sw_gain),
		"Melee basic attack landing should regenerate %.1f Stamina (%.1f -> %.1f)." % [expected_sw_gain, res_before_melee, player.get_class_resource()]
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
	var mk_rdef := ClassSkillCatalog.get_class_resource_def("marksman")
	_expect(
		player.get_class_resource() >= res_before_ranged + float(mk_rdef["on_basic_attack"]) - 0.01,
		"Marksman ranged basic attack should regenerate Ammo Energy (%.1f -> %.1f)." % [res_before_ranged, player.get_class_resource()]
	)

	# 8b. Verify healing skills heal strictly based on actual damage dealt to enemies
	var healing_skill_cases: Array[Dictionary] = [
		{"class_id": "swordsman", "skill_id": "sw_blood_tempest"},
		{"class_id": "tank", "skill_id": "tk_fortify_roar"},
		{"class_id": "mage", "skill_id": "mg_soul_siphon"},
	]
	for heal_case in healing_skill_cases:
		var cid := str(heal_case["class_id"])
		var sid := str(heal_case["skill_id"])
		var heal_frac := ClassSkillCatalog.get_skill_heal_fraction(sid, 1)
		_expect(heal_frac > 0.0, "Healing skill %s should define a positive damage-based heal fraction." % sid)
		player.configure({
			"player_class": cid,
			"max_health": 200,
			"attack_damage": 20,
			"equipped_skills": [sid, "", ""],
			"skill_levels": {sid: 1},
		}, touch_controls)
		await process_frame
		var fore_h := ClassSkillCatalog.get_skill_foreswing(sid)
		var back_h := ClassSkillCatalog.get_skill_backswing(sid)

		# Miss (enemy out of range) -> 0 damage dealt -> 0 HP healed
		player.global_position = Vector2(300.0, 300.0)
		enemy.global_position = Vector2(2000.0, 2000.0)
		enemy.max_health = 500
		enemy.health = 500
		player.health = 60
		player.class_resource = player.get_max_class_resource()
		player._slot_cooldowns[0] = 0.0
		_expect(player.activate_skill(0), "%s should cast %s when out of range." % [cid, sid])
		player._physics_process(fore_h + 0.02)
		player._physics_process(back_h + 0.02)
		_expect(
			player.health == 60,
			"%s dealing 0 damage (no enemies hit) must heal 0 HP (got %d)." % [sid, player.health - 60]
		)

		# Hit 1 enemy in range -> heals roundi(damage_dealt * heal_frac)
		enemy.global_position = Vector2(360.0, 300.0)
		enemy.health = 500
		var enemy_hp_before := enemy.health
		player.health = 60
		player.class_resource = player.get_max_class_resource()
		player._slot_cooldowns[0] = 0.0
		_expect(player.activate_skill(0), "%s should cast %s on 1 enemy." % [cid, sid])
		player._physics_process(fore_h + 0.02)
		player._physics_process(back_h + 0.02)
		var single_dealt := enemy_hp_before - enemy.health
		var expected_single_heal := maxi(1, roundi(float(single_dealt) * heal_frac))
		_expect(
			single_dealt > 0 and player.health == 60 + expected_single_heal,
			"%s hitting 1 enemy for %d dmg should heal %d HP (healed %d)." % [sid, single_dealt, expected_single_heal, player.health - 60]
		)

	# Hit 2 enemies with Soul Siphon -> heals based on combined damage dealt
	var enemy2 := enemy_scene.instantiate() as FacilityEnemy
	arena.add_child(enemy2)
	await process_frame
	enemy2.set_physics_process(false)
	enemy.max_health = 500
	enemy.health = 500
	enemy2.max_health = 500
	enemy2.health = 500
	player.global_position = Vector2(300.0, 300.0)
	enemy.global_position = Vector2(360.0, 300.0)
	enemy2.global_position = Vector2(240.0, 300.0)
	player.configure({
		"player_class": "mage",
		"max_health": 200,
		"attack_damage": 20,
		"equipped_skills": ["mg_soul_siphon", "", ""],
		"skill_levels": {"mg_soul_siphon": 1},
	}, touch_controls)
	await process_frame
	var siphon_frac := ClassSkillCatalog.get_skill_heal_fraction("mg_soul_siphon", 1)
	var siphon_fore := ClassSkillCatalog.get_skill_foreswing("mg_soul_siphon")
	var siphon_back := ClassSkillCatalog.get_skill_backswing("mg_soul_siphon")
	player.health = 40
	player.class_resource = player.get_max_class_resource()
	player._slot_cooldowns[0] = 0.0
	_expect(player.activate_skill(0), "Mage should cast Soul Siphon on 2 enemies.")
	player._physics_process(siphon_fore + 0.02)
	player._physics_process(siphon_back + 0.02)
	var dual_dealt := (500 - enemy.health) + (500 - enemy2.health)
	var expected_dual_heal := maxi(1, roundi(float(dual_dealt) * siphon_frac))
	_expect(
		dual_dealt > 0 and player.health == 40 + expected_dual_heal,
		"Soul Siphon hitting 2 enemies for %d total dmg should heal %d HP (healed %d)." % [dual_dealt, expected_dual_heal, player.health - 40]
	)

	# Overkill test: hitting a low-HP enemy only heals based on actual HP removed (not overkill)
	enemy2.global_position = Vector2(2000.0, 2000.0)
	enemy.global_position = Vector2(360.0, 300.0)
	enemy.health = 6
	player.health = 40
	player.class_resource = player.get_max_class_resource()
	player._slot_cooldowns[0] = 0.0
	_expect(player.activate_skill(0), "Mage should cast Soul Siphon on low-HP enemy.")
	player._physics_process(siphon_fore + 0.02)
	player._physics_process(siphon_back + 0.02)
	var expected_overkill_heal := maxi(1, roundi(6.0 * siphon_frac))
	_expect(
		enemy.health == 0 and player.health == 40 + expected_overkill_heal,
		"Soul Siphon killing a 6 HP enemy should heal %d HP from actual damage dealt (healed %d)." % [expected_overkill_heal, player.health - 40]
	)

	arena.queue_free()
	await process_frame

	# 9. Verify blink skills, dash skills, and dodge dashes NEVER trigger exit or warp across rooms
	var level_scene := load("res://scenes/core/level01.tscn") as PackedScene
	_expect(level_scene != null, "Level01 scene should load for blink/dash room-boundary test.")
	if level_scene != null:
		var level := level_scene.instantiate() as Level01Controller
		root.add_child(level)
		await process_frame

		# Start a Mage run with Phase Blink equipped, clear Room 1 so exit door is open
		level.begin_run({
			"player_class": "mage",
			"equipped_skills": ["mg_phase_blink", "", ""],
			"skill_levels": {"mg_phase_blink": 1},
		}, [], 1, 0, 0, false, true, "medium")
		await process_frame
		var lvl_player := level.get_node("Player") as RunnerController
		var room1 := level.get_current_room()
		_expect(room1 != null and level.get_current_room_number() == 1, "Level should start in Room 1.")
		room1.call("_unlock_exit")
		await process_frame

		# 9a. Mage Phase Blink aimed straight UP at the open exit must NOT enter exit or advance room
		lvl_player.global_position = room1.to_global(Vector2(640.0, 190.0))
		lvl_player._facing = Vector2.UP
		_expect(lvl_player.activate_skill(0), "Mage should be able to cast Phase Blink near the open exit.")
		var blink_fore := ClassSkillCatalog.get_skill_foreswing("mg_phase_blink")
		var blink_back := ClassSkillCatalog.get_skill_backswing("mg_phase_blink")
		lvl_player._physics_process(blink_fore + 0.02)
		var local_after_blink := room1.to_local(lvl_player.global_position)
		_expect(
			local_after_blink.y >= DungeonRoom.EXIT_Y + 70.0
			and not room1.is_player_at_exit(lvl_player)
			and lvl_player.is_exit_transition_blocked()
			and level.get_current_room_number() == 1,
			"Mage Phase Blink aimed at open exit must stay inside Room 1 clear of the exit (local_y=%.1f, room=%d)." % [local_after_blink.y, level.get_current_room_number()]
		)
		lvl_player._physics_process(blink_back + 0.5)

		# 9b. Regular dodge dash aimed straight UP at the open exit must NOT enter exit or advance room
		lvl_player.global_position = room1.to_global(Vector2(640.0, 190.0))
		lvl_player._facing = Vector2.UP
		lvl_player._dodge_cooldown = 0.0
		lvl_player.request_dodge()
		for _step in range(12):
			lvl_player._physics_process(0.02)
		var local_after_dodge := room1.to_local(lvl_player.global_position)
		_expect(
			local_after_dodge.y >= DungeonRoom.EXIT_Y + 70.0
			and not room1.is_player_at_exit(lvl_player)
			and level.get_current_room_number() == 1,
			"Dodge dash aimed at open exit must stay inside Room 1 clear of the exit (local_y=%.1f, room=%d)." % [local_after_dodge.y, level.get_current_room_number()]
		)

		# 9c. Swordsman Rending Dash skill aimed straight UP at the open exit must NOT enter exit or advance room
		lvl_player.configure({
			"player_class": "swordsman",
			"equipped_skills": ["sw_rending_dash", "", ""],
			"skill_levels": {"sw_rending_dash": 1},
		}, level.get("_touch_controls"))
		lvl_player.global_position = room1.to_global(Vector2(640.0, 190.0))
		lvl_player._facing = Vector2.UP
		_expect(lvl_player.activate_skill(0), "Swordsman should cast Rending Dash near open exit.")
		var dash_fore := ClassSkillCatalog.get_skill_foreswing("sw_rending_dash")
		lvl_player._physics_process(dash_fore + 0.02)
		for _step in range(15):
			lvl_player._physics_process(0.02)
		var local_after_skill_dash := room1.to_local(lvl_player.global_position)
		_expect(
			local_after_skill_dash.y >= DungeonRoom.EXIT_Y + 70.0
			and not room1.is_player_at_exit(lvl_player)
			and level.get_current_room_number() == 1,
			"Rending Dash aimed at open exit must stay inside Room 1 clear of the exit (local_y=%.1f, room=%d)." % [local_after_skill_dash.y, level.get_current_room_number()]
		)

		# 9d. In Room 2 (Floor 1 Mini Boss, while Room 1 still exists in $Rooms as _previous_room!), Mage Phase Blink MUST stay in Room 2!
		level.set("_previous_room", room1)
		level.set("_current_room", null)
		level.set("_room_index", 1)
		level.call("_load_current_room")
		await process_frame
		var room2 := level.get_current_room()
		var room2_boss := room2.get_node_or_null("Enemies/DungeonBoss") as DungeonBoss
		_expect(
			room2 != null and room2 != room1 and level.get_current_room_number() == 2 and room2_boss != null and room2_boss.visible,
			"Level should now be in Room 2 (Floor 1 Mini Boss) with Room 1 still present."
		)
		lvl_player.configure({
			"player_class": "mage",
			"equipped_skills": ["mg_phase_blink", "", ""],
			"skill_levels": {"mg_phase_blink": 1},
		}, level.get("_touch_controls"))
		# Place Mage at Room 2 bottom spawn (640, 610 -> world_y=-110): Room 1's live enemies are within 380px below!
		# Phase Blink must ignore Room 1's enemies and blink up onto the Floor 1 Mini Boss in Room 2.
		lvl_player.global_position = room2.to_global(Vector2(640.0, 610.0))
		lvl_player._facing = Vector2.DOWN
		var boss_hp_before_blink := room2_boss.health
		_expect(lvl_player.activate_skill(0), "Mage should cast Phase Blink from Room 2 spawn against Floor 1 Mini Boss.")
		lvl_player._physics_process(blink_fore + 0.02)
		var room2_local := room2.to_local(lvl_player.global_position)
		_expect(
			room2_local.y >= 90.0 and room2_local.y <= DungeonRoom.ROOM_SIZE.y - 30.0
			and lvl_player.global_position.y < 0.0
			and room2_boss.health < boss_hp_before_blink,
			"Mage Phase Blink in Floor 1 Mini Boss must hit the Mini Boss and stay inside Room 2 instead of warping to Room 1 (world_y=%.1f, room2_local_y=%.1f, boss_hp=%d/%d)." % [lvl_player.global_position.y, room2_local.y, room2_boss.health, boss_hp_before_blink]
		)
		lvl_player._physics_process(blink_back + 0.5)

		# 9e. Even with Floor 1 Mini Boss out of range and Mage aiming straight DOWN at Room 1, Phase Blink must stay in Room 2!
		room2_boss.global_position = room2.to_global(Vector2(640.0, 140.0))
		lvl_player.global_position = room2.to_global(Vector2(640.0, 610.0))
		lvl_player._facing = Vector2.DOWN
		lvl_player._slot_cooldowns[0] = 0.0
		lvl_player.class_resource = lvl_player.max_class_resource
		_expect(lvl_player.activate_skill(0), "Mage should cast Phase Blink downward at Room 2 bottom edge.")
		lvl_player._physics_process(blink_fore + 0.02)
		var room2_down_local := room2.to_local(lvl_player.global_position)
		_expect(
			room2_down_local.y >= 90.0 and room2_down_local.y <= DungeonRoom.ROOM_SIZE.y - 30.0
			and lvl_player.global_position.y < 0.0,
			"Downward Mage Phase Blink at Room 2 bottom edge must stay inside Room 2 (world_y=%.1f, room2_local_y=%.1f)." % [lvl_player.global_position.y, room2_down_local.y]
		)
		lvl_player._physics_process(blink_back + 0.5)

		# 9f. Verify _get_active_room() fallback never picks Room 1 when player is near Room 2 bottom edge (world_y=-12)
		level.set("_current_room", null)
		lvl_player.global_position = Vector2(640.0, -12.0)
		var fallback_resolved: DungeonRoom = lvl_player.call("_get_active_room") as DungeonRoom
		_expect(
			fallback_resolved == room2,
			"_get_active_room() fallback near Room 2 bottom edge (world_y=-12) must resolve Room 2, not Room 1."
		)
		level.set("_current_room", room2)

		level.queue_free()
		await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: %s" % message)
	else:
		print("  [PASS] %s" % message)
