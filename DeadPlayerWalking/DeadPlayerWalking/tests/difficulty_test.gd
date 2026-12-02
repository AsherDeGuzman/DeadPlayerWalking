extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var backup_path := "user://dead_player_walking_diff_test_backup.cfg"
	var had_existing_save := FileAccess.file_exists(PersistentRunManager.SAVE_PATH)
	if had_existing_save:
		var existing := FileAccess.get_file_as_bytes(PersistentRunManager.SAVE_PATH)
		var out := FileAccess.open(backup_path, FileAccess.WRITE)
		if out != null:
			out.store_buffer(existing)
			out.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PersistentRunManager.SAVE_PATH))

	await _execute_assertions()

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
		push_error("Difficulty feature tests failed.")
		quit(1)
	else:
		print("ALL DIFFICULTY FEATURE TESTS PASSED!")
		quit(0)


func _execute_assertions() -> void:
	# 1. Verify all generated difficulty assets load cleanly
	for asset_path in [
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Easy.png",
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Medium.png",
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Hard.png",
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Insane.png",
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Lock Seal.png",
		"res://ASSETS/UI ASSETS/Difficulty/Difficulty — Cleared Crown.png",
		"res://ASSETS/UI ASSETS/Difficulty/Banner — Difficulty Ascension.png",
	]:
		var tex := load(asset_path) as Texture2D
		_expect(tex != null, "Generated difficulty asset should load: %s" % asset_path)

	# 2. Verify DifficultyCatalog ordering and strict one-way ascension rules
	_expect(
		DifficultyCatalog.DIFFICULTY_ORDER == ["easy", "medium", "hard", "insane"],
		"DifficultyCatalog should define easy, medium, hard, insane in ascending order."
	)
	_expect(DifficultyCatalog.can_ascend("easy", "medium"), "easy -> medium should be a valid ascension.")
	_expect(DifficultyCatalog.can_ascend("easy", "insane"), "easy -> insane should be a valid ascension.")
	_expect(not DifficultyCatalog.can_ascend("medium", "easy"), "Reverting medium -> easy must be rejected.")
	_expect(not DifficultyCatalog.can_ascend("hard", "medium"), "Reverting hard -> medium must be rejected.")
	_expect(not DifficultyCatalog.can_ascend("insane", "hard"), "Reverting insane -> hard must be rejected.")
	_expect(not DifficultyCatalog.can_ascend("hard", "hard"), "Same-tier transition must be rejected.")

	# 3. Verify mob & boss base stat scaling across all four difficulties
	var enemy_scene := load("res://scenes/actors/basic_enemy.tscn") as PackedScene
	var boss_scene := load("res://scenes/dungeon/boss.tscn") as PackedScene
	var player_scene := load("res://scenes/actors/player.tscn") as PackedScene
	var skeleton_arch := load("res://resources/enemies/skeleton_warrior.tres") as EnemyArchetype
	_expect(enemy_scene != null and boss_scene != null and player_scene != null and skeleton_arch != null, "Actor scenes and archetype should load.")

	var dummy_player := player_scene.instantiate() as RunnerController
	root.add_child(dummy_player)
	await process_frame

	var mob_hp: Dictionary = {}
	var mob_dmg: Dictionary = {}
	var mob_spd: Dictionary = {}
	var boss_hp: Dictionary = {}
	var boss_dmg: Dictionary = {}
	var final_hp: Dictionary = {}
	var final_dmg: Dictionary = {}

	for diff_id in DifficultyCatalog.DIFFICULTY_ORDER:
		var enemy := enemy_scene.instantiate() as FacilityEnemy
		root.add_child(enemy)
		enemy.configure_archetype(skeleton_arch)
		enemy.configure_player(dummy_player)
		enemy.configure_for_floor(1, 0, diff_id)
		mob_hp[diff_id] = enemy.max_health
		mob_dmg[diff_id] = enemy.attack_damage
		mob_spd[diff_id] = enemy.movement_speed
		enemy.queue_free()

		var mini_boss := boss_scene.instantiate() as DungeonBoss
		root.add_child(mini_boss)
		mini_boss.configure(dummy_player, {}, false, 1, &"frost_matriarch", diff_id)
		boss_hp[diff_id] = mini_boss.max_health
		boss_dmg[diff_id] = mini_boss.attack_damage
		mini_boss.queue_free()

		var warden := boss_scene.instantiate() as DungeonBoss
		root.add_child(warden)
		warden.configure(dummy_player, {}, true, 10, &"hollow_warden", diff_id)
		final_hp[diff_id] = warden.max_health
		final_dmg[diff_id] = warden.attack_damage
		warden.queue_free()

	dummy_player.queue_free()
	await process_frame

	_expect(
		int(mob_hp["easy"]) < int(mob_hp["medium"])
		and int(mob_hp["medium"]) < int(mob_hp["hard"])
		and int(mob_hp["hard"]) < int(mob_hp["insane"]),
		"Ordinary mob HP should strictly increase with difficulty: %s" % str(mob_hp)
	)
	_expect(
		int(mob_dmg["easy"]) < int(mob_dmg["medium"])
		and int(mob_dmg["medium"]) < int(mob_dmg["hard"])
		and int(mob_dmg["hard"]) < int(mob_dmg["insane"]),
		"Ordinary mob damage should strictly increase with difficulty: %s" % str(mob_dmg)
	)
	_expect(
		float(mob_spd["easy"]) < float(mob_spd["medium"])
		and float(mob_spd["medium"]) < float(mob_spd["hard"])
		and float(mob_spd["hard"]) < float(mob_spd["insane"]),
		"Ordinary mob speed should strictly increase with difficulty: %s" % str(mob_spd)
	)
	_expect(
		int(boss_hp["easy"]) < int(boss_hp["medium"])
		and int(boss_hp["medium"]) < int(boss_hp["hard"])
		and int(boss_hp["hard"]) < int(boss_hp["insane"]),
		"Mini-boss HP should strictly increase with difficulty: %s" % str(boss_hp)
	)
	_expect(
		int(final_hp["easy"]) < int(final_hp["medium"])
		and int(final_hp["medium"]) < int(final_hp["hard"])
		and int(final_hp["hard"]) < int(final_hp["insane"])
		and int(final_dmg["easy"]) < int(final_dmg["insane"]),
		"Final boss HP & damage should strictly increase with difficulty: HP=%s DMG=%s" % [str(final_hp), str(final_dmg)]
	)

	# 4. Instantiate Main scene & test Player Creation UI with Difficulty Selection
	var main_scene := load("res://scenes/core/main.tscn") as PackedScene
	_expect(main_scene != null, "Main scene should load cleanly.")
	if main_scene == null:
		return
	var main := main_scene.instantiate() as Control
	root.add_child(main)
	await process_frame

	var manager := main.get_node("RunManager") as PersistentRunManager
	var profile_username := main.get_node("ProfileLayer/ProfileRoot/Card/UsernameInput") as LineEdit
	var create_btn := main.get_node("ProfileLayer/ProfileRoot/Card/CreateProfile") as Button
	profile_username.text = "DiffHero"
	create_btn.emit_signal("pressed")
	await process_frame

	var picker_layer := main.get("_class_picker_layer") as CanvasLayer
	_expect(picker_layer != null, "Player creation modal should open.")
	for diff_id in DifficultyCatalog.DIFFICULTY_ORDER:
		_expect(
			picker_layer.find_child("ChooseDifficulty_%s" % diff_id, true, false) != null,
			"Player creation modal should offer ChooseDifficulty_%s." % diff_id
		)
	_expect(
		picker_layer.find_child("DifficultyLockNote", true, false) != null,
		"Player creation modal should display the irreversible difficulty lock notice."
	)

	# Pick EASY difficulty and SWORDSMAN class
	var pick_easy := picker_layer.find_child("ChooseDifficulty_easy", true, false) as Button
	pick_easy.emit_signal("pressed")
	await process_frame
	picker_layer = main.get("_class_picker_layer") as CanvasLayer
	var choose_sw := picker_layer.find_child("ChooseClass_swordsman", true, false) as Button
	choose_sw.emit_signal("pressed")
	await process_frame

	_expect(manager.get_difficulty() == "easy", "New profile created on Easy should persist difficulty == easy.")
	_expect(not manager.can_ascend_difficulty(), "Player should not be able to ascend before clearing their difficulty.")
	_expect(not manager.ascend_difficulty("medium"), "ascend_difficulty should fail before clearing Easy.")

	# Verify Title Screen shows Difficulty Crest & Locked Seal
	var title_root := main.get("_screen_root") as Control
	_expect(
		title_root.find_child("TitleDifficultyCrest", true, false) != null
		and title_root.find_child("TitleDifficultyLockSeal", true, false) != null,
		"Title screen should show the locked difficulty crest and seal."
	)

	# 5. Start a run on Easy -> verify room mobs & HUD reflect Easy
	manager.mark_entry_tutorial_completed()
	main.call("_start_run")
	await process_frame
	var stage := main.get("_stage") as Level01Controller
	var hud := stage.get_node("HUD") as CanvasLayer
	var hud_diff_val := hud.find_child("DifficultyValue", true, false) as Label
	var room1 := stage.get_current_room()
	var room_enemy := room1.get_node("Enemies/Enemy01") as FacilityEnemy
	_expect(
		hud_diff_val != null and hud_diff_val.text == "EASY",
		"HUD should display active difficulty EASY during gameplay."
	)
	_expect(
		room_enemy.difficulty_id == "easy" and room_enemy.max_health == int(mob_hp["easy"]),
		"Spawned room enemies should use Easy base stat scaling."
	)

	# 6. Clear Easy difficulty -> verify Difficulty Cleared & Ascension Prompt opens!
	stage.call("_finish_run", true)
	await process_frame
	await process_frame

	_expect(manager.has_cleared_difficulty("easy"), "Completing a run on Easy should mark Easy as cleared.")
	_expect(manager.can_ascend_difficulty(), "After clearing Easy, player should be able to ascend.")

	var asc_layer := main.get("_difficulty_ascension_layer") as CanvasLayer
	_expect(asc_layer != null, "Clearing Easy should automatically open the Difficulty Cleared & Ascension prompt.")
	_expect(asc_layer.find_child("AscendOption_easy", true, false) == null, "Prompt must NOT offer the already-cleared/lower Easy tier.")
	_expect(
		asc_layer.find_child("AscendOption_medium", true, false) != null
		and asc_layer.find_child("AscendOption_hard", true, false) != null
		and asc_layer.find_child("AscendOption_insane", true, false) != null,
		"Prompt after clearing Easy should offer Medium, Hard, and Insane higher difficulties."
	)
	_expect(
		asc_layer.find_child("AscendContinueButton", true, false) != null
		and asc_layer.find_child("StopAfterClearButton", true, false) != null,
		"Prompt should let player choose Continue & Ascend or Do Not Continue."
	)

	# 7. Test "Do Not Continue (Main Menu)" -> returns to title with Ascend button available
	var stop_btn := asc_layer.find_child("StopAfterClearButton", true, false) as Button
	stop_btn.emit_signal("pressed")
	await process_frame
	_expect(
		str(main.get("_current_menu_screen")) == "title"
		and main.get("_difficulty_ascension_layer") == null,
		"Choosing Do Not Continue should close the prompt and return to the Main Menu."
	)
	title_root = main.get("_screen_root") as Control
	var title_asc_btn := title_root.find_child("TitleAscendDifficultyButton", true, false) as Button
	_expect(title_asc_btn != null, "Title screen should expose ASCEND button when current difficulty is cleared.")

	# 8. Open Ascension prompt from Title, pick HARD, and confirm irreversible ascension
	title_asc_btn.emit_signal("pressed")
	await process_frame
	asc_layer = main.get("_difficulty_ascension_layer") as CanvasLayer
	var pick_hard := asc_layer.find_child("AscendOption_hard", true, false) as Button
	pick_hard.emit_signal("pressed")
	await process_frame
	var confirm_asc := asc_layer.find_child("AscendContinueButton", true, false) as Button
	confirm_asc.emit_signal("pressed")
	await process_frame

	_expect(manager.get_difficulty() == "hard", "Ascending to Hard should update profile difficulty to hard.")
	_expect(not manager.ascend_difficulty("easy"), "Cannot revert from Hard back to Easy.")
	_expect(not manager.ascend_difficulty("medium"), "Cannot revert from Hard back to Medium.")
	_expect(not manager.can_ascend_difficulty(), "Cannot ascend past Hard until Hard itself is cleared.")

	# 9. Start a run on Hard -> verify room mobs & HUD reflect Hard
	main.call("_start_run")
	await process_frame
	stage = main.get("_stage") as Level01Controller
	hud = stage.get_node("HUD") as CanvasLayer
	hud_diff_val = hud.find_child("DifficultyValue", true, false) as Label
	var hard_room := stage.get_current_room()
	var hard_enemy := hard_room.get_node("Enemies/Enemy01") as FacilityEnemy
	_expect(
		hud_diff_val != null and hud_diff_val.text == "HARD" and hard_enemy.max_health == int(mob_hp["hard"]),
		"After ascending to Hard, gameplay HUD and mob stats should scale to Hard."
	)

	# 10. Clear Hard -> verify only Insane is offered -> ascend to Insane -> clear Insane
	stage.call("_finish_run", true)
	await process_frame
	await process_frame
	asc_layer = main.get("_difficulty_ascension_layer") as CanvasLayer
	_expect(
		asc_layer != null
		and asc_layer.find_child("AscendOption_insane", true, false) != null
		and asc_layer.find_child("AscendOption_hard", true, false) == null
		and asc_layer.find_child("AscendOption_medium", true, false) == null,
		"Clearing Hard should only offer Insane as a higher difficulty."
	)
	(asc_layer.find_child("AscendContinueButton", true, false) as Button).emit_signal("pressed")
	await process_frame
	_expect(manager.get_difficulty() == "insane", "Ascending from Hard should lock difficulty to insane.")
	_expect(not manager.ascend_difficulty("hard"), "Cannot revert from Insane back to Hard.")

	# Run & clear Insane -> verify mastery prompt with Continue / Do Not Continue
	main.call("_start_run")
	await process_frame
	stage = main.get("_stage") as Level01Controller
	stage.call("_finish_run", true)
	await process_frame
	await process_frame
	asc_layer = main.get("_difficulty_ascension_layer") as CanvasLayer
	_expect(
		asc_layer != null
		and asc_layer.find_child("InsaneMasteryBox", true, false) != null
		and asc_layer.find_child("ContinueInsaneButton", true, false) != null
		and asc_layer.find_child("StopAfterClearButton", true, false) != null,
		"Clearing Insane should display the Insane Mastery prompt with Continue and Do Not Continue options."
	)
	_expect(not manager.can_ascend_difficulty(), "No higher difficulty exists above Insane.")

	# Verify persistence across a fresh RunManager reload from disk
	var reloaded_mgr := PersistentRunManager.new()
	root.add_child(reloaded_mgr)
	await process_frame
	_expect(reloaded_mgr.select_profile("DiffHero"), "Saved difficulty profile should reload cleanly from disk.")
	_expect(
		reloaded_mgr.get_difficulty() == "insane"
		and reloaded_mgr.has_cleared_difficulty("easy")
		and reloaded_mgr.has_cleared_difficulty("hard")
		and reloaded_mgr.has_cleared_difficulty("insane"),
		"Reloaded profile should preserve ascended difficulty and cleared difficulty history."
	)
	reloaded_mgr.queue_free()

	main.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("ASSERTION FAILED: %s" % message)
	else:
		print("  [PASS] %s" % message)
