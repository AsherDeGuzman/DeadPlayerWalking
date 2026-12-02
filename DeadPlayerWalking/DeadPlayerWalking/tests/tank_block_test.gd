extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await _execute_assertions()
	if _failed:
		push_error("Tank Block test failed.")
		quit(1)
	else:
		print("ALL TANK BLOCK TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	# 1. Verify all 9 generated Tank shield block assets load with expected dimensions
	var expected_assets := {
		"res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Start Sheet.png": Vector2i(1024, 256),
		"res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Hold Sheet.png": Vector2i(1536, 256),
		"res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Walk Sheet.png": Vector2i(2048, 256),
		"res://ASSETS/PLAYER ASSETS/Tank/Tank — Block Impact Sheet.png": Vector2i(1536, 256),
		"res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Block Impact VFX Sheet.png": Vector2i(2048, 256),
		"res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Perfect Parry VFX Sheet.png": Vector2i(2560, 256),
		"res://ASSETS/VISUAL EFFECTS ASSETS/Tank Shield Guard Break VFX Sheet.png": Vector2i(2048, 256),
		"res://ASSETS/UI ASSETS/HUD/Hud Block Button.png": Vector2i(256, 256),
		"res://ASSETS/UI ASSETS/HUD/Hud Shield Stamina Icon.png": Vector2i(64, 64),
	}
	for path in expected_assets:
		var tex := load(path) as Texture2D
		_expect(tex != null, "Generated Tank block asset should load: %s" % path)
		if tex != null:
			var exp_size: Vector2i = expected_assets[path]
			_expect(
				tex.get_width() == exp_size.x and tex.get_height() == exp_size.y,
				"Asset %s dimensions should be %dx%d (got %dx%d)" % [path, exp_size.x, exp_size.y, tex.get_width(), tex.get_height()]
			)

	# 2. Verify 'block' input action exists in InputMap
	_expect(InputMap.has_action("block"), "Project InputMap should define the 'block' action.")

	# 3. Verify AudioManager has all 4 shield SFX registered
	var audio := root.get_node_or_null("AudioManager") as GameAudioManager
	if audio != null:
		for sfx_key in ["shield_raise", "shield_block", "shield_perfect_block", "shield_guard_break"]:
			_expect(GameAudioManager.EFFECT_PATHS.has(sfx_key), "AudioManager should register SFX: %s" % sfx_key)

	# 4. Instantiate player scene in a test arena container
	var arena := Node2D.new()
	arena.name = "TestArena"
	root.add_child(arena)

	var player_scene := load("res://scenes/actors/player.tscn") as PackedScene
	var hud_scene := load("res://scenes/ui/hud.tscn") as PackedScene
	_expect(player_scene != null and hud_scene != null, "Player and HUD scenes should load.")
	if player_scene == null or hud_scene == null:
		return

	var hud := hud_scene.instantiate() as CanvasLayer
	arena.add_child(hud)
	var player := player_scene.instantiate() as RunnerController
	arena.add_child(player)
	await process_frame

	var touch_controls := hud.call("get_touch_controls") as TouchControls
	player.block_state_changed.connect(Callable(hud, "set_block_state"))
	var empty_skills: Array[String] = ["", "", ""]

	# 5. Non-Tank class cannot block and hides Tank Guard HUD / Block button
	player.configure({"player_class": "swordsman", "max_health": 80, "attack_damage": 10}, touch_controls)
	hud.call("set_class_loadout", "swordsman", empty_skills, {})
	await process_frame
	_expect(not player.can_block(), "Swordsman should not be able to shield-block.")
	_expect(not player.start_block(), "start_block() should return false for non-Tank classes.")
	var guard_panel := hud.find_child("TankGuardPanel", true, false) as Panel
	_expect(guard_panel != null and not guard_panel.visible, "Tank guard stamina panel should stay hidden for non-Tank classes.")

	# 6. Tank class configures all 4 block animations and shows Guard HUD + Touch Block button
	player.configure({"player_class": "tank", "max_health": 120, "attack_damage": 8}, touch_controls)
	hud.call("set_class_loadout", "tank", empty_skills, {})
	await process_frame
	_expect(player.can_block(), "Tank class should support shield blocking.")
	_expect(guard_panel != null and guard_panel.visible, "Tank guard stamina panel should be visible for Tank.")
	_expect(touch_controls.get_action_centers().has("block"), "TouchControls should expose the 'block' button for Tank.")

	var anim_sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	for anim_name in [&"block_start", &"block_hold", &"block_walk", &"block_impact"]:
		_expect(
			anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation(anim_name),
			"Tank SpriteFrames should include animation: %s" % String(anim_name)
		)

	# 7. Perfect Block negates 100% damage and plays block_impact
	var hp_before := player.health
	_expect(player.start_block(), "Tank should raise shield via start_block().")
	_expect(player.is_blocking(), "Tank should report is_blocking() == true.")
	_expect(anim_sprite.animation == &"block_start", "Raising shield should play block_start animation.")

	player._invulnerability_time = 0.0
	player.take_damage(25)
	_expect(player.health == hp_before, "Perfect block should negate 100% of enemy attack damage.")
	_expect(anim_sprite.animation == &"block_impact", "Blocking an enemy attack should play block_impact animation.")
	_expect(player.get_block_stamina() >= 99.0, "Perfect block should not drain guard stamina.")

	# 8. Standard Block (after perfect window) negates 100% damage and drains guard stamina
	player._block_perfect_time = 0.0
	player._invulnerability_time = 0.0
	var stam_before := player.get_block_stamina()
	player.take_damage(15)
	_expect(player.health == hp_before, "Standard shield block should negate 100% of enemy attack damage.")
	_expect(player.get_block_stamina() < stam_before, "Standard block should drain guard stamina on hit.")

	# 9. Tank can basic attack while holding Shield Block without dropping guard
	var enemy_scene := load("res://scenes/actors/basic_enemy.tscn") as PackedScene
	_expect(enemy_scene != null, "Basic enemy scene should load for shield-attack test.")
	if enemy_scene != null:
		var enemy := enemy_scene.instantiate() as FacilityEnemy
		arena.add_child(enemy)
		await process_frame
		enemy.set_physics_process(false)
		enemy.max_health = 300
		enemy.health = 300
		player.global_position = Vector2(300.0, 300.0)
		enemy.global_position = Vector2(370.0, 300.0)
		player._block_stamina = 100.0
		player._block_guard_break_time = 0.0
		player._block_perfect_time = 0.0
		player._invulnerability_time = 0.0
		player._basic_attack_cooldown = 0.0
		player._weapon_cooldowns[&"dungeon_edge"] = 0.0
		player.set_touch_block_held(true)
		player.set_touch_attack_held(true)
		var enemy_hp_before := enemy.health
		var tank_hp_before := player.health
		var tank_windup := float(ClassSkillCatalog.get_class_def("tank")["attack_windup"])
		# Step 1: physics_process raises block AND starts basic attack simultaneously
		player._physics_process(0.02)
		_expect(player.is_blocking(), "Tank should stay blocking when holding block and basic-attacking simultaneously.")
		# Enemy strikes Tank mid-swing while Tank is blocking: shield absorbs 100% AND swing is not cancelled!
		player._invulnerability_time = 0.0
		player.take_damage(15)
		_expect(player.health == tank_hp_before, "Tank shield should still block 100% damage while mid-basic-attack.")
		_expect(player.is_blocking(), "Tank should remain blocking after absorbing a non-breaking hit during basic attack.")
		# Finish windup so the Tank's basic attack lands while still blocking
		player._physics_process(tank_windup + 0.02)
		_expect(
			enemy.health == enemy_hp_before - player.attack_damage,
			"Tank basic attack while blocking should deal full %d damage to enemy (hp %d -> %d)." % [player.attack_damage, enemy_hp_before, enemy.health]
		)
		_expect(player.is_blocking(), "Tank should still be blocking after landing its basic attack.")
		player.set_touch_attack_held(false)
		player.set_touch_block_held(false)
		enemy.queue_free()
		await process_frame

	# 10. Repeated heavy blows trigger Guard Break while still blocking the breaking hit
	player._block_stamina = 10.0
	player._block_perfect_time = 0.0
	player._invulnerability_time = 0.0
	if not player.is_blocking():
		player.start_block()
	player.take_damage(30)
	_expect(player.health == hp_before, "The guard-breaking hit should still be absorbed by the shield.")
	_expect(not player.is_blocking(), "Guard break should drop the active block stance.")
	_expect(player.is_guard_broken(), "Guard break should set is_guard_broken() == true.")
	_expect(not player.start_block(), "Tank should not be able to raise shield while guard-broken.")

	arena.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: %s" % message)
