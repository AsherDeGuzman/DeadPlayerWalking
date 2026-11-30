extends Control

const MENU_BACKGROUND_PATH := "res://ASSETS/UI ASSETS/Menus/Menu Backdrop — Title Sanctuary.png"
const WORKSHOP_BACKGROUND_PATH := "res://ASSETS/UI ASSETS/Menus/Menu Backdrop — Forge Workshop.png"
const DEFEAT_BACKGROUND_PATH := "res://ASSETS/UI ASSETS/Asset 48 — Death Screen Background.png"
const VICTORY_BACKGROUND_PATH := "res://ASSETS/UI ASSETS/Asset 49 — Victory Screen Background.png"
const PANEL_FRAME_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Panel Frame 9Slice.png")
const BTN_PRIMARY_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Button Primary 9Slice.png")
const BTN_SECONDARY_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Button Secondary 9Slice.png")
const BTN_HOVER_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Button Hover 9Slice.png")
const DIVIDER_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Ornamental Divider.png")
const TITLE_SIGIL_TEX := preload("res://ASSETS/UI ASSETS/Menus/Menu Title Sigil.png")
const UPGRADE_ICON_ATLAS := preload("res://ASSETS/UI ASSETS/Asset 46 — Upgrade screen icons.png")
const UPGRADE_ICON_REGIONS := {
	"health": Rect2(0.0, 0.0, 512.0, 512.0),
	"speed": Rect2(512.0, 0.0, 512.0, 512.0),
	"damage": Rect2(1024.0, 0.0, 512.0, 512.0),
	"dungeon_edge": Rect2(0.0, 512.0, 512.0, 512.0),
	"warden_crossbow": Rect2(512.0, 512.0, 512.0, 512.0),
}
const TUTORIAL_STEPS := [
	{
		"target": "health",
		"title": "HEALTH & SCRAP",
		"description": "Your HP is shown here. If it reaches zero, the run ends. Floor clears and run outcomes award scrap for permanent upgrades.",
	},
	{
		"target": "player",
		"title": "MOVE & ATTACK",
		"description": "Move with WASD / arrow keys. Press Space or STRIKE to attack; use skill keys 1, 2, and 3 for equipped-weapon abilities.",
	},
	{
		"target": "switch",
		"title": "CHOOSE YOUR WEAPON",
		"description": "Press Q or SWAP to switch between the Dungeon Edge sword and Warden Crossbow. Space attacks with your selected weapon.",
	},
	{
		"target": "dash",
		"title": "DASH TO DODGE",
		"description": "Shift / K or DASH gives a quick dodge with brief invulnerability. It recharges in 3 seconds; use it to escape attacks.",
	},
	{
		"target": "interact",
		"title": "HEAL WITH POTIONS",
		"description": "Collect a potion, then press E or USE to restore up to 25% of your max HP. You can carry several.",
	},
	{
		"target": "enemy",
		"title": "READ YOUR ENEMIES",
		"description": "Rooms mix close-range fighters and ranged archers. Watch their wind-up and dodge. Bosses mark area attacks before they land.",
	},
	{
		"target": "exit",
		"title": "CLEAR ROOMS & DESCEND",
		"description": "Defeat every enemy to unlock the exit. Reach it to descend through ten floors and face the final boss.",
	},
]

@onready var _run_manager: PersistentRunManager = $RunManager
@onready var _level: Level01Controller = $Level01
@onready var _tutorial_root: Control = $TutorialLayer/TutorialRoot
@onready var _tutorial_button: Button = $TutorialLayer/TutorialRoot/TutorialButton
@onready var _tutorial_panel: Control = $TutorialLayer/TutorialRoot/TutorialPanel
@onready var _tutorial_focus_frame: Panel = $TutorialLayer/TutorialRoot/TutorialPanel/FocusFrame
@onready var _tutorial_pointer_line: Line2D = $TutorialLayer/TutorialRoot/TutorialPanel/PointerLine
@onready var _tutorial_pointer_head: Polygon2D = $TutorialLayer/TutorialRoot/TutorialPanel/PointerHead
@onready var _tutorial_card: Control = $TutorialLayer/TutorialRoot/TutorialPanel/Card
@onready var _tutorial_step_counter: Label = $TutorialLayer/TutorialRoot/TutorialPanel/Card/StepCounter
@onready var _tutorial_step_progress: HBoxContainer = $TutorialLayer/TutorialRoot/TutorialPanel/Card/StepProgress
@onready var _tutorial_target_title: Label = $TutorialLayer/TutorialRoot/TutorialPanel/Card/TargetTitle
@onready var _tutorial_description: Label = $TutorialLayer/TutorialRoot/TutorialPanel/Card/Description
@onready var _tutorial_back_button: Button = $TutorialLayer/TutorialRoot/TutorialPanel/Card/BackToMenu
@onready var _tutorial_start_button: Button = $TutorialLayer/TutorialRoot/TutorialPanel/Card/StartRun
@onready var _profile_root: Control = $ProfileLayer/ProfileRoot
@onready var _profile_button: Button = $TutorialLayer/TutorialRoot/ProfileButton
@onready var _profile_selector: OptionButton = $ProfileLayer/ProfileRoot/Card/SavedProfiles
@onready var _profile_summary_label: Label = $ProfileLayer/ProfileRoot/Card/ProfileSummaryPanel/ProfileSummary
@onready var _profile_continue_button: Button = $ProfileLayer/ProfileRoot/Card/ContinueProfile
@onready var _profile_username: LineEdit = $ProfileLayer/ProfileRoot/Card/UsernameInput
@onready var _profile_create_button: Button = $ProfileLayer/ProfileRoot/Card/CreateProfile
@onready var _profile_status: Label = $ProfileLayer/ProfileRoot/Card/Status
@onready var _profile_delete_button: Button = $ProfileLayer/ProfileRoot/Card/DeleteProfile
@onready var _profile_delete_confirmation: Control = $ProfileLayer/ProfileRoot/DeleteConfirmation
@onready var _profile_delete_description: Label = $ProfileLayer/ProfileRoot/DeleteConfirmation/Card/Description
@onready var _profile_delete_cancel_button: Button = $ProfileLayer/ProfileRoot/DeleteConfirmation/Card/Cancel
@onready var _profile_delete_confirm_button: Button = $ProfileLayer/ProfileRoot/DeleteConfirmation/Card/Confirm

var _stage: Level01Controller
var _audio_manager: GameAudioManager
var _screen_layer: CanvasLayer
var _screen_root: Control
var _overlay_layer: CanvasLayer
var _is_between_runs := false
var _workshop_tab := "stats"
var _pause_layer: CanvasLayer
var _pause_root: Control
var _is_paused := false
var _settings_from_pause := false
var _tutorial_step := 0
var _tutorial_demo_active := false
var _tutorial_required_for_this_entry := false
var _tutorial_pips: Array[ColorRect] = []
var _last_outcome_text := ""
var _last_reward := 0
var _last_echo_recorded := false
var _return_to_menu_after_abandon := false
var _music_percent_label: Label
var _sfx_percent_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_level.visible = false
	_audio_manager = get_node("/root/AudioManager") as GameAudioManager
	_audio_manager.set_music_volume(_run_manager.music_volume)
	_audio_manager.set_sfx_volume(_run_manager.sfx_volume)
	_run_manager.run_finished.connect(_on_run_finished)
	_tutorial_button.pressed.connect(_show_tutorial)
	_tutorial_back_button.pressed.connect(_close_tutorial)
	_tutorial_start_button.pressed.connect(_advance_tutorial_step)
	_profile_button.pressed.connect(_show_profile_screen)
	_profile_continue_button.pressed.connect(_continue_selected_profile)
	_profile_create_button.pressed.connect(_create_profile)
	_profile_delete_button.pressed.connect(_show_profile_delete_confirmation)
	_profile_delete_cancel_button.pressed.connect(_cancel_profile_delete)
	_profile_delete_confirm_button.pressed.connect(_confirm_profile_delete)
	_profile_username.text_submitted.connect(_on_profile_name_submitted)
	_profile_selector.item_selected.connect(_on_profile_option_selected)
	_build_tutorial_progress_pips()
	get_viewport().size_changed.connect(_refresh_responsive_layout)
	_show_profile_screen()
	_refresh_responsive_layout()


func _build_tutorial_progress_pips() -> void:
	if _tutorial_step_progress == null:
		return
	_clear_control_children(_tutorial_step_progress)
	_tutorial_pips.clear()
	for _i in TUTORIAL_STEPS.size():
		var pip := ColorRect.new()
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pip.color = Color("2b1822")
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tutorial_step_progress.add_child(pip)
		_tutorial_pips.append(pip)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and _stage != null and not _is_between_runs:
		if _tutorial_demo_active:
			get_viewport().set_input_as_handled()
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()


func show_title_screen() -> void:
	_clear_stage()
	_clear_overlay()
	_clear_screen()
	_profile_root.visible = false
	_tutorial_panel.visible = false
	_tutorial_button.visible = true
	_profile_button.visible = true
	_profile_button.text = _run_manager.active_profile_name
	_profile_button.tooltip_text = "Switch player (%s)" % _run_manager.active_profile_name
	_is_between_runs = false
	_audio_manager.set_music_theme("menu")
	_create_screen_layer(MENU_BACKGROUND_PATH, 0.14)

	_add_title_frame()
	_add_title_emblem()
	_add_color_rect(_screen_root, "HeaderRule", Vector2(72, 74), Vector2(54, 3), Color("ff405a"))
	_add_label(
		_screen_root,
		"S U R V I V O R   R E C O R D   /   T E N   F L O O R S   B E L O W",
		Vector2(72, 46),
		Vector2(620, 26),
		13,
		Color("ff5d70")
	)
	var title_line_one := _add_label(
		_screen_root,
		"DEAD PLAYER",
		Vector2(68, 92),
		Vector2(660, 92),
		78,
		Color("f0e9df")
	)
	title_line_one.name = "TitleLineOne"
	title_line_one.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	title_line_one.add_theme_constant_override("shadow_offset_x", 3)
	title_line_one.add_theme_constant_override("shadow_offset_y", 4)

	var title_line_two := _add_label(
		_screen_root,
		"WALKING",
		Vector2(68, 174),
		Vector2(600, 90),
		78,
		Color("ff405a")
	)
	title_line_two.name = "TitleLineTwo"
	title_line_two.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	title_line_two.add_theme_constant_override("shadow_offset_x", 3)
	title_line_two.add_theme_constant_override("shadow_offset_y", 4)

	_add_ornamental_divider(_screen_root, "TitleDivider", Vector2(68, 266), Vector2(440, 26))
	_add_label(
		_screen_root,
		"THE PLAYER IMPROVES.\nTHEIR PAST REMAINS.",
		Vector2(72, 298),
		Vector2(480, 58),
		19,
		Color("d2b29f")
	)

	var snapshot: Dictionary = _run_manager.get_progress_snapshot()
	var card_width := 152.0
	var card_gap := 14.0
	var card_y := 372.0
	_add_progress_card(
		"Runs",
		"%02d" % int(snapshot["attempts"]),
		Vector2(72.0, card_y),
		Vector2(card_width, 76.0)
	)
	_add_progress_card(
		"Scrap",
		str(int(snapshot["points"])),
		Vector2(72.0 + card_width + card_gap, card_y),
		Vector2(card_width, 76.0)
	)
	_add_progress_card(
		"Echoes",
		str(int(snapshot["echo_count"])),
		Vector2(72.0 + (card_width + card_gap) * 2.0, card_y),
		Vector2(card_width, 76.0)
	)

	var menu_buttons := [
		{"number": "01", "text": "ENTER THE DUNGEON", "primary": true, "action": _begin_run},
		{"number": "02", "text": "PERMANENT UPGRADES", "primary": false, "action": _show_workshop.bind(false, 0, false)},
		{"number": "03", "text": "SETTINGS", "primary": false, "action": _show_settings.bind(false)},
		{"number": "04", "text": "EXIT GAME", "primary": false, "action": _exit_game},
	]
	for index in menu_buttons.size():
		var menu_button: Dictionary = menu_buttons[index]
		var is_primary := bool(menu_button["primary"])
		var button := _add_button(
			_screen_root,
			str(menu_button["text"]),
			Vector2(72.0, 466.0 + float(index) * 58.0),
			Vector2(484.0, 50.0),
			Color.WHITE,
			menu_button["action"],
			is_primary
		)
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", Color("faf2eb") if is_primary else Color("efe5df"))
		button.add_theme_color_override("font_hover_color", Color("fff4e8"))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX if is_primary else BTN_SECONDARY_TEX, 76.0))
		button.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 76.0))
		button.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_HOVER_TEX, 76.0, Color(0.88, 0.80, 0.82, 1.0)))
		button.add_theme_stylebox_override("focus", _make_gothic_button_style(BTN_HOVER_TEX, 76.0))
		var number_label := _add_label(
			button,
			str(menu_button["number"]),
			Vector2(30.0, 0.0),
			Vector2(36.0, button.size.y),
			13,
			Color("ffd296") if is_primary else Color("ff6574")
		)
		number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var chevron := _add_label(
			button,
			"›",
			Vector2(button.size.x - 46.0, 0.0),
			Vector2(24.0, button.size.y),
			24,
			Color("ffd296") if is_primary else Color("a87e8c"),
			HORIZONTAL_ALIGNMENT_CENTER
		)
		chevron.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _begin_run() -> void:
	if _run_manager.active_profile_name.is_empty():
		_show_profile_screen()
	elif _run_manager.entry_tutorial_completed:
		_start_run()
	else:
		_tutorial_required_for_this_entry = true
		_start_tutorial_demo()


func _start_run() -> void:
	_tutorial_demo_active = false
	get_tree().paused = false
	_tutorial_panel.visible = false
	_tutorial_button.visible = false
	_profile_button.visible = false
	_resume_run_audio()
	_audio_manager.set_music_theme("combat")
	_clear_screen()
	_clear_overlay()
	_clear_pause_screen()
	_clear_stage()
	var run_number: int = _run_manager.begin_run()
	_audio_manager.play_sfx("echo")

	_stage = _level
	_connect_stage_signals()
	_stage.visible = true
	_stage.begin_run(
		_run_manager.get_player_stats(),
		_run_manager.get_echo_records(),
		run_number,
		int(_run_manager.get_progress_snapshot()["points"]),
		int(_run_manager.get_progress_snapshot()["souls"])
	)


func _start_tutorial_demo() -> void:
	if _stage != null:
		return
	_tutorial_demo_active = true
	_tutorial_step = 0
	_profile_root.visible = false
	_tutorial_button.visible = false
	_profile_button.visible = false
	_tutorial_panel.visible = true
	_resume_run_audio()
	_clear_screen()
	_clear_overlay()
	_clear_pause_screen()
	_clear_stage()
	_audio_manager.set_music_theme("combat")

	_stage = _level
	_connect_stage_signals()
	_stage.visible = true
	var progress_snapshot := _run_manager.get_progress_snapshot()
	_stage.begin_run(
		_run_manager.get_player_stats(),
		_run_manager.get_echo_records(),
		maxi(1, _run_manager.attempts + 1),
		int(progress_snapshot["points"]),
		int(progress_snapshot["souls"])
	)
	var demo_player := _stage.get_node("Player") as RunnerController
	var demo_room := _stage.get_current_room()
	if demo_room != null:
		demo_player.global_position = demo_room.to_global(Vector2(640.0, 360.0))
	demo_player.velocity = Vector2.ZERO
	var demo_camera := demo_player.get_node("Camera2D") as Camera2D
	demo_camera.reset_smoothing()

	get_tree().paused = true
	_audio_manager.set_gameplay_paused(true)
	await get_tree().process_frame
	_update_tutorial_step()


func _connect_stage_signals() -> void:
	if not _stage.level_finished.is_connected(_on_level_finished):
		_stage.level_finished.connect(_on_level_finished)
	if not _stage.floor_cleared.is_connected(_on_stage_floor_cleared):
		_stage.floor_cleared.connect(_on_stage_floor_cleared)
	if not _stage.scrap_collected.is_connected(_on_stage_scrap_collected):
		_stage.scrap_collected.connect(_on_stage_scrap_collected)
	if not _stage.soul_collected.is_connected(_on_stage_soul_collected):
		_stage.soul_collected.connect(_on_stage_soul_collected)
	if not _stage.choice_requested.is_connected(_on_choice_requested):
		_stage.choice_requested.connect(_on_choice_requested)
	if not _stage.pause_requested.is_connected(_toggle_pause):
		_stage.pause_requested.connect(_toggle_pause)


func _on_level_finished(completed: bool, record: Dictionary) -> void:
	_run_manager.finish_run(completed, record)


func _on_stage_floor_cleared(floor_number: int) -> void:
	var reward := _run_manager.award_floor_clear(floor_number)
	if reward <= 0 or _stage == null:
		return
	_stage.set_points_total(_run_manager.points)
	_stage.show_floor_reward(floor_number, reward)


func _on_stage_scrap_collected(amount: int) -> void:
	var awarded := _run_manager.award_scrap(amount)
	if awarded <= 0 or _stage == null:
		return
	_stage.set_points_total(_run_manager.points)


func _on_stage_soul_collected(amount: int) -> void:
	var awarded := _run_manager.award_souls(amount)
	if awarded <= 0 or _stage == null:
		return
	_stage.set_souls_total(_run_manager.souls)


func _on_run_finished(completed: bool, reward: int, total_points: int, recorded_echo: bool) -> void:
	_audio_manager.set_music_theme("victory" if completed else "death")
	_resume_run_audio()
	_last_outcome_text = "LEVEL COMPLETE" if completed else "RUN ENDED"
	_last_reward = reward
	_last_echo_recorded = recorded_echo
	if _stage != null:
		_stage.end_run()
		_stage.visible = false
		_stage = null
	_clear_overlay()
	if _return_to_menu_after_abandon:
		_return_to_menu_after_abandon = false
		show_title_screen()
	else:
		_show_workshop(true, reward, recorded_echo)


func _show_workshop(between_runs: bool, reward: int = 0, recorded_echo: bool = false) -> void:
	_clear_screen()
	_tutorial_button.visible = false
	_profile_button.visible = false
	_is_between_runs = between_runs
	var background_path := WORKSHOP_BACKGROUND_PATH
	if between_runs:
		background_path = VICTORY_BACKGROUND_PATH if _last_outcome_text == "LEVEL COMPLETE" else DEFEAT_BACKGROUND_PATH
	_create_screen_layer(background_path, 0.34)

	var workshop_panel := _make_panel(_screen_root, Vector2(56, 30), Vector2(1168, 660))
	var workshop_content := _panel_content(workshop_panel)
	var snapshot: Dictionary = _run_manager.get_progress_snapshot()
	var points := int(snapshot["points"])
	var souls := int(snapshot["souls"])
	if between_runs:
		var is_victory := _last_outcome_text == "LEVEL COMPLETE"
		var souls_earned := _run_manager.get_last_run_souls_earned()
		_add_label(workshop_content, "RUN SUMMARY  /  ATTEMPT %02d" % int(snapshot["attempts"]), Vector2(34, 34), Vector2(396, 26), 13, Color("e3b57f"))
		var outcome_title := "FACILITY CLEARED" if is_victory else "SURVIVOR LOST"
		var outcome_detail := (
			"OBJECTIVE REACHED  /  +%d SCRAP  ·  +%d SOULS" % [reward, souls_earned]
			if is_victory
			else "HEALTH DEPLETED  /  +%d SCRAP  ·  +%d SOULS" % [reward, souls_earned]
		)
		var outcome_color := Color("b9e2c6") if is_victory else Color("f2b0a6")
		_add_label(workshop_content, outcome_title, Vector2(32, 68), Vector2(404, 58), 36, outcome_color)
		_add_ornamental_divider(workshop_content, "OutcomeDivider", Vector2(32, 130), Vector2(376, 24))
		_add_label(workshop_content, outcome_detail, Vector2(34, 162), Vector2(396, 30), 13, Color("ffd494"))

		var summary_box := _make_panel(workshop_content, Vector2(32, 206), Vector2(394, 150))
		var summary_content := _panel_content(summary_box)
		_add_label(summary_content, "ECHO STATUS", Vector2(18, 12), Vector2(342, 20), 11, Color("b098a0"))
		_add_label(
			summary_content,
			"PREVIOUS SELF RECORDED" if recorded_echo else "NO NEW ECHO RECORDED",
			Vector2(18, 34),
			Vector2(342, 26),
			14,
			Color("ff788a") if recorded_echo else Color("9cd8b8")
		)
		_add_color_rect(summary_content, "SummarySep", Vector2(18, 68), Vector2(342, 1), Color("462936"))
		_add_label(
			summary_content,
			"%d SCRAP   ·   %d SOULS" % [points, souls],
			Vector2(18, 82),
			Vector2(342, 34),
			14,
			Color("dfd0d6")
		)
	else:
		_add_label(workshop_content, "BETWEEN RUNS  /  FORGE ALTAR", Vector2(34, 52), Vector2(396, 26), 13, Color("e3b57f"))
		_add_label(workshop_content, "PERMANENT\nUPGRADES", Vector2(32, 88), Vector2(398, 138), 50, Color("f6efe4"))
		_add_ornamental_divider(workshop_content, "WorkshopDivider", Vector2(32, 232), Vector2(376, 26))
		_add_label(
			workshop_content,
			"Spend Scrap to strengthen body & weapons. Spend rare Souls (10% mob drop) to awaken your combat skills.",
			Vector2(34, 268),
			Vector2(382, 84),
			14,
			Color("cfb09e")
		)

	var card := _make_panel(workshop_content, Vector2(464, 24), Vector2(666, 594))
	card.name = "UpgradeCard"
	var card_content := _panel_content(card)

	_add_label(card_content, "SCRAP", Vector2(22, 10), Vector2(120, 20), 10, Color("e3b57f"))
	_add_label(card_content, "%d" % points, Vector2(22, 30), Vector2(126, 40), 28, Color("ffd28d"))
	_add_label(card_content, "SOULS", Vector2(154, 10), Vector2(110, 20), 10, Color("86d6ff"))
	_add_label(card_content, "%d" % souls, Vector2(154, 30), Vector2(116, 40), 28, Color("a6e3ff"))

	var stats_tab_btn := _add_button(
		card_content,
		"STATS (SCRAP)",
		Vector2(280, 22),
		Vector2(166, 44),
		Color.WHITE,
		_set_workshop_tab.bind("stats"),
		_workshop_tab == "stats"
	)
	stats_tab_btn.name = "StatsTabButton"
	stats_tab_btn.add_theme_font_size_override("font_size", 11)
	var skills_tab_btn := _add_button(
		card_content,
		"SKILLS (SOULS)",
		Vector2(454, 22),
		Vector2(170, 44),
		Color.WHITE,
		_set_workshop_tab.bind("skills"),
		_workshop_tab == "skills"
	)
	skills_tab_btn.name = "SkillsTabButton"
	skills_tab_btn.add_theme_font_size_override("font_size", 11)
	if _workshop_tab == "skills":
		skills_tab_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.72, 0.90, 1.0, 1.0)))
	_add_color_rect(card_content, "CardHeaderRule", Vector2(22, 82), Vector2(604, 1), Color("3c2430"))

	if _workshop_tab == "skills":
		var skill_upgrades: Dictionary = snapshot["skill_upgrades"]
		var skill_row_y := 94.0
		var skill_row_step := 74.0
		for skill_id in PersistentRunManager.SKILL_UPGRADE_ORDER:
			var sdef: Dictionary = PersistentRunManager.SKILL_UPGRADE_DEFINITIONS[skill_id]
			var slevel := int(skill_upgrades.get(skill_id, 0))
			var smax := PersistentRunManager.SKILL_UPGRADE_MAX_LEVEL
			var sprice := _run_manager.get_skill_upgrade_cost(skill_id)
			var smaxed := _run_manager.is_skill_upgrade_maxed(skill_id)
			var scan_afford := not smaxed and souls >= sprice

			var srow_bg := Panel.new()
			srow_bg.position = Vector2(14.0, skill_row_y - 3.0)
			srow_bg.size = Vector2(616.0, 68.0)
			srow_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var srow_style := StyleBoxFlat.new()
			srow_style.bg_color = Color(0.038, 0.048, 0.072, 0.92) if scan_afford else Color(0.028, 0.026, 0.040, 0.86)
			srow_style.border_color = Color("4a7fa8") if scan_afford else Color("2a2636")
			srow_style.set_border_width_all(1)
			srow_style.set_corner_radius_all(3)
			srow_bg.add_theme_stylebox_override("panel", srow_style)
			card_content.add_child(srow_bg)

			var sicon_frame := ColorRect.new()
			sicon_frame.position = Vector2(20.0, skill_row_y + 7.0)
			sicon_frame.size = Vector2(48.0, 48.0)
			sicon_frame.color = Color("101624")
			sicon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_content.add_child(sicon_frame)

			var sicon := TextureRect.new()
			sicon.name = "%sUpgradeIcon" % skill_id
			sicon.texture = load(str(sdef["icon_path"])) as Texture2D
			sicon.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			sicon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sicon.stretch_mode = TextureRect.STRETCH_SCALE
			sicon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sicon.position = Vector2(22.0, skill_row_y + 9.0)
			card_content.add_child(sicon)
			sicon.custom_minimum_size = Vector2(44.0, 44.0)
			sicon.size = Vector2(44.0, 44.0)

			_add_label(
				card_content,
				"%s  /  LOCKED" % sdef["name"] if slevel == 0 else "%s  /  RANK %02d OF %02d" % [sdef["name"], slevel, smax],
				Vector2(78, skill_row_y),
				Vector2(368, 22),
				12,
				Color("dff4ff") if scan_afford else Color("c4cdd4")
			)
			_add_label(
				card_content,
				"%s  ·  UNLOCK TO USE (%s)" % [sdef["weapon"], sdef["description"]] if slevel == 0 else "%s  ·  %s" % [sdef["weapon"], sdef["description"]],
				Vector2(78, skill_row_y + 22),
				Vector2(368, 20),
				10,
				Color("9fc6de")
			)
			var sbar_bg := _add_color_rect(card_content, "%sSkillProgressBg" % skill_id, Vector2(78.0, skill_row_y + 48.0), Vector2(360.0, 5.0), Color("121a28"))
			var sbar_ratio := clampf(float(slevel) / float(maxi(1, smax)), 0.0, 1.0)
			_add_color_rect(
				card_content,
				"%sSkillProgressFill" % skill_id,
				sbar_bg.position,
				Vector2(sbar_bg.size.x * sbar_ratio, sbar_bg.size.y),
				Color("f0c46c") if smaxed else Color("6ec8ff")
			)

			var price_text := (
				"MAXED"
				if smaxed
				else ("%d SOUL / UNLOCK" % sprice if slevel == 0 else ("%d SOUL / BUY" % sprice if sprice == 1 else "%d SOULS / BUY" % sprice))
			)
			var spurchase := _add_button(
				card_content,
				price_text,
				Vector2(454, skill_row_y + 9),
				Vector2(168, 44),
				Color("31544b"),
				_buy_skill_upgrade.bind(skill_id),
				scan_afford
			)
			spurchase.add_theme_font_size_override("font_size", 11)
			spurchase.disabled = smaxed or souls < sprice
			if smaxed:
				spurchase.add_theme_color_override("font_disabled_color", Color("f0c46c"))
				spurchase.add_theme_stylebox_override("disabled", _button_style(Color("241c12"), Color("8f7036"), 2))
			elif scan_afford:
				spurchase.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.70, 0.90, 1.0, 1.0)))
				spurchase.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(0.80, 0.94, 1.0, 1.0)))
			skill_row_y += skill_row_step
	else:
		var upgrades: Dictionary = snapshot["upgrades"]
		var stats: Dictionary = _run_manager.get_player_stats()
		var rows := [
			{"id": "health", "detail": "+20 MAX HP  /  NOW %d" % int(stats["max_health"])},
			{"id": "damage", "detail": "+3 BASE DAMAGE  /  NOW %d" % int(stats["attack_damage"])},
			{"id": "speed", "detail": "+10 SPEED  /  NOW %d" % int(stats["move_speed"])},
			{"id": "dungeon_edge", "detail": "+16%% SWORD DAMAGE  /  %.0f%% TOTAL" % (float(stats["sword_damage_multiplier"]) * 100.0)},
			{"id": "warden_crossbow", "detail": "+16%% BOLT DAMAGE  /  %.0f%% TOTAL" % (float(stats["crossbow_damage_multiplier"]) * 100.0)},
		]

		var row_y := 102.0
		var row_step := 88.0
		for row in rows:
			var upgrade_id: String = row["id"]
			var definition: Dictionary = PersistentRunManager.UPGRADE_DEFINITIONS[upgrade_id]
			var level := int(upgrades[upgrade_id])
			var maximum_level := int(PersistentRunManager.UPGRADE_MAX_LEVELS[upgrade_id])
			var price := int(_run_manager.get_upgrade_cost(upgrade_id))
			var maxed := _run_manager.is_upgrade_maxed(upgrade_id)
			var can_afford := not maxed and points >= price

			var row_bg := Panel.new()
			row_bg.position = Vector2(14.0, row_y - 4.0)
			row_bg.size = Vector2(616.0, 80.0)
			row_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var row_style := StyleBoxFlat.new()
			row_style.bg_color = Color(0.048, 0.030, 0.044, 0.92) if can_afford else Color(0.032, 0.022, 0.032, 0.85)
			row_style.border_color = Color("5e3442") if can_afford else Color("2c1e26")
			row_style.set_border_width_all(1)
			row_style.set_corner_radius_all(3)
			row_bg.add_theme_stylebox_override("panel", row_style)
			card_content.add_child(row_bg)

			var icon_frame := ColorRect.new()
			icon_frame.position = Vector2(20.0, row_y + 13.0)
			icon_frame.size = Vector2(52.0, 52.0)
			icon_frame.color = Color("191019")
			icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_content.add_child(icon_frame)

			var upgrade_icon := TextureRect.new()
			upgrade_icon.name = "%sIcon" % upgrade_id
			var icon_texture := AtlasTexture.new()
			icon_texture.atlas = UPGRADE_ICON_ATLAS
			icon_texture.region = UPGRADE_ICON_REGIONS[upgrade_id]
			upgrade_icon.texture = icon_texture
			upgrade_icon.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			upgrade_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			upgrade_icon.stretch_mode = TextureRect.STRETCH_SCALE
			upgrade_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			upgrade_icon.position = Vector2(22.0, row_y + 15.0)
			card_content.add_child(upgrade_icon)
			upgrade_icon.size = Vector2(48.0, 48.0)

			_add_label(
				card_content,
				"%s  /  %02d OF %02d" % [definition["name"], level, maximum_level],
				Vector2(82, row_y),
				Vector2(364, 22),
				13,
				Color("f0f0e4") if can_afford else Color("cdc7c4")
			)
			_add_label(card_content, row["detail"], Vector2(82, row_y + 22), Vector2(364, 20), 11, Color("d4c0b8"))
			_add_label(card_content, str(definition["description"]), Vector2(82, row_y + 42), Vector2(364, 18), 10, Color("9e8e94"))

			var bar_bg := _add_color_rect(card_content, "%sProgressBg" % upgrade_id, Vector2(82.0, row_y + 64.0), Vector2(356.0, 5.0), Color("1d121a"))
			var bar_ratio := clampf(float(level) / float(maxi(1, maximum_level)), 0.0, 1.0)
			_add_color_rect(
				card_content,
				"%sProgressFill" % upgrade_id,
				bar_bg.position,
				Vector2(bar_bg.size.x * bar_ratio, bar_bg.size.y),
				Color("f0c46c") if maxed else Color("ff4c64")
			)

			var purchase := _add_button(
				card_content,
				"MAXED" if maxed else "%d  /  BUY" % price,
				Vector2(458, row_y + 12),
				Vector2(164, 48),
				Color("31544b"),
				_buy_upgrade.bind(upgrade_id),
				can_afford
			)
			purchase.disabled = maxed or points < price
			if maxed:
				purchase.add_theme_color_override("font_disabled_color", Color("f0c46c"))
				purchase.add_theme_stylebox_override("disabled", _button_style(Color("241c12"), Color("8f7036"), 2))
			elif can_afford:
				purchase.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.75, 1.0, 0.88, 1.0)))
				purchase.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(0.84, 1.0, 0.92, 1.0)))
				purchase.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.65, 0.90, 0.80, 1.0)))
			row_y += row_step

	if between_runs:
		var echoes := int(snapshot["echo_count"])
		var echo_label := "HISTORY  /  %d ECHO RECORD" % echoes if echoes == 1 else "HISTORY  /  %d ECHO RECORDS" % echoes
		_add_label(card_content, echo_label, Vector2(24, 548), Vector2(560, 24), 11, Color("b18c9a"))
		var next_run_btn := _add_button(workshop_content, "START THE NEXT RUN", Vector2(32, 450), Vector2(394, 56), Color.WHITE, _start_run, true)
		next_run_btn.add_theme_font_size_override("font_size", 15)
		_add_button(workshop_content, "RETURN TO MAIN MENU", Vector2(32, 520), Vector2(394, 50), Color.WHITE, show_title_screen, false)
	else:
		var footer_text := (
			"SKILL COSTS ESCALATE PER RANK: 1 / 2 / 4 / 7 / 11 SOULS  ·  10% MOB DROP"
			if _workshop_tab == "skills"
			else "UPGRADE COSTS ESCALATE WITH EVERY RANK  ·  DIE, FORGE, AND RETURN STRONGER"
		)
		_add_label(card_content, footer_text, Vector2(24, 548), Vector2(600, 24), 10, Color("a89a9e"))
		var back_btn := _add_button(workshop_content, "BACK TO THE FACILITY LOG", Vector2(32, 480), Vector2(394, 54), Color.WHITE, show_title_screen, false)
		back_btn.add_theme_font_size_override("font_size", 14)


func _set_workshop_tab(tab_name: String) -> void:
	_workshop_tab = "skills" if tab_name == "skills" else "stats"
	_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)


func _buy_upgrade(upgrade_id: String) -> void:
	if _run_manager.purchase_upgrade(upgrade_id):
		_audio_manager.play_sfx("upgrade_purchase")
	_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)


func _buy_skill_upgrade(skill_id: String) -> void:
	if _run_manager.purchase_skill_upgrade(skill_id):
		_audio_manager.play_sfx("upgrade_purchase")
	_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)


func _exit_game() -> void:
	get_tree().quit()


func _show_settings(paused: bool) -> void:
	_settings_from_pause = paused
	if paused:
		_show_pause_settings()
		return
	_clear_screen()
	_tutorial_button.visible = false
	_profile_button.visible = false
	_create_screen_layer(WORKSHOP_BACKGROUND_PATH, 0.36)
	var panel := _make_panel(_screen_root, Vector2(352, 98), Vector2(576, 524))
	var content := _panel_content(panel)
	_add_label(content, "AUDIO  /  PREFERENCES", Vector2(48, 26), Vector2(464, 22), 12, Color("ff5b6e"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(content, "SETTINGS", Vector2(48, 48), Vector2(464, 50), 40, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "SettingsDivider", Vector2(96, 100), Vector2(368, 24))
	_add_label(content, "Adjust ambience and combat sound levels for this device.", Vector2(48, 128), Vector2(464, 30), 13, Color("cfaea0"), HORIZONTAL_ALIGNMENT_CENTER)
	_build_audio_settings(content, 178.0)
	_add_button(content, "SAVE AND RETURN", Vector2(56, 418), Vector2(448, 56), Color.WHITE, _leave_settings, true)


func _build_audio_settings(parent: Control, top: float) -> void:
	var left := maxf(48.0, (parent.size.x - 448.0) * 0.5)
	_add_label(parent, "AMBIENCE", Vector2(left, top), Vector2(260, 28), 14, Color("e8e3dc"))
	_music_percent_label = _add_label(
		parent,
		"%d%%" % roundi(_run_manager.music_volume * 100.0),
		Vector2(left + 328.0, top),
		Vector2(120, 28),
		14,
		Color("ffd28d"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	_add_label(parent, "SOUND EFFECTS", Vector2(left, top + 92.0), Vector2(260, 28), 14, Color("e8e3dc"))
	_sfx_percent_label = _add_label(
		parent,
		"%d%%" % roundi(_run_manager.sfx_volume * 100.0),
		Vector2(left + 328.0, top + 92.0),
		Vector2(120, 28),
		14,
		Color("ffd28d"),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	var music_slider := _create_volume_slider(parent, "MusicVolume", Vector2(left, top + 34.0), _run_manager.music_volume)
	var effects_slider := _create_volume_slider(parent, "SfxVolume", Vector2(left, top + 126.0), _run_manager.sfx_volume)
	_add_label(parent, "Changes apply immediately and are saved on return.", Vector2(left, top + 184.0), Vector2(448, 26), 12, Color("a89a9e"), HORIZONTAL_ALIGNMENT_CENTER)
	music_slider.value_changed.connect(_on_music_volume_changed)
	effects_slider.value_changed.connect(_on_sfx_volume_changed)


func _create_volume_slider(
	parent: Control,
	slider_name: String,
	position: Vector2,
	value: float
) -> HSlider:
	var slider := HSlider.new()
	slider.name = slider_name
	slider.position = position
	slider.size = Vector2(448, 40)
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.tick_count = 11
	slider.ticks_on_borders = true
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color("24151e")
	track_style.border_color = Color("4f2b36")
	track_style.set_border_width_all(1)
	track_style.set_corner_radius_all(3)
	track_style.content_margin_top = 4.0
	track_style.content_margin_bottom = 4.0
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("e03e56")
	fill_style.set_corner_radius_all(3)
	var fill_hi_style := StyleBoxFlat.new()
	fill_hi_style.bg_color = Color("ff5c72")
	fill_hi_style.set_corner_radius_all(3)
	slider.add_theme_stylebox_override("slider", track_style)
	slider.add_theme_stylebox_override("grabber_area", fill_style)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hi_style)
	parent.add_child(slider)
	return slider


func _add_title_frame() -> void:
	var frame := PanelContainer.new()
	frame.name = "TitleFrame"
	frame.position = Vector2(10.0, 10.0)
	frame.size = Vector2(1260.0, 700.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	frame_style.border_color = Color(0.48, 0.22, 0.30, 0.65)
	frame_style.set_border_width_all(1)
	frame.add_theme_stylebox_override("panel", frame_style)
	_screen_root.add_child(frame)
	_add_color_rect(_screen_root, "FrameAccentTopLeft", Vector2(10, 10), Vector2(92, 3), Color("ff405a"))
	_add_color_rect(_screen_root, "FrameAccentTopLeftVertical", Vector2(10, 10), Vector2(3, 92), Color("ff405a"))
	_add_color_rect(_screen_root, "FrameAccentBottomRight", Vector2(1178, 707), Vector2(92, 3), Color("ff405a"))
	_add_color_rect(_screen_root, "FrameAccentBottomRightVertical", Vector2(1267, 618), Vector2(3, 92), Color("ff405a"))


func _add_title_emblem() -> void:
	var emblem := PanelContainer.new()
	emblem.name = "TitleEmblem"
	emblem.position = Vector2(1144.0, 32.0)
	emblem.size = Vector2(82.0, 82.0)
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_screen_root.add_child(emblem)
	var sigil := TextureRect.new()
	sigil.name = "TitleEmblemSigil"
	sigil.texture = TITLE_SIGIL_TEX
	sigil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sigil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sigil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.add_child(sigil)


func _add_progress_card(
	title: String,
	value: String,
	position: Vector2,
	dimensions: Vector2
) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "%sCard" % title
	card.position = position
	card.size = dimensions
	card.add_theme_stylebox_override("panel", _make_gothic_panel_style(22.0, 6.0))
	_screen_root.add_child(card)
	var content := _panel_content(card)
	var title_label := _add_label(
		content,
		title.to_upper(),
		Vector2(10.0, 4.0),
		Vector2(dimensions.x - 32.0, 20.0),
		11,
		Color("e3b57f"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	title_label.name = "%sTitle" % title
	var value_label := _add_label(
		content,
		value,
		Vector2(10.0, 24.0),
		Vector2(dimensions.x - 32.0, 36.0),
		28,
		Color("faf2ea"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	value_label.name = "%sValue" % title
	return card


func _add_ornamental_divider(
	parent: Control,
	node_name: String,
	position: Vector2,
	dimensions: Vector2
) -> TextureRect:
	var divider := TextureRect.new()
	divider.name = node_name
	divider.texture = DIVIDER_TEX
	divider.position = position
	divider.size = dimensions
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(divider)
	return divider


func _add_color_rect(
	parent: Control,
	node_name: String,
	position: Vector2,
	dimensions: Vector2,
	color: Color
) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.position = position
	rect.size = dimensions
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


func _on_music_volume_changed(value: float) -> void:
	_run_manager.set_audio_volumes(value, _run_manager.sfx_volume)
	_audio_manager.set_music_volume(value)
	if is_instance_valid(_music_percent_label):
		_music_percent_label.text = "%d%%" % roundi(value * 100.0)


func _on_sfx_volume_changed(value: float) -> void:
	_run_manager.set_audio_volumes(_run_manager.music_volume, value)
	_audio_manager.set_sfx_volume(value)
	if is_instance_valid(_sfx_percent_label):
		_sfx_percent_label.text = "%d%%" % roundi(value * 100.0)


func _leave_settings() -> void:
	_run_manager.save_settings()
	if _settings_from_pause:
		_show_pause_menu()
	else:
		show_title_screen()


func _on_choice_requested(choice_kind: String) -> void:
	if _stage == null:
		return
	_audio_manager.play_sfx("echo" if choice_kind == "previous_self" else "hazard")
	_stage.set_choice_paused(true)
	_clear_overlay()

	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 12
	add_child(_overlay_layer)
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_layer.add_child(overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.025, 0.03, 0.86)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)

	var title := "CHOOSE YOUR ROUTE" if choice_kind == "route" else "A FAMILIAR SHAPE"
	var subheading := "The paths reconverge. The cost does not." if choice_kind == "route" else "This one learned from a run you did not survive."
	var panel := _make_panel(overlay, Vector2(352, 154), Vector2(576, 414))
	var content := _panel_content(panel)
	_add_label(content, title, Vector2(46, 34), Vector2(484, 68), 32, Color("f0efe2"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(content, subheading, Vector2(50, 112), Vector2(476, 52), 16, Color("c5a18e"), HORIZONTAL_ALIGNMENT_CENTER)

	if choice_kind == "route":
		_add_button(content, "SUPPLY ROUTE  /  LONGER, COVERED", Vector2(54, 190), Vector2(468, 60), Color("315348"), _select_route.bind("supply"))
		_add_label(content, "More cover. Scattered supplies. No active hazard.", Vector2(50, 251), Vector2(476, 30), 12, Color("c5a18e"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_button(content, "HAZARDOUS SHORTCUT  /  FASTER", Vector2(54, 302), Vector2(468, 60), Color("67433a"), _select_route.bind("shortcut"))
		_add_label(content, "Open lane. One live conduit. Both routes rejoin ahead.", Vector2(50, 363), Vector2(476, 30), 12, Color("c5a18e"), HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_add_button(content, "PRESS THE ATTACK  /  START ADVANTAGE", Vector2(54, 190), Vector2(468, 60), Color("67433a"), _select_previous_self.bind("strike"))
		_add_label(content, "Open with a hit. The echo begins wounded.", Vector2(50, 251), Vector2(476, 30), 12, Color("c5a18e"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_button(content, "KEEP DISTANCE  /  REPOSITION", Vector2(54, 302), Vector2(468, 60), Color("315348"), _select_previous_self.bind("distance"))
		_add_label(content, "No free hit. Start across the room with space to move.", Vector2(50, 363), Vector2(476, 30), 12, Color("c5a18e"), HORIZONTAL_ALIGNMENT_CENTER)


func _select_route(route: String) -> void:
	_audio_manager.play_sfx("ui")
	if _stage != null:
		_stage.choose_route(route)
	_clear_overlay()


func _select_previous_self(response: String) -> void:
	_audio_manager.play_sfx("ui")
	if _stage != null:
		_stage.choose_previous_self(response)
	_clear_overlay()


func _create_screen_layer(background_path: String, shade_alpha: float = 0.42) -> void:
	_screen_layer = CanvasLayer.new()
	_screen_layer.layer = 5
	add_child(_screen_layer)
	_screen_root = Control.new()
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_screen_root.size = Vector2(1280.0, 720.0)
	_screen_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen_layer.add_child(_screen_root)
	_fit_design_canvas(_screen_root)

	var background_texture := load(background_path) as Texture2D
	if background_texture == null:
		push_error("Could not load screen background: %s" % background_path)
		return
	var background := TextureRect.new()
	background.name = "Background"
	background.texture = background_texture
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_root.add_child(background)
	_screen_root.move_child(background, 0)

	var shade := ColorRect.new()
	shade.name = "BackgroundShade"
	shade.color = Color(0.012, 0.008, 0.016, shade_alpha)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_root.add_child(shade)
	_screen_root.move_child(shade, 1)


func _clear_screen() -> void:
	if _screen_layer != null and is_instance_valid(_screen_layer):
		_screen_layer.queue_free()
	_screen_layer = null
	_screen_root = null


func _show_tutorial() -> void:
	_tutorial_required_for_this_entry = false
	_start_tutorial_demo()


func _close_tutorial() -> void:
	if not _tutorial_demo_active:
		return
	_tutorial_demo_active = false
	_tutorial_required_for_this_entry = false
	get_tree().paused = false
	_resume_run_audio()
	_tutorial_panel.visible = false
	_clear_stage()
	show_title_screen()


func _advance_tutorial_step() -> void:
	if not _tutorial_demo_active:
		return
	if _tutorial_step >= TUTORIAL_STEPS.size() - 1:
		if _tutorial_required_for_this_entry and not _run_manager.mark_entry_tutorial_completed():
			_tutorial_target_title.text = "SAVE FAILED"
			_tutorial_description.text = "Tutorial completion could not be saved. Check available storage, then try START RUN again."
			return
		_tutorial_required_for_this_entry = false
		_start_run()
		return
	_tutorial_step += 1
	_update_tutorial_step()


func _update_tutorial_step() -> void:
	if not _tutorial_demo_active or _tutorial_step >= TUTORIAL_STEPS.size():
		return
	var step: Dictionary = TUTORIAL_STEPS[_tutorial_step]
	_tutorial_target_title.text = str(step["title"])
	_tutorial_description.text = str(step["description"])
	if str(step["target"]) == "enemy":
		var room := _stage.get_current_room()
		var enemy := room.get_node_or_null("Enemies/Enemy01") as FacilityEnemy if room != null else null
		if enemy != null and enemy.archetype != null:
			var attack_style := (
				"fires from a distance"
				if enemy.archetype.is_ranged
				else "rushes in for melee"
			)
			_tutorial_target_title.text = "ENEMY: %s" % enemy.archetype.display_name
			_tutorial_description.text = (
				"%s %s. Dodge its attacks; bosses mark their area strikes before they land."
				% [enemy.archetype.display_name, attack_style]
			)
	_tutorial_step_counter.text = "%02d / %02d" % [
		_tutorial_step + 1,
		TUTORIAL_STEPS.size(),
	]
	for pip_index in range(_tutorial_pips.size()):
		if pip_index < _tutorial_step:
			_tutorial_pips[pip_index].color = Color("9c3044")
		elif pip_index == _tutorial_step:
			_tutorial_pips[pip_index].color = Color("ff4c64")
		else:
			_tutorial_pips[pip_index].color = Color("2b1822")
	_tutorial_start_button.text = (
		"START RUN" if _tutorial_step == TUTORIAL_STEPS.size() - 1 else "NEXT"
	)
	var focus_rect := _get_tutorial_focus_rect(str(step["target"]))
	focus_rect.position = focus_rect.position.clamp(
		Vector2(8.0, 8.0),
		Vector2(1272.0 - focus_rect.size.x, 712.0 - focus_rect.size.y)
	)
	_tutorial_focus_frame.position = focus_rect.position
	_tutorial_focus_frame.size = focus_rect.size
	_tutorial_focus_frame.visible = true

	var focus_center := focus_rect.get_center()
	var card_x := 48.0 if focus_center.x >= 640.0 else 762.0
	var card_y := 118.0 if focus_center.y >= 360.0 else 430.0
	_tutorial_card.position = Vector2(card_x, card_y)
	var card_rect := Rect2(_tutorial_card.position, _tutorial_card.size)
	var line_start := Vector2(
		clampf(focus_center.x, card_rect.position.x, card_rect.end.x),
		clampf(focus_center.y, card_rect.position.y, card_rect.end.y)
	)
	var direction := (focus_center - line_start).normalized()
	if direction.is_zero_approx():
		direction = Vector2.UP
	_tutorial_pointer_line.points = PackedVector2Array([line_start, focus_center])
	_tutorial_pointer_head.position = focus_center
	_tutorial_pointer_head.rotation = direction.angle() + PI


func _get_tutorial_focus_rect(target: String) -> Rect2:
	match target:
		"health":
			var health_frame := _stage.find_child("HealthFrame", true, false) as Control
			if health_frame != null:
				var rect := _control_rect_in_design_canvas(health_frame)
				return Rect2(
					Vector2(maxf(8.0, rect.position.x - 40.0), maxf(8.0, rect.position.y - 18.0)),
					Vector2(rect.size.x + 56.0, 88.0)
				)
			var health_label := _stage.find_child("HealthValue", true, false) as Control
			if health_label != null:
				var rect := _control_rect_in_design_canvas(health_label)
				return Rect2(Vector2(10.0, 8.0), Vector2(maxf(290.0, rect.size.x + 120.0), 88.0))
		"player":
			return _world_node_focus_rect(_stage.get_node("Player") as Node2D, Vector2(116.0, 144.0))
		"switch":
			return _action_focus_rect("switch", Vector2(112.0, 112.0))
		"dash":
			return _action_focus_rect("dodge", Vector2(112.0, 112.0))
		"interact":
			return _action_focus_rect("interact", Vector2(106.0, 106.0))
		"enemy":
			var room := _stage.get_current_room()
			var enemy := room.get_node_or_null("Enemies/Enemy01") as Node2D if room != null else null
			if enemy != null:
				return _world_node_focus_rect(enemy, Vector2(128.0, 150.0))
		"exit":
			var room := _stage.get_current_room()
			var exit_door := room.get_node_or_null("WorldGeometry/ExitDoor") as Node2D if room != null else null
			if exit_door != null:
				return _world_node_focus_rect(exit_door, Vector2(138.0, 110.0))
	return Rect2(Vector2(560.0, 280.0), Vector2(160.0, 160.0))


func _action_focus_rect(action: String, dimensions: Vector2) -> Rect2:
	var touch_controls := _stage.find_child("TouchControls", true, false) as TouchControls
	if touch_controls == null:
		return Rect2(Vector2(560.0, 280.0), dimensions)
	var action_centers: Dictionary = touch_controls.get_action_centers()
	var viewport_center: Vector2 = action_centers.get(action, Vector2(640.0, 360.0))
	var layout := get_design_canvas_layout_for_size(get_viewport_rect().size)
	var offset: Vector2 = layout["offset"]
	var center := (viewport_center - offset) / float(layout["scale"])
	return Rect2(center - dimensions * 0.5, dimensions)


func _world_node_focus_rect(node: Node2D, dimensions: Vector2) -> Rect2:
	if node == null:
		return Rect2(Vector2(560.0, 280.0), dimensions)
	var viewport_position := get_viewport().get_canvas_transform() * node.global_position
	var layout := get_design_canvas_layout_for_size(get_viewport_rect().size)
	var offset: Vector2 = layout["offset"]
	var center := (viewport_position - offset) / float(layout["scale"])
	return Rect2(center - dimensions * 0.5, dimensions)


func _control_rect_in_design_canvas(control: Control) -> Rect2:
	var rect := control.get_global_rect()
	var layout := get_design_canvas_layout_for_size(get_viewport_rect().size)
	var scale_factor := float(layout["scale"])
	var offset: Vector2 = layout["offset"]
	return Rect2(
		(rect.position - offset) / scale_factor,
		rect.size / scale_factor
	)


func _show_profile_screen() -> void:
	_clear_stage()
	_clear_overlay()
	_clear_screen()
	_tutorial_panel.visible = false
	_tutorial_button.visible = false
	_profile_button.visible = false
	_profile_root.visible = true
	_profile_delete_confirmation.visible = false
	_profile_status.text = ""
	_profile_username.clear()
	_refresh_profile_options()
	_audio_manager.set_music_theme("menu")


func _refresh_profile_options() -> void:
	_profile_selector.clear()
	var profiles := _run_manager.get_profiles()
	if profiles.is_empty():
		_profile_selector.add_item("NO SAVED PROFILES")
		_profile_continue_button.disabled = true
		_profile_delete_button.disabled = true
		_update_profile_summary(-1)
		return

	_profile_continue_button.disabled = false
	_profile_delete_button.disabled = false
	var selected_index := -1
	for index in profiles.size():
		_profile_selector.add_item(profiles[index])
		if profiles[index] == _run_manager.active_profile_name:
			selected_index = index
	_profile_selector.select(selected_index)
	_update_profile_summary(selected_index)


func _on_profile_option_selected(index: int) -> void:
	_update_profile_summary(index)


func _update_profile_summary(selected_index: int) -> void:
	if _profile_summary_label == null:
		return
	var profiles := _run_manager.get_profiles()
	if profiles.is_empty():
		_profile_summary_label.text = "No saved profiles yet. Create a survivor below to begin."
		return
	if selected_index < 0 or selected_index >= _profile_selector.item_count:
		_profile_summary_label.text = "Select a saved profile above to inspect its record."
		return
	var username := _profile_selector.get_item_text(selected_index)
	var summary := _run_manager.get_profile_summary(username)
	if summary.is_empty():
		_profile_summary_label.text = "Select a saved profile above to inspect its record."
		return
	_profile_summary_label.text = (
		"%s   ·   RUNS %02d   ·   SCRAP %d   ·   ECHOES %d"
		% [
			username.to_upper(),
			int(summary["attempts"]),
			int(summary["points"]),
			int(summary["echo_count"]),
		]
	)


func _continue_selected_profile() -> void:
	var selected_index := _profile_selector.selected
	if selected_index < 0 or selected_index >= _profile_selector.item_count:
		_profile_status.text = "Select a saved profile first."
		return
	var username := _profile_selector.get_item_text(selected_index)
	if not _run_manager.select_profile(username):
		_profile_status.text = "That profile could not be loaded. Please try again."
		return
	show_title_screen()


func _show_profile_delete_confirmation() -> void:
	var selected_index := _profile_selector.selected
	if selected_index < 0 or selected_index >= _profile_selector.item_count:
		_profile_status.text = "Select a saved profile first."
		return
	var username := _profile_selector.get_item_text(selected_index)
	if not _run_manager.get_profiles().has(username):
		_profile_status.text = "Select a saved profile first."
		return
	_profile_delete_description.text = (
		"Delete %s and permanently erase its runs, scrap, upgrades, tutorial status, "
		+ "and Previous Selves? This cannot be undone."
	) % username
	_profile_delete_confirmation.visible = true


func _cancel_profile_delete() -> void:
	_profile_delete_confirmation.visible = false


func _confirm_profile_delete() -> void:
	var selected_index := _profile_selector.selected
	if selected_index < 0 or selected_index >= _profile_selector.item_count:
		_profile_delete_confirmation.visible = false
		_profile_status.text = "Select a saved profile first."
		return
	var username := _profile_selector.get_item_text(selected_index)
	if not _run_manager.delete_profile(username):
		_profile_delete_confirmation.visible = false
		_profile_status.text = "The profile could not be deleted. Check available storage and try again."
		return
	_profile_delete_confirmation.visible = false
	_profile_status.text = "%s was deleted." % username
	_refresh_profile_options()


func _create_profile() -> void:
	var username := _profile_username.text.strip_edges()
	var validation_error := _run_manager.validate_profile_name(username)
	if not validation_error.is_empty():
		_profile_status.text = validation_error
		return
	if not _run_manager.create_profile(username):
		_profile_status.text = "The profile could not be saved. Check available storage and try again."
		return
	show_title_screen()


func _on_profile_name_submitted(_username: String) -> void:
	_create_profile()


func _clear_overlay() -> void:
	if _overlay_layer != null and is_instance_valid(_overlay_layer):
		_overlay_layer.queue_free()
	_overlay_layer = null


func _toggle_pause() -> void:
	if _is_paused:
		_resume_run_audio()
		_clear_pause_screen()
		get_tree().paused = false
		_audio_manager.play_sfx("ui")
		return

	if _stage == null or _pause_layer != null:
		return

	_is_paused = true
	get_tree().paused = true
	_audio_manager.set_gameplay_paused(true)

	_pause_layer = CanvasLayer.new()
	_pause_layer.name = "PauseMenu"
	_pause_layer.layer = 20
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_pause_layer)

	_pause_root = Control.new()
	_pause_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_pause_root.size = Vector2(1280.0, 720.0)
	_pause_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_layer.add_child(_pause_root)
	_fit_design_canvas(_pause_root)
	_show_pause_menu()


func _show_pause_menu() -> void:
	if _pause_root == null or not is_instance_valid(_pause_root):
		return
	_clear_control_children(_pause_root)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.008, 0.018, 0.84)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_root.add_child(shade)
	var panel := _make_panel(_pause_root, Vector2(352, 114), Vector2(576, 492))
	var content := _panel_content(panel)
	_add_label(content, "RUN PAUSED", Vector2(32, 24), Vector2(496, 52), 38, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "PauseDivider", Vector2(96, 76), Vector2(368, 22))
	_add_label(content, "THE DUNGEON WAITS IN SILENCE.", Vector2(32, 102), Vector2(496, 26), 13, Color("cfaea0"), HORIZONTAL_ALIGNMENT_CENTER)
	var resume_btn := _add_button(content, "RESUME RUN  /  ESC", Vector2(56, 146), Vector2(448, 54), Color.WHITE, _toggle_pause, true)
	resume_btn.add_theme_font_size_override("font_size", 15)
	_add_button(content, "SETTINGS", Vector2(56, 212), Vector2(448, 52), Color.WHITE, _show_settings.bind(true), false)
	var leave_btn := _add_button(content, "RETURN TO MAIN MENU", Vector2(56, 276), Vector2(448, 52), Color.WHITE, _show_abandon_confirmation, false)
	leave_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_SECONDARY_TEX, 12.0, Color(1.0, 0.72, 0.76, 1.0)))
	_add_label(
		content,
		"Leaving ends this attempt and records a defeat.",
		Vector2(42, 336),
		Vector2(476, 26),
		12,
		Color("cfaea0"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_add_color_rect(content, "PauseControlsRule", Vector2(56, 374), Vector2(448, 1), Color("462936"))
	_add_label(
		content,
		"WASD Move  ·  SPACE Attack  ·  1 / 2 / 3 Skills\nQ Swap Weapon  ·  SHIFT Dash  ·  E Potion  ·  Click Lock Target",
		Vector2(36, 384),
		Vector2(488, 64),
		11,
		Color("a8949e"),
		HORIZONTAL_ALIGNMENT_CENTER
	)


func _show_pause_settings() -> void:
	if _pause_root == null or not is_instance_valid(_pause_root):
		return
	_clear_control_children(_pause_root)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.008, 0.018, 0.88)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_root.add_child(shade)
	var panel := _make_panel(_pause_root, Vector2(352, 130), Vector2(576, 460))
	var content := _panel_content(panel)
	_add_label(content, "SETTINGS", Vector2(48, 24), Vector2(464, 52), 38, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "PauseSettingsDivider", Vector2(96, 78), Vector2(368, 22))
	_build_audio_settings(content, 122.0)
	_add_button(content, "BACK TO PAUSE MENU", Vector2(56, 366), Vector2(448, 54), Color.WHITE, _leave_pause_settings, true)


func _leave_pause_settings() -> void:
	_run_manager.save_settings()
	_show_pause_menu()


func _show_abandon_confirmation() -> void:
	if _pause_root == null or not is_instance_valid(_pause_root):
		return
	var dialog := Control.new()
	dialog.name = "AbandonConfirmation"
	dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialog.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	dialog.z_index = 5
	_pause_root.add_child(dialog)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01, 0.008, 0.015, 0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog.add_child(shade)
	var panel := _make_panel(dialog, Vector2(350, 180), Vector2(580, 360))
	var content := _panel_content(panel)
	_add_label(content, "LEAVE THIS RUN?", Vector2(24, 28), Vector2(516, 46), 28, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "AbandonDivider", Vector2(102, 76), Vector2(360, 22))
	var description := _add_label(
		content,
		"Leaving ends the attempt as a defeat.\nYou get 10 scrap and record this survivor as an echo.",
		Vector2(44, 108),
		Vector2(476, 86),
		15,
		Color("d4b6a8"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	description.name = "AbandonDescription"
	_add_button(content, "STAY IN THE DUNGEON", Vector2(40, 232), Vector2(232, 56), Color.WHITE, _show_pause_menu, false)
	_add_button(content, "LEAVE RUN", Vector2(292, 232), Vector2(232, 56), Color.WHITE, _confirm_return_to_menu, true)


func _confirm_return_to_menu() -> void:
	_return_to_menu_after_abandon = true
	_abandon_run()


func _abandon_run() -> void:
	if _stage == null:
		return
	_resume_run_audio()
	_clear_pause_screen()
	get_tree().paused = false
	_stage.call("_finish_run", false)


func _resume_run_audio() -> void:
	if _audio_manager != null:
		_audio_manager.set_gameplay_paused(false)


func _clear_pause_screen() -> void:
	_is_paused = false
	if _pause_layer != null and is_instance_valid(_pause_layer):
		_pause_layer.queue_free()
	_pause_layer = null
	_pause_root = null


func _clear_stage() -> void:
	if _stage != null and is_instance_valid(_stage):
		_stage.end_run()
		_stage.visible = false
	_stage = null


func _add_label(
	parent: Control,
	text: String,
	position: Vector2,
	dimensions: Vector2,
	font_size: int,
	color: Color,
	alignment: int = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var label := Label.new()
	label.text = text
	label.position = position
	label.size = dimensions
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _panel_content(panel: PanelContainer) -> Control:
	var content := Control.new()
	content.name = "Content"
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	content.clip_contents = true
	panel.add_child(content)
	return content


func _clear_control_children(control: Control) -> void:
	for child in control.get_children():
		control.remove_child(child)
		child.queue_free()


func _refresh_responsive_layout() -> void:
	if _screen_root != null and is_instance_valid(_screen_root):
		_fit_design_canvas(_screen_root)
	_fit_design_canvas(_tutorial_root)
	_fit_design_canvas(_profile_root)
	if _pause_root != null and is_instance_valid(_pause_root):
		_fit_design_canvas(_pause_root)


func _fit_design_canvas(control: Control) -> void:
	var layout := get_design_canvas_layout_for_size(get_viewport_rect().size)
	control.scale = Vector2.ONE * float(layout["scale"])
	control.position = layout["offset"]


func get_design_canvas_layout_for_size(viewport_size: Vector2) -> Dictionary:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return {"scale": 1.0, "offset": Vector2.ZERO}
	var scale_factor := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	return {
		"scale": scale_factor,
		"offset": (viewport_size - Vector2(1280.0, 720.0) * scale_factor) * 0.5,
	}


func _add_button(
	parent: Control,
	text: String,
	position: Vector2,
	dimensions: Vector2,
	_color: Color,
	action: Callable,
	primary: bool = false
) -> Button:
	var button := Button.new()
	button.text = text
	button.position = position
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 14)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_color_override("font_color", Color("faf2eb") if primary else Color("f0e8e2"))
	button.add_theme_color_override("font_hover_color", Color("fff6ec"))
	button.add_theme_color_override("font_disabled_color", Color("81777c"))
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var base_tex := BTN_PRIMARY_TEX if primary else BTN_SECONDARY_TEX
	button.add_theme_stylebox_override("normal", _make_gothic_button_style(base_tex))
	button.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX))
	button.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_HOVER_TEX, 12.0, Color(0.86, 0.78, 0.80, 1.0)))
	button.add_theme_stylebox_override("disabled", _button_style(Color("1a151a"), Color("3a2f35"), 2))
	button.add_theme_stylebox_override("focus", _make_gothic_button_style(BTN_HOVER_TEX))
	button.pressed.connect(func() -> void: _audio_manager.play_sfx("ui"))
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _make_panel(parent: Control, position: Vector2, dimensions: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = position
	panel.size = dimensions
	panel.add_theme_stylebox_override("panel", _make_gothic_panel_style())
	parent.add_child(panel)
	return panel


func _make_gothic_panel_style(slice_margin: float = 36.0, content_margin: float = 8.0) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = PANEL_FRAME_TEX
	style.texture_margin_left = slice_margin
	style.texture_margin_top = slice_margin
	style.texture_margin_right = slice_margin
	style.texture_margin_bottom = slice_margin
	style.content_margin_left = content_margin
	style.content_margin_top = content_margin
	style.content_margin_right = content_margin
	style.content_margin_bottom = content_margin
	return style


func _make_gothic_button_style(
	tex: Texture2D,
	left_margin: float = 12.0,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = tex
	style.texture_margin_left = 28.0
	style.texture_margin_top = 14.0
	style.texture_margin_right = 28.0
	style.texture_margin_bottom = 14.0
	style.content_margin_left = left_margin
	style.content_margin_right = 12.0
	style.modulate_color = tint
	return style


func _button_style(background: Color, outline: Color, corner_radius: int = 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = outline
	style.set_border_width_all(1)
	style.corner_radius_top_left = corner_radius
	style.corner_radius_top_right = corner_radius
	style.corner_radius_bottom_left = corner_radius
	style.corner_radius_bottom_right = corner_radius
	style.content_margin_left = 10
	style.content_margin_right = 10
	return style


func _button_style_with_left_margin(
	background: Color,
	outline: Color,
	left_margin: float
) -> StyleBoxFlat:
	var style := _button_style(background, outline, 0)
	style.content_margin_left = left_margin
	return style
