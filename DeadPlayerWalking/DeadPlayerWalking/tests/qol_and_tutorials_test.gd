extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	# Back up any existing save so this test leaves user data untouched
	var backup_path := "user://dead_player_walking_qol_test_backup.cfg"
	var had_existing_save := FileAccess.file_exists(PersistentRunManager.SAVE_PATH)
	if had_existing_save:
		var existing := FileAccess.get_file_as_bytes(PersistentRunManager.SAVE_PATH)
		var out := FileAccess.open(backup_path, FileAccess.WRITE)
		if out != null:
			out.store_buffer(existing)
			out.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PersistentRunManager.SAVE_PATH))

	await _execute_assertions()

	# Restore original save file
	if had_existing_save and FileAccess.file_exists(backup_path):
		var saved_bytes := FileAccess.get_file_as_bytes(backup_path)
		var restore := FileAccess.open(PersistentRunManager.SAVE_PATH, FileAccess.WRITE)
		if restore != null:
			restore.store_buffer(saved_bytes)
			restore.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
	elif not had_existing_save and FileAccess.file_exists(PersistentRunManager.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PersistentRunManager.SAVE_PATH))

	if _failed:
		push_error("QoL & Tutorials test failed.")
		quit(1)
	else:
		print("ALL QOL & TUTORIAL TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	# 0. Verify Fullscreen + Expand stretch settings in ProjectSettings
	_expect(
		int(ProjectSettings.get_setting("display/window/size/mode", 0)) == 3,
		"Game should launch in Fullscreen mode (display/window/size/mode == 3)."
	)
	_expect(
		str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items"
		and str(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "expand",
		"Window stretch should use canvas_items + expand so maximizing occupies all available screen space."
	)

	# 1. Verify all newly generated PNG assets load cleanly (Turn 1 + Turn 2)
	for asset_path in [
		"res://ASSETS/UI ASSETS/Menus/Icon — Forge Lock.png",
		"res://ASSETS/UI ASSETS/Menus/Icon — Forge Unlocked Seal.png",
		"res://ASSETS/UI ASSETS/HUD/Hud Exit Arrow.png",
		"res://ASSETS/UI ASSETS/HUD/Hud Notification Pip.png",
		"res://ASSETS/UI ASSETS/Tutorials/Tutorial — Forge Skills Equipment.png",
		"res://ASSETS/UI ASSETS/Tutorials/Tutorial — Previous Self Revival.png",
		"res://ASSETS/UI ASSETS/Classes/chibi_swordsman.png",
		"res://ASSETS/UI ASSETS/Classes/chibi_marksman.png",
		"res://ASSETS/UI ASSETS/Classes/chibi_tank.png",
		"res://ASSETS/UI ASSETS/Classes/chibi_mage.png",
		"res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 01 — Warden Shattered.png",
		"res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 02 — Echoes Freed.png",
		"res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 03 — Dawn Beyond the Abyss.png",
	]:
		var tex := load(asset_path) as Texture2D
		_expect(tex != null, "Generated asset should load: %s" % asset_path)

	var main_scene := load("res://scenes/core/main.tscn") as PackedScene
	_expect(main_scene != null, "Main scene should load without errors.")
	if main_scene == null:
		return

	var main := main_scene.instantiate() as Control
	root.add_child(main)
	await process_frame

	var manager := main.get_node("RunManager") as PersistentRunManager
	_expect(manager != null, "RunManager should exist.")

	# 2. Card-based Character Roster + Create New Character modal with Chibi Icons
	var profile_root := main.get_node("ProfileLayer/ProfileRoot") as Control
	var create_new_btn := profile_root.find_child("CreateNewCharacterButton", true, false) as Button
	_expect(create_new_btn != null, "Character roster should expose CreateNewCharacterButton.")
	create_new_btn.emit_signal("pressed")
	await process_frame

	var class_picker_layer := main.get("_class_picker_layer") as CanvasLayer
	_expect(class_picker_layer != null, "Create New Character modal should open.")
	for cid in ClassSkillCatalog.CLASS_ORDER:
		var chibi_ico := class_picker_layer.find_child("ChibiClassIcon_%s" % cid, true, false) as TextureRect
		_expect(chibi_ico != null and chibi_ico.texture != null, "Create modal should display Chibi icon for %s." % cid)

	var name_input := class_picker_layer.find_child("CreateCharacterNameInput", true, false) as LineEdit
	_expect(name_input != null, "Create modal should include CreateCharacterNameInput.")
	name_input.text = "FreshHero"
	var choose_sw := class_picker_layer.find_child("ChooseClass_swordsman", true, false) as Button
	_expect(choose_sw != null, "Swordsman class choice button should exist.")
	choose_sw.emit_signal("pressed")
	await process_frame

	# Verify Title Screen shows the character's Chibi Class Portrait on both SurvivorStatusCard & ProfileButton
	var title_root_check := main.get("_screen_root") as Control
	var survivor_chibi := title_root_check.find_child("SurvivorChibiPortrait", true, false) as TextureRect
	var profile_btn := main.get("_profile_button") as Button
	_expect(
		survivor_chibi != null and survivor_chibi.texture != null and profile_btn != null and profile_btn.icon != null,
		"Title screen status card and switch-character button should display the active class's chibi portrait."
	)

	# Return to Character Roster -> create a second Mage character -> verify both Character Cards render with chibi portraits, then delete second and play FreshHero
	profile_btn.emit_signal("pressed")
	await process_frame
	var card_fresh := profile_root.find_child("CharacterCard_FreshHero", true, false) as Panel
	_expect(
		card_fresh != null and card_fresh.find_child("ChibiPortrait", true, false) != null,
		"Character roster should render a card with ChibiPortrait for FreshHero."
	)
	var create_btn_2 := profile_root.find_child("CreateNewCharacterButton", true, false) as Button
	create_btn_2.emit_signal("pressed")
	await process_frame
	var picker_2 := main.get("_class_picker_layer") as CanvasLayer
	(picker_2.find_child("CreateCharacterNameInput", true, false) as LineEdit).text = "NovaMage"
	(picker_2.find_child("ChooseClass_mage", true, false) as Button).emit_signal("pressed")
	await process_frame
	profile_btn.emit_signal("pressed")
	await process_frame
	_expect(
		profile_root.find_child("CharacterCard_FreshHero", true, false) != null
		and profile_root.find_child("CharacterCard_NovaMage", true, false) != null,
		"Character roster should display cards for every created character."
	)
	var del_mage := profile_root.find_child("DeleteCharacter_NovaMage", true, false) as Button
	_expect(del_mage != null, "Each character card should expose a Delete button.")
	del_mage.emit_signal("pressed")
	await process_frame
	var confirm_del := main.get("_profile_delete_confirm_button") as Button
	_expect(confirm_del != null, "Delete confirmation dialog should expose Confirm button.")
	confirm_del.emit_signal("pressed")
	await process_frame
	_expect(
		profile_root.find_child("CharacterCard_NovaMage", true, false) == null,
		"Deleting a character from its card should remove it from the roster."
	)
	var play_fresh := profile_root.find_child("PlayCharacter_FreshHero", true, false) as Button
	_expect(play_fresh != null, "FreshHero card should expose a Play button.")
	play_fresh.emit_signal("pressed")
	await process_frame

	# 3. Verify Forge, Skills & Loadout, and Gacha are LOCKED upon player creation
	_expect(not manager.is_forge_unlocked(), "Forge/Gacha/Loadout should be locked on newly created profile.")
	_expect(not manager.forge_tutorial_completed, "Forge tutorial should start uncompleted.")
	_expect(not manager.echo_revival_tutorial_completed, "Echo revival tutorial should start uncompleted.")
	_expect(not manager.purchase_upgrade("health"), "purchase_upgrade should fail while Forge is locked.")
	manager.souls = 10
	_expect(manager.pull_gacha(1).is_empty(), "pull_gacha should fail while Forge is locked.")
	manager.souls = 0

	var title_root := main.get("_screen_root") as Control
	var upg_btn := _find_button_containing(title_root, "PERMANENT UPGRADES")
	var skills_btn := _find_button_containing(title_root, "SKILLS")
	var gacha_btn := _find_button_containing(title_root, "GACHA")
	_expect(
		upg_btn != null and upg_btn.disabled and upg_btn.find_child("LockIcon", true, false) != null,
		"Permanent Upgrades button should be disabled with a lock icon before first death."
	)
	_expect(
		skills_btn != null and skills_btn.disabled and skills_btn.find_child("LockIcon", true, false) != null,
		"Skills & Loadout button should be disabled with a lock icon before first death."
	)
	_expect(
		gacha_btn != null and gacha_btn.disabled and gacha_btn.find_child("LockIcon", true, false) != null,
		"Soul Gacha button should be disabled with a lock icon before first death."
	)
	_expect(
		title_root.find_child("SanctumLockNotice", true, false) != null,
		"Title screen should display the Sanctum Sealed notice explaining how to unlock."
	)

	# Direct navigation calls should also refuse to open locked windows
	main.call("_show_skills_window", "menu")
	await process_frame
	_expect(str(main.get("_current_menu_screen")) == "title", "Locked Skills window should redirect to title.")
	main.call("_show_gacha_window", "menu")
	await process_frame
	_expect(str(main.get("_current_menu_screen")) == "title", "Locked Gacha window should redirect to title.")
	main.call("_show_workshop", false, 0, false)
	await process_frame
	_expect(str(main.get("_current_menu_screen")) == "title", "Locked Workshop should redirect to title.")

	# 4. Enter first run (complete entry tutorial -> begin run 1)
	manager.mark_entry_tutorial_completed()
	main.call("_start_run")
	await process_frame
	var stage := main.get("_stage") as Level01Controller
	_expect(stage != null and stage.visible, "Run 1 should start cleanly.")
	var hud := stage.get_node("HUD") as CanvasLayer
	var lock1 := hud.find_child("SkillLockIcon1", true, false) as TextureRect
	var enemy_pill := hud.find_child("EnemyCounterPill", true, false) as Panel
	_expect(lock1 != null and lock1.visible, "HUD skill slots should show lock icons during Run 1 before first death.")
	_expect(enemy_pill != null and enemy_pill.visible, "HUD should display remaining enemy counter pill during combat.")

	# Test floating damage popup on enemy + player damage/heal popup
	var room1 := stage.get_current_room()
	var enemy1 := room1.get_node("Enemies/Enemy01") as FacilityEnemy
	enemy1.take_damage(10)
	await process_frame
	_expect(
		room1.get_node("Enemies").find_child("DamagePopup", true, false) != null,
		"Damaging an enemy should spawn a floating DamagePopup."
	)
	var player := stage.get_node("Player") as RunnerController
	player.take_damage(5)
	await process_frame
	_expect(
		player.find_child("PickupPopup", true, false) != null,
		"Player taking damage should spawn a floating damage popup."
	)

	# 5. Die on Run 1 -> verify Forge/Gacha/Loadout UNLOCK and Skills & Equipment tutorial auto-starts!
	player.global_position = room1.to_global(Vector2(520.0, 420.0))
	player.take_damage(9999)
	# Force finish if death animation is playing
	if manager.run_active:
		stage.call("_finish_run", false)
	await process_frame
	await process_frame

	_expect(manager.is_forge_unlocked(), "Dying on Run 1 should unlock Forge, Skills & Loadout, and Soul Gacha.")
	_expect(manager.did_last_run_unlock_forge(), "did_last_run_unlock_forge() should be true immediately after Run 1 death.")
	_expect(manager.get_echo_records().size() == 1, "Run 1 death should record the first Previous Self echo.")

	# Skills & Equipment tutorial should have auto-launched on the post-death Forge screen!
	_expect(
		str(main.get("_guided_tutorial_kind")) == "forge",
		"The Skills & Equipment tutorial should launch automatically upon first entering the unlocked Forge."
	)
	var guided_root := main.get("_guided_tutorial_root") as Control
	_expect(
		guided_root != null and guided_root.find_child("GuidedIllustration", true, false) != null,
		"Step 1 of the Skills & Equipment tutorial should display the generated Forge illustration."
	)

	# Advance through all 6 steps of the Skills & Equipment tutorial
	var seen_screens: Dictionary = {}
	for step_i in range(6):
		seen_screens[str(main.get("_current_menu_screen"))] = true
		var next_btn := (main.get("_guided_tutorial_root") as Control).find_child("GuidedNextButton", true, false) as Button
		_expect(next_btn != null, "Forge tutorial step %d should expose GuidedNextButton." % (step_i + 1))
		next_btn.emit_signal("pressed")
		await process_frame

	_expect(
		seen_screens.has("workshop") and seen_screens.has("gacha") and seen_screens.has("skills"),
		"The Skills & Equipment tutorial should guide through Workshop, Soul Gacha, and Skills & Loadout."
	)
	_expect(manager.forge_tutorial_completed, "Completing the Forge tutorial should persist forge_tutorial_completed.")
	_expect(str(main.get("_guided_tutorial_kind")).is_empty(), "Guided tutorial overlay should close upon completion.")

	# Verify Gacha rates, costs, Auto-Equip, and Stat Upgrades now work!
	_expect(ClassSkillCatalog.GACHA_SINGLE_COST == 5, "1x Gacha pull should cost 5 Souls.")
	_expect(ClassSkillCatalog.GACHA_MULTI_COST == 50, "10x Gacha pull should cost 50 Souls.")
	_expect(int(ClassSkillCatalog.RARITY_WEIGHTS.get("legendary", 0)) == 1, "Legendary Gacha rate should be 1%.")
	manager.points = 200
	manager.souls = 4
	_expect(manager.purchase_upgrade("health"), "Stat upgrades should work once unlocked after first death.")
	_expect(manager.pull_gacha(1).is_empty(), "1x Gacha pull should require at least 5 Souls.")
	manager.souls = 55
	var single_res := manager.pull_gacha(1)
	_expect(single_res.size() == 1 and manager.souls == 50, "1x Gacha pull should succeed and deduct 5 Souls.")
	var gacha_res := manager.pull_gacha(10)
	_expect(gacha_res.size() == 10 and manager.souls == 0, "10x Gacha pull should succeed once unlocked and deduct 50 Souls.")
	_expect(manager.auto_equip_best_skills() >= 1, "Auto-Equip Best should equip unlocked skills.")

	# Verify Title Screen buttons are now UNLOCKED
	main.call("show_title_screen")
	await process_frame
	title_root = main.get("_screen_root") as Control
	upg_btn = _find_button_containing(title_root, "PERMANENT UPGRADES")
	skills_btn = _find_button_containing(title_root, "SKILLS & LOADOUT")
	gacha_btn = _find_button_containing(title_root, "SOUL GACHA")
	_expect(
		upg_btn != null and not upg_btn.disabled
		and skills_btn != null and not skills_btn.disabled
		and gacha_btn != null and not gacha_btn.disabled,
		"Title screen Upgrade, Skills, and Gacha buttons should all be unlocked after first death."
	)

	# 6. Start Run 2 -> First Previous Self revives in Floor 1 Room 1 -> Verify Previous Self Revival Tutorial!
	main.call("_start_run")
	await process_frame
	stage = main.get("_stage") as Level01Controller
	var room2 := stage.get_current_room()
	_expect(
		not room2.get_first_reviving_echo_info().is_empty(),
		"Run 2 Floor 1 Room 1 should spawn the reviving Previous Self from Run 1's death."
	)
	# Wait for the 0.42s observation timer so the player sees the revival and the tutorial triggers
	await create_timer(0.55).timeout
	await process_frame

	_expect(
		str(main.get("_guided_tutorial_kind")) == "echo_revival",
		"Seeing the first Previous Self revival should trigger the Previous Self tutorial."
	)
	_expect(paused, "The dungeon should pause while the Previous Self revival tutorial is displayed.")
	var echo_tut_root := main.get("_guided_tutorial_root") as Control
	var echo_desc := echo_tut_root.find_child("GuidedDescription", true, false) as Label if echo_tut_root != null else null
	_expect(
		echo_tut_root != null
		and echo_tut_root.find_child("GuidedFocusFrame", true, false) != null
		and echo_tut_root.find_child("GuidedIllustration", true, false) != null
		and echo_desc != null and echo_desc.text.contains("previous run"),
		"Previous Self tutorial should spotlight the reviving echo, show its artwork, and explain why it spawned."
	)

	# Advance both steps of the Echo Revival tutorial
	for _s in range(2):
		var e_next := (main.get("_guided_tutorial_root") as Control).find_child("GuidedNextButton", true, false) as Button
		_expect(e_next != null, "Echo revival tutorial should have GuidedNextButton.")
		e_next.emit_signal("pressed")
		await process_frame

	_expect(
		manager.echo_revival_tutorial_completed
		and not paused
		and str(main.get("_guided_tutorial_kind")).is_empty(),
		"Dismissing the Previous Self tutorial should mark it completed and resume gameplay."
	)

	# 7. Verify room-clear auto-magnetize & guidance indicator QoL
	var drop := room2.spawn_soul_drop(Vector2(220.0, 220.0), 1)
	room2.call("_unlock_exit")
	await process_frame
	_expect(bool(drop.get("_force_magnet")), "Clearing a room should auto-magnetize uncollected Souls.")
	stage.call("_update_cleared_room_guidance")
	var guidance_node := (stage.get_node("HUD") as CanvasLayer).find_child("GuidanceIndicator", true, false) as Control
	_expect(guidance_node != null and guidance_node.visible, "Clearing a room should show the chest/exit GuidanceIndicator.")

	# 8. Verify Floor 10 Hollow Warden defeat shatter VFX + animated Victory Finale cutscene!
	var stage_hud := stage.get_node("HUD") as CanvasLayer
	var floor_cutscene := stage_hud.find_child("FloorTransition", true, false) as FloorCutsceneController
	_expect(
		floor_cutscene != null and floor_cutscene.get_victory_finale_textures().size() == 3,
		"FloorCutsceneController should preload all 3 Floor 10 Victory Finale textures."
	)
	stage.set("_current_floor_number", 10)
	stage.call("_play_final_boss_defeat_sequence")
	await process_frame
	_expect(
		stage.find_child("FinalBossShatterVfx", true, false) != null,
		"Defeating the Floor 10 boss should spawn the in-world FinalBossShatterVfx shockwaves & freed souls."
	)
	# Wait for the 1.05s shatter climax to transition into the full-screen Victory Finale cutscene
	await create_timer(1.25).timeout
	await process_frame
	_expect(
		floor_cutscene.visible and bool(floor_cutscene.get("_is_playing_cutscene")),
		"After the shatter climax, the full-screen Floor 10 Victory Finale cutscene should play."
	)
	# Wait for intro curtain so skip unlocks, then verify skip cleanly finishes into Victory Run Summary!
	await create_timer(0.55).timeout
	stage_hud.call("request_skip_cutscene")
	await create_timer(0.25).timeout
	await process_frame
	await process_frame
	_expect(
		str(main.get("_last_outcome_text")) == "LEVEL COMPLETE"
		and str(main.get("_current_menu_screen")) == "workshop",
		"Completing or skipping the Floor 10 Victory Finale should finish the run as LEVEL COMPLETE on the Victory Summary."
	)

	# Clean up
	main.queue_free()
	await process_frame


func _find_button_containing(node: Node, needle: String) -> Button:
	if node == null:
		return null
	if node is Button and (node as Button).text.contains(needle):
		return node as Button
	for child in node.get_children():
		var found := _find_button_containing(child, needle)
		if found != null:
			return found
	return null


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("ASSERTION FAILED: %s" % message)
	else:
		print("  [PASS] %s" % message)
