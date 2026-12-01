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
	"weapon": Rect2(0.0, 512.0, 512.0, 512.0),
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
		"description": "Move with WASD / arrow keys. Press Space or attack to strike with your class weapon; use keys 1, 2, and 3 for equipped skills.",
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
		"title": "SOULS & SKILL GACHA",
		"description": "Your very first kill guarantees a Soul (40% drop chance thereafter). Spend Souls in the Forge Gacha to unlock & upgrade 12 class skills!",
	},
	{
		"target": "exit",
		"title": "CLEAR ROOMS & DESCEND",
		"description": "Defeat every enemy and each floor's mini-boss to unlock the exit. Descend ten floors to face the Hollow Warden.",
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
var _selected_equip_slot := 0
var _selected_skill_id := ""
var _subwindow_return := "workshop"
var _last_gacha_results: Array[Dictionary] = []
var _play_gacha_anim := false
var _pending_profile_username := ""
var _class_picker_layer: CanvasLayer
var _gacha_reveal_layer: CanvasLayer
var _gacha_reveal_root: Control
var _gacha_reveal_stage := 0  # 0=closed, 1=summoning, 2=revealed
var _gacha_reveal_results: Array[Dictionary] = []
var _gacha_reveal_tween: Tween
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
	if _gacha_reveal_stage > 0:
		var is_press := (
			(event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
			or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo)
		)
		if is_press:
			_on_gacha_reveal_pressed()
			get_viewport().set_input_as_handled()
		return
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

	var full_buttons := [
		{"number": "01", "text": "ENTER THE DUNGEON", "primary": true, "action": _begin_run, "y": 462.0, "h": 48.0},
		{"number": "02", "text": "PERMANENT UPGRADES", "primary": false, "action": _show_workshop.bind(false, 0, false), "y": 518.0, "h": 44.0},
	]
	for menu_button in full_buttons:
		var is_primary := bool(menu_button["primary"])
		var button := _add_button(
			_screen_root,
			str(menu_button["text"]),
			Vector2(72.0, float(menu_button["y"])),
			Vector2(484.0, float(menu_button["h"])),
			Color.WHITE,
			menu_button["action"],
			is_primary
		)
		button.add_theme_font_size_override("font_size", 17 if is_primary else 15)
		button.add_theme_color_override("font_color", Color("faf2eb") if is_primary else Color("efe5df"))
		button.add_theme_color_override("font_hover_color", Color("fff4e8"))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX if is_primary else BTN_SECONDARY_TEX, 72.0))
		button.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 72.0))
		button.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_HOVER_TEX, 72.0, Color(0.88, 0.80, 0.82, 1.0)))
		button.add_theme_stylebox_override("focus", _make_gothic_button_style(BTN_HOVER_TEX, 72.0))
		var number_label := _add_label(
			button,
			str(menu_button["number"]),
			Vector2(28.0, 0.0),
			Vector2(36.0, button.size.y),
			13,
			Color("ffd296") if is_primary else Color("ff6574")
		)
		number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var chevron := _add_label(
			button,
			"›",
			Vector2(button.size.x - 44.0, 0.0),
			Vector2(24.0, button.size.y),
			22,
			Color("ffd296") if is_primary else Color("a87e8c"),
			HORIZONTAL_ALIGNMENT_CENTER
		)
		chevron.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var split_rows := [
		[
			{"number": "03", "text": "SKILLS & LOADOUT", "tint": Color(0.76, 0.90, 1.0, 1.0), "num_col": Color("86d6ff"), "action": _show_skills_window.bind("menu")},
			{"number": "04", "text": "SOUL GACHA", "tint": Color(1.0, 0.88, 0.58, 1.0), "num_col": Color("ffd048"), "action": _show_gacha_window.bind("menu")},
		],
		[
			{"number": "05", "text": "SETTINGS", "tint": Color.WHITE, "num_col": Color("ff6574"), "action": _show_settings.bind(false)},
			{"number": "06", "text": "EXIT GAME", "tint": Color.WHITE, "num_col": Color("ff6574"), "action": _exit_game},
		],
	]
	for r_idx in range(split_rows.size()):
		var row_items: Array = split_rows[r_idx]
		var ry := 570.0 + float(r_idx) * 52.0
		for c_idx in range(row_items.size()):
			var item: Dictionary = row_items[c_idx]
			var bx := 72.0 + float(c_idx) * 248.0
			var sbtn := _add_button(
				_screen_root,
				str(item["text"]),
				Vector2(bx, ry),
				Vector2(236.0, 44.0),
				Color.WHITE,
				item["action"],
				false
			)
			sbtn.add_theme_font_size_override("font_size", 13)
			sbtn.add_theme_color_override("font_color", Color("f2eae4"))
			sbtn.add_theme_color_override("font_hover_color", Color("fff8ec"))
			sbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var tint: Color = item["tint"]
			sbtn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_SECONDARY_TEX, 54.0, tint))
			sbtn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint))
			sbtn.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint.darkened(0.14)))
			sbtn.add_theme_stylebox_override("focus", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint))
			var num_lbl := _add_label(sbtn, str(item["number"]), Vector2(20.0, 0.0), Vector2(30.0, sbtn.size.y), 11, item["num_col"])
			num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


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
		int(_run_manager.get_progress_snapshot()["souls"]),
		_run_manager.should_guarantee_first_kill_soul()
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
	if not _stage.first_kill_soul_claimed.is_connected(_on_stage_first_kill_soul_claimed):
		_stage.first_kill_soul_claimed.connect(_on_stage_first_kill_soul_claimed)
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


func _on_stage_first_kill_soul_claimed() -> void:
	_run_manager.claim_first_kill_soul_guarantee()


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
		var class_def_l := _run_manager.get_class_definition()
		_add_label(workshop_content, "FORGE &\nSANCTUM", Vector2(32, 88), Vector2(398, 124), 48, Color("f6efe4"))
		_add_ornamental_divider(workshop_content, "WorkshopDivider", Vector2(32, 218), Vector2(376, 26))
		_add_label(
			workshop_content,
			"CLASS: %s (%s)\nSpend Scrap on stats, summon class skills in the Soul Gacha, and equip up to 3 skills!" % [str(class_def_l["name"]), str(class_def_l["weapon_name"])],
			Vector2(34, 250),
			Vector2(386, 98),
			13,
			Color("cfb09e")
		)

	var card := _make_panel(workshop_content, Vector2(452, 22), Vector2(680, 598))
	card.name = "UpgradeCard"
	var card_content := _panel_content(card)

	_add_label(card_content, "SCRAP", Vector2(20, 10), Vector2(110, 18), 10, Color("e3b57f"))
	_add_label(card_content, "%d" % points, Vector2(20, 28), Vector2(124, 34), 24, Color("ffd28d"))
	_add_label(card_content, "SOULS", Vector2(150, 10), Vector2(110, 18), 10, Color("86d6ff"))
	_add_label(card_content, "%d" % souls, Vector2(150, 28), Vector2(120, 34), 24, Color("a6e3ff"))
	_add_label(card_content, "PERMANENT STAT FORGE", Vector2(310, 24), Vector2(326, 28), 15, Color("f6efe4"), HORIZONTAL_ALIGNMENT_RIGHT)
	_add_color_rect(card_content, "CardHeaderRule", Vector2(18, 72), Vector2(620, 1), Color("3c2430"))

	var upgrades: Dictionary = snapshot["upgrades"]
	var stats: Dictionary = _run_manager.get_player_stats()
	var cdef := _run_manager.get_class_definition()
	var rows := [
		{"id": "health", "name": "VITALS", "detail": "+20 MAX HP  /  NOW %d" % int(stats["max_health"])},
		{"id": "damage", "name": "POWER", "detail": "+2 BASE DAMAGE  /  NOW %d" % int(stats["attack_damage"])},
		{"id": "speed", "name": "MOBILITY", "detail": "+10 SPEED  /  NOW %d" % int(stats["move_speed"])},
		{"id": "weapon", "name": str(cdef["weapon_name"]), "detail": "+10%% CLASS WEAPON & SKILL DMG  /  %.0f%% TOTAL" % (float(stats["weapon_damage_multiplier"]) * 100.0)},
	]

	var row_y := 94.0
	var row_step := 106.0
	for row in rows:
		var upgrade_id: String = row["id"]
		var definition: Dictionary = PersistentRunManager.UPGRADE_DEFINITIONS[upgrade_id]
		var level := int(upgrades.get(upgrade_id, 0))
		var maximum_level := int(PersistentRunManager.UPGRADE_MAX_LEVELS[upgrade_id])
		var price := int(_run_manager.get_upgrade_cost(upgrade_id))
		var maxed := _run_manager.is_upgrade_maxed(upgrade_id)
		var can_afford := not maxed and points >= price

		var row_bg := Panel.new()
		row_bg.position = Vector2(14.0, row_y - 4.0)
		row_bg.size = Vector2(628.0, 92.0)
		row_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row_style := StyleBoxFlat.new()
		row_style.bg_color = Color(0.048, 0.030, 0.044, 0.92) if can_afford else Color(0.032, 0.022, 0.032, 0.85)
		row_style.border_color = Color("5e3442") if can_afford else Color("2c1e26")
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(3)
		row_bg.add_theme_stylebox_override("panel", row_style)
		card_content.add_child(row_bg)

		var icon_frame := ColorRect.new()
		icon_frame.position = Vector2(20.0, row_y + 15.0)
		icon_frame.size = Vector2(54.0, 54.0)
		icon_frame.color = Color("191019")
		icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_content.add_child(icon_frame)

		var upgrade_icon := TextureRect.new()
		upgrade_icon.name = "%sIcon" % upgrade_id
		if upgrade_id == "weapon":
			upgrade_icon.texture = load(str(cdef["emblem_path"])) as Texture2D
		else:
			var icon_texture := AtlasTexture.new()
			icon_texture.atlas = UPGRADE_ICON_ATLAS
			icon_texture.region = UPGRADE_ICON_REGIONS[upgrade_id]
			upgrade_icon.texture = icon_texture
		upgrade_icon.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		upgrade_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		upgrade_icon.stretch_mode = TextureRect.STRETCH_SCALE
		upgrade_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		upgrade_icon.position = Vector2(22.0, row_y + 17.0)
		card_content.add_child(upgrade_icon)
		upgrade_icon.size = Vector2(50.0, 50.0)

		_add_label(
			card_content,
			"%s  /  %02d OF %02d" % [str(row["name"]), level, maximum_level],
			Vector2(84, row_y + 2),
			Vector2(376, 22),
			13,
			Color("f0f0e4") if can_afford else Color("cdc7c4")
		)
		_add_label(card_content, row["detail"], Vector2(84, row_y + 24), Vector2(376, 20), 11, Color("d4c0b8"))
		_add_label(card_content, str(definition["description"]), Vector2(84, row_y + 44), Vector2(376, 18), 10, Color("9e8e94"))

		var bar_bg := _add_color_rect(card_content, "%sProgressBg" % upgrade_id, Vector2(84.0, row_y + 70.0), Vector2(368.0, 5.0), Color("1d121a"))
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
			Vector2(470, row_y + 18),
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

	# Dedicated separate-window launchers on the left sanctum panel
	var nav_y := 386.0 if between_runs else 372.0
	var skills_win_btn := _add_button(
		workshop_content,
		"SKILLS & LOADOUT",
		Vector2(32.0, nav_y),
		Vector2(191.0, 48.0),
		Color.WHITE,
		_show_skills_window.bind("workshop"),
		false
	)
	skills_win_btn.name = "OpenSkillsWindowButton"
	skills_win_btn.add_theme_font_size_override("font_size", 12)
	skills_win_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.66, 0.88, 1.0, 1.0)))
	skills_win_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(0.78, 0.94, 1.0, 1.0)))

	var gacha_win_btn := _add_button(
		workshop_content,
		"SOUL GACHA (%d)" % souls,
		Vector2(235.0, nav_y),
		Vector2(191.0, 48.0),
		Color.WHITE,
		_show_gacha_window.bind("workshop"),
		false
	)
	gacha_win_btn.name = "OpenGachaWindowButton"
	gacha_win_btn.add_theme_font_size_override("font_size", 12)
	gacha_win_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(1.0, 0.84, 0.44, 1.0)))
	gacha_win_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(1.0, 0.92, 0.62, 1.0)))

	if between_runs:
		var echoes := int(snapshot["echo_count"])
		var echo_label := "HISTORY  /  %d ECHO RECORD" % echoes if echoes == 1 else "HISTORY  /  %d ECHO RECORDS" % echoes
		_add_label(card_content, echo_label, Vector2(20, 554), Vector2(580, 22), 11, Color("b18c9a"))
		var next_run_btn := _add_button(workshop_content, "START THE NEXT RUN", Vector2(32, 452), Vector2(394, 54), Color.WHITE, _start_run, true)
		next_run_btn.add_theme_font_size_override("font_size", 15)
		_add_button(workshop_content, "RETURN TO MAIN MENU", Vector2(32, 518), Vector2(394, 48), Color.WHITE, show_title_screen, false)
	else:
		_add_label(card_content, "UPGRADE COSTS ESCALATE WITH EVERY RANK  ·  DIE, FORGE, AND RETURN STRONGER", Vector2(18, 554), Vector2(624, 22), 10, Color("a89a9e"))
		var back_btn := _add_button(workshop_content, "BACK TO THE FACILITY LOG", Vector2(32, 444), Vector2(394, 54), Color.WHITE, show_title_screen, false)
		back_btn.add_theme_font_size_override("font_size", 14)


# ==============================================================================
# DEDICATED FULL-SIZE SKILLS & LOADOUT WINDOW (Separate from Forge & Gacha)
# ==============================================================================
func _show_skills_window(return_target: String = "") -> void:
	if not return_target.is_empty():
		_subwindow_return = return_target
	_clear_screen()
	_tutorial_button.visible = false
	_profile_button.visible = false
	_create_screen_layer(WORKSHOP_BACKGROUND_PATH, 0.42)

	var win := _make_panel(_screen_root, Vector2(44, 24), Vector2(1192, 672))
	win.name = "SkillsWindow"
	var content := _panel_content(win)

	var cdef := _run_manager.get_class_definition()
	var class_skills := ClassSkillCatalog.get_skills_for_class(_run_manager.player_class)
	var equipped := _run_manager.get_equipped_skills()
	var snapshot: Dictionary = _run_manager.get_progress_snapshot()
	var souls := int(snapshot["souls"])

	# Ensure a valid selected skill for the inspector
	var unlocked_count := 0
	var valid_sel := false
	for sd in class_skills:
		var sid_c := str(sd["id"])
		if _run_manager.get_skill_level(sid_c) >= 1:
			unlocked_count += 1
		if sid_c == _selected_skill_id:
			valid_sel = true
	if not valid_sel and not class_skills.is_empty():
		_selected_skill_id = equipped[0] if not equipped[0].is_empty() else str(class_skills[0]["id"])

	# Header bar
	var emblem := TextureRect.new()
	emblem.position = Vector2(18.0, 10.0)
	emblem.size = Vector2(46.0, 46.0)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture = load(str(cdef["emblem_path"])) as Texture2D
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(emblem)

	_add_label(content, "%s  SKILL GRIMOIRE & LOADOUT" % str(cdef["name"]), Vector2(74, 8), Vector2(520, 30), 22, Color("f6efe4"))
	_add_label(
		content,
		"WEAPON: %s   ·   %d / 12 UNLOCKED   ·   EQUIP UP TO 3 SKILLS" % [str(cdef["weapon_name"]), unlocked_count],
		Vector2(74, 38),
		Vector2(560, 20),
		11,
		Color("9cc6e6")
	)

	var open_gacha_btn := _add_button(content, "SOUL GACHA (%d) ›" % souls, Vector2(822, 12), Vector2(194, 42), Color.WHITE, _show_gacha_window.bind(_subwindow_return), false)
	open_gacha_btn.name = "SkillsToGachaButton"
	open_gacha_btn.add_theme_font_size_override("font_size", 12)
	open_gacha_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(1.0, 0.84, 0.44, 1.0)))
	open_gacha_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(1.0, 0.92, 0.62, 1.0)))

	var back_btn := _add_button(content, "BACK", Vector2(1028, 12), Vector2(118, 42), Color.WHITE, _return_from_subwindow, false)
	back_btn.name = "SkillsBackButton"
	back_btn.add_theme_font_size_override("font_size", 12)

	_add_color_rect(content, "SkillsHeaderRule", Vector2(16, 66), Vector2(1130, 1), Color("462e3c"))

	# ---- LEFT COLUMN: Active 3-Slot Loadout + Detailed Skill Inspector ----
	_add_label(content, "ACTIVE LOADOUT  (SELECT SLOT TO EQUIP · KEYS 1 / 2 / 3)", Vector2(18, 76), Vector2(364, 18), 10, Color("ffd28d"))
	for slot_i in range(ClassSkillCatalog.EQUIP_SLOT_COUNT):
		var sy := 98.0 + float(slot_i) * 70.0
		var sid := equipped[slot_i]
		var is_selected := slot_i == _selected_equip_slot
		var slot_panel := Panel.new()
		slot_panel.position = Vector2(18.0, sy)
		slot_panel.size = Vector2(358.0, 62.0)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.088, 0.058, 0.102, 0.96) if is_selected else Color(0.038, 0.032, 0.054, 0.92)
		st.border_color = Color("ffd048") if is_selected else (Color("68a8de") if not sid.is_empty() else Color("362c42"))
		st.set_border_width_all(2 if is_selected else 1)
		st.set_corner_radius_all(4)
		slot_panel.add_theme_stylebox_override("panel", st)
		content.add_child(slot_panel)

		var select_btn := Button.new()
		select_btn.position = Vector2.ZERO
		select_btn.size = Vector2(318.0, 62.0)
		select_btn.flat = true
		select_btn.focus_mode = Control.FOCUS_NONE
		select_btn.pressed.connect(_select_equip_slot.bind(slot_i))
		slot_panel.add_child(select_btn)

		var ico_bg := ColorRect.new()
		ico_bg.position = Vector2(8.0, 7.0)
		ico_bg.size = Vector2(48.0, 48.0)
		ico_bg.color = Color("16101d")
		ico_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(ico_bg)

		var icon_rect := TextureRect.new()
		icon_rect.position = Vector2(10.0, 9.0)
		icon_rect.size = Vector2(44.0, 44.0)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not sid.is_empty():
			icon_rect.texture = load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
		slot_panel.add_child(icon_rect)

		if sid.is_empty():
			_add_label(slot_panel, "SLOT [%d]  ·  EMPTY" % (slot_i + 1), Vector2(64, 12), Vector2(246, 20), 12, Color("a6b0c4"))
			_add_label(slot_panel, "TARGET SLOT — CLICK A SKILL TO EQUIP" if is_selected else "CLICK TO TARGET THIS SLOT", Vector2(64, 34), Vector2(246, 18), 10, Color("ffd048") if is_selected else Color("72788a"))
		else:
			var sdef := ClassSkillCatalog.get_skill_def(sid)
			var lv := _run_manager.get_skill_level(sid)
			_add_label(slot_panel, "[%d]  %s" % [slot_i + 1, str(sdef["name"])], Vector2(64, 10), Vector2(246, 20), 12, Color("f6efe4"))
			_add_label(slot_panel, "LV.%d / 5   ·   %.1fs COOLDOWN" % [lv, float(sdef["cooldown"])], Vector2(64, 34), Vector2(246, 18), 10, Color("86d6ff"))
			var clr_btn := _add_button(slot_panel, "×", Vector2(322, 16), Vector2(28, 30), Color("4a1c28"), _unequip_slot.bind(slot_i), false)
			clr_btn.add_theme_font_size_override("font_size", 14)

	# Selected Skill Detailed Inspector Panel
	var insp := Panel.new()
	insp.name = "SkillInspectorPanel"
	insp.position = Vector2(18.0, 316.0)
	insp.size = Vector2(358.0, 304.0)
	var insp_st := StyleBoxFlat.new()
	insp_st.bg_color = Color(0.042, 0.030, 0.058, 0.95)
	insp_st.border_color = Color("5a3b52")
	insp_st.set_border_width_all(2)
	insp_st.set_corner_radius_all(4)
	insp.add_theme_stylebox_override("panel", insp_st)
	content.add_child(insp)

	var sel_def := ClassSkillCatalog.get_skill_def(_selected_skill_id)
	if not sel_def.is_empty():
		var sel_rar := str(sel_def.get("rarity", "common"))
		var sel_col: Color = ClassSkillCatalog.RARITY_COLORS.get(sel_rar, Color("9ab0c8"))
		var sel_lv := _run_manager.get_skill_level(_selected_skill_id)
		var sel_unlocked := sel_lv >= 1
		var sel_maxed := _run_manager.is_skill_maxed(_selected_skill_id)
		var sel_shards := _run_manager.get_skill_shards(_selected_skill_id)
		var sel_cost := _run_manager.get_skill_shard_upgrade_cost(_selected_skill_id)
		var sel_can_upg := _run_manager.can_upgrade_skill(_selected_skill_id)
		var sel_eq_slot := _run_manager.get_equipped_slot_of(_selected_skill_id)

		_add_label(insp, "SELECTED SKILL", Vector2(14, 10), Vector2(180, 16), 10, Color("b49ab0"))
		_add_label(insp, str(ClassSkillCatalog.RARITY_LABELS.get(sel_rar, "COMMON")), Vector2(198, 10), Vector2(146, 18), 11, sel_col, HORIZONTAL_ALIGNMENT_RIGHT)

		var frame_ico := Panel.new()
		frame_ico.position = Vector2(14.0, 34.0)
		frame_ico.size = Vector2(78.0, 78.0)
		var fic_st := StyleBoxFlat.new()
		fic_st.bg_color = Color("160f1e")
		fic_st.border_color = sel_col
		fic_st.set_border_width_all(2)
		fic_st.set_corner_radius_all(4)
		frame_ico.add_theme_stylebox_override("panel", fic_st)
		insp.add_child(frame_ico)

		var big_ico := TextureRect.new()
		big_ico.position = Vector2(5.0, 5.0)
		big_ico.size = Vector2(68.0, 68.0)
		big_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		big_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		big_ico.texture = load(ClassSkillCatalog.get_skill_icon_path(_selected_skill_id)) as Texture2D
		big_ico.modulate = Color.WHITE if sel_unlocked else Color(0.45, 0.42, 0.52, 0.85)
		frame_ico.add_child(big_ico)

		_add_label(insp, str(sel_def["name"]), Vector2(104, 34), Vector2(240, 26), 16, Color("f8f2ea"))
		var rank_str := ("RANK  LV.%d / 5" % sel_lv) if sel_unlocked else "LOCKED — SUMMON IN GACHA"
		_add_label(insp, rank_str, Vector2(104, 62), Vector2(240, 20), 11, Color("86d6ff") if sel_unlocked else Color("e88496"))
		_add_label(insp, "COOLDOWN: %.1fs  ·  DMG x%.2f" % [float(sel_def["cooldown"]), float(sel_def.get("damage_mult", 1.5))], Vector2(104, 84), Vector2(240, 20), 10, Color("d8c6b8"))

		var desc_lbl := _add_label(insp, str(sel_def["description"]), Vector2(14, 122), Vector2(330, 56), 12, Color("d8ced8"))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		var shard_tex_i := load(ClassSkillCatalog.SHARD_ICON_PATH) as Texture2D
		if shard_tex_i != null:
			var si := TextureRect.new()
			si.position = Vector2(14.0, 182.0)
			si.size = Vector2(22.0, 22.0)
			si.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			si.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			si.texture = shard_tex_i
			insp.add_child(si)
		var shard_info := (
			"MAX RANK ACHIEVED!"
			if sel_maxed
			else ("SHARDS: %d / %d  (+12%% DMG & -5%% CD PER RANK)" % [sel_shards, sel_cost] if sel_unlocked else "SHARDS OWNED: %d" % sel_shards)
		)
		_add_label(insp, shard_info, Vector2(42, 184), Vector2(302, 20), 10, Color("ffd28d") if sel_maxed else Color("8ce8ff"))

		var eq_text := ("EQUIPPED IN SLOT [%d]" % (sel_eq_slot + 1)) if sel_eq_slot >= 0 else ("EQUIP TO SLOT [%d]" % (_selected_equip_slot + 1))
		var eq_btn := _add_button(insp, eq_text, Vector2(14, 212), Vector2(330, 38), Color("284862"), _equip_skill_to_selected.bind(_selected_skill_id), sel_unlocked and sel_eq_slot < 0)
		eq_btn.add_theme_font_size_override("font_size", 12)
		eq_btn.disabled = not sel_unlocked

		var upg_text := "MAX RANK" if sel_maxed else ("UPGRADE RANK  (%d SHARDS)" % sel_cost if sel_unlocked else "PULL IN SOUL GACHA TO UNLOCK")
		var upg_btn := _add_button(insp, upg_text, Vector2(14, 256), Vector2(330, 38), Color("31544b"), _upgrade_skill_shards.bind(_selected_skill_id), sel_can_upg)
		upg_btn.add_theme_font_size_override("font_size", 12)
		upg_btn.disabled = not sel_can_upg

	# ---- RIGHT COLUMN: Spacious 3x4 Grid of all 12 Class Skills ----
	_add_label(content, "ALL 12 %s SKILLS  (CLICK TO INSPECT · EQUIP OR UPGRADE)" % str(cdef["name"]), Vector2(394, 76), Vector2(750, 18), 10, Color("e3b57f"))
	var shard_tex := load(ClassSkillCatalog.SHARD_ICON_PATH) as Texture2D
	var grid_x0 := 394.0
	var grid_y0 := 98.0
	var card_w := 244.0
	var card_h := 124.0
	var gap_x := 10.0
	var gap_y := 10.0

	for idx in range(class_skills.size()):
		var sdef: Dictionary = class_skills[idx]
		var sid := str(sdef["id"])
		var rar := str(sdef.get("rarity", "common"))
		var rar_col: Color = ClassSkillCatalog.RARITY_COLORS.get(rar, Color("9ab0c8"))
		var lv := _run_manager.get_skill_level(sid)
		var unlocked := lv >= 1
		var maxed := _run_manager.is_skill_maxed(sid)
		var shards := _run_manager.get_skill_shards(sid)
		var shard_cost := _run_manager.get_skill_shard_upgrade_cost(sid)
		var eq_slot := _run_manager.get_equipped_slot_of(sid)
		var is_sel := sid == _selected_skill_id

		var col := idx % 3
		var row := int(idx / 3)
		var cx := grid_x0 + float(col) * (card_w + gap_x)
		var cy := grid_y0 + float(row) * (card_h + gap_y)

		var item := Panel.new()
		item.position = Vector2(cx, cy)
		item.size = Vector2(card_w, card_h)
		var ist := StyleBoxFlat.new()
		ist.bg_color = Color(0.075, 0.052, 0.104, 0.96) if is_sel else (Color(0.044, 0.036, 0.064, 0.94) if unlocked else Color(0.024, 0.022, 0.032, 0.88))
		ist.border_color = Color("ffd048") if is_sel else (rar_col if unlocked else Color("2b2434"))
		ist.set_border_width_all(2 if (is_sel or eq_slot >= 0) else 1)
		ist.set_corner_radius_all(4)
		item.add_theme_stylebox_override("panel", ist)
		content.add_child(item)

		var pick_btn := Button.new()
		pick_btn.position = Vector2.ZERO
		pick_btn.size = Vector2(card_w, 86.0)
		pick_btn.flat = true
		pick_btn.focus_mode = Control.FOCUS_NONE
		pick_btn.pressed.connect(_select_skill_for_inspector.bind(sid))
		item.add_child(pick_btn)

		var icon := TextureRect.new()
		icon.position = Vector2(10.0, 10.0)
		icon.size = Vector2(54.0, 54.0)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
		icon.modulate = Color.WHITE if unlocked else Color(0.36, 0.34, 0.44, 0.78)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_child(icon)

		_add_label(item, str(sdef["name"]), Vector2(72, 8), Vector2(164, 20), 11, Color("f6efe4") if unlocked else Color("8a8294"))
		_add_label(item, str(ClassSkillCatalog.RARITY_LABELS.get(rar, "COMMON")), Vector2(72, 27), Vector2(100, 16), 9, rar_col)
		var lv_txt := ("LV.%d/5" % lv) if unlocked else "LOCKED"
		_add_label(item, lv_txt, Vector2(168, 27), Vector2(68, 16), 9, Color("86d6ff") if unlocked else Color("b47c8a"), HORIZONTAL_ALIGNMENT_RIGHT)
		_add_label(item, "%.1fs CD" % float(sdef["cooldown"]), Vector2(72, 46), Vector2(160, 16), 10, Color("b8aebc"))

		if shard_tex != null:
			var s_ico := TextureRect.new()
			s_ico.position = Vector2(10.0, 92.0)
			s_ico.size = Vector2(18.0, 18.0)
			s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			s_ico.texture = shard_tex
			s_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			item.add_child(s_ico)
		var sh_txt := "MAX" if maxed else ("%d/%d" % [shards, shard_cost] if unlocked else "%d" % shards)
		_add_label(item, sh_txt, Vector2(30, 92), Vector2(54, 18), 10, Color("ffd28d") if maxed else Color("8ce8ff"))

		var q_eq_lbl := ("SLOT [%d]" % (eq_slot + 1)) if eq_slot >= 0 else "EQUIP"
		var q_eq := _add_button(item, q_eq_lbl, Vector2(86, 86), Vector2(74, 30), Color("284862"), _equip_skill_to_selected.bind(sid), unlocked and eq_slot < 0)
		q_eq.add_theme_font_size_override("font_size", 10)
		q_eq.disabled = not unlocked

		var can_u := _run_manager.can_upgrade_skill(sid)
		var q_upg_lbl := "MAX" if maxed else "UPG"
		var q_upg := _add_button(item, q_upg_lbl, Vector2(166, 86), Vector2(68, 30), Color("31544b"), _upgrade_skill_shards.bind(sid), can_u)
		q_upg.add_theme_font_size_override("font_size", 10)
		q_upg.disabled = not can_u


# ==============================================================================
# DEDICATED FULL-SIZE SOUL GACHA ALTAR WINDOW (Separate from Forge & Skills)
# ==============================================================================
func _show_gacha_window(return_target: String = "") -> void:
	if not return_target.is_empty():
		_subwindow_return = return_target
	_clear_screen()
	_tutorial_button.visible = false
	_profile_button.visible = false
	_create_screen_layer(MENU_BACKGROUND_PATH, 0.36)

	var win := _make_panel(_screen_root, Vector2(44, 24), Vector2(1192, 672))
	win.name = "GachaWindow"
	var content := _panel_content(win)

	var cdef := _run_manager.get_class_definition()
	var snapshot: Dictionary = _run_manager.get_progress_snapshot()
	var souls := int(snapshot["souls"])

	# Header bar
	var emblem := TextureRect.new()
	emblem.position = Vector2(18.0, 10.0)
	emblem.size = Vector2(46.0, 46.0)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture = load(str(cdef["emblem_path"])) as Texture2D
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(emblem)

	_add_label(content, "%s  SOUL SUMMON ALTAR" % str(cdef["name"]), Vector2(74, 8), Vector2(540, 30), 22, Color("ffe4a8"))
	_add_label(content, "SUMMON 12 UNIQUE CLASS SKILLS  ·  DUPLICATES AWARD SKILL SHARDS", Vector2(74, 38), Vector2(560, 20), 11, Color("c8badc"))

	# Glowing Souls Pill
	var soul_pill := Panel.new()
	soul_pill.position = Vector2(656.0, 12.0)
	soul_pill.size = Vector2(154.0, 42.0)
	var sp_st := StyleBoxFlat.new()
	sp_st.bg_color = Color(0.055, 0.088, 0.135, 0.95)
	sp_st.border_color = Color("76d4ff")
	sp_st.set_border_width_all(2)
	sp_st.set_corner_radius_all(4)
	soul_pill.add_theme_stylebox_override("panel", sp_st)
	content.add_child(soul_pill)
	_add_label(soul_pill, "SOULS:  %d" % souls, Vector2(8, 8), Vector2(138, 26), 15, Color("a6e8ff"), HORIZONTAL_ALIGNMENT_CENTER)

	var open_skills_btn := _add_button(content, "SKILLS & LOADOUT ›", Vector2(822, 12), Vector2(194, 42), Color.WHITE, _show_skills_window.bind(_subwindow_return), false)
	open_skills_btn.name = "GachaToSkillsButton"
	open_skills_btn.add_theme_font_size_override("font_size", 12)
	open_skills_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.66, 0.88, 1.0, 1.0)))
	open_skills_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(0.78, 0.94, 1.0, 1.0)))

	var back_btn := _add_button(content, "BACK", Vector2(1028, 12), Vector2(118, 42), Color.WHITE, _return_from_subwindow, false)
	back_btn.name = "GachaBackButton"
	back_btn.add_theme_font_size_override("font_size", 12)

	_add_color_rect(content, "GachaHeaderRule", Vector2(16, 66), Vector2(1130, 1), Color("4a3246"))

	# ---- UPPER SUMMON SHOWCASE BANNER ----
	var showcase := Panel.new()
	showcase.position = Vector2(18.0, 78.0)
	showcase.size = Vector2(1128.0, 232.0)
	var sc_st := StyleBoxFlat.new()
	sc_st.bg_color = Color(0.036, 0.022, 0.052, 0.95)
	sc_st.border_color = Color("865c36")
	sc_st.set_border_width_all(2)
	sc_st.set_corner_radius_all(4)
	showcase.add_theme_stylebox_override("panel", sc_st)
	content.add_child(showcase)

	var banner := TextureRect.new()
	banner.position = Vector2(2.0, 2.0)
	banner.size = Vector2(1124.0, 228.0)
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.texture = load(ClassSkillCatalog.GACHA_BANNER_PATH) as Texture2D
	banner.modulate = Color(1.0, 1.0, 1.0, 0.62)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showcase.add_child(banner)

	var scrim := ColorRect.new()
	scrim.position = Vector2(2.0, 2.0)
	scrim.size = Vector2(1124.0, 228.0)
	scrim.color = Color(0.02, 0.012, 0.032, 0.56)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	showcase.add_child(scrim)

	# Featured Legendary + Epic Skills Preview on left
	_add_label(showcase, "FEATURED %s SUMMONS" % str(cdef["name"]), Vector2(24, 16), Vector2(620, 24), 16, Color("ffd87a"))
	var featured_skills: Array[Dictionary] = []
	for sd in ClassSkillCatalog.get_skills_for_class(_run_manager.player_class):
		if str(sd.get("rarity", "")) in ["legendary", "epic"]:
			featured_skills.append(sd)
	featured_skills.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("rarity", "")) == "legendary" and str(b.get("rarity", "")) != "legendary"
	)
	for fi in range(mini(4, featured_skills.size())):
		var fdef: Dictionary = featured_skills[fi]
		var fsid := str(fdef["id"])
		var frar := str(fdef.get("rarity", "epic"))
		var fcol: Color = ClassSkillCatalog.RARITY_COLORS.get(frar, Color("c864ff"))
		var fx := 24.0 + float(fi) * 156.0
		var fbox := Panel.new()
		fbox.position = Vector2(fx, 48.0)
		fbox.size = Vector2(146.0, 102.0)
		var fst := StyleBoxFlat.new()
		fst.bg_color = Color(0.05, 0.032, 0.074, 0.90)
		fst.border_color = fcol
		fst.set_border_width_all(2)
		fst.set_corner_radius_all(4)
		fbox.add_theme_stylebox_override("panel", fst)
		showcase.add_child(fbox)

		var fico := TextureRect.new()
		fico.position = Vector2(45.0, 10.0)
		fico.size = Vector2(56.0, 56.0)
		fico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fico.texture = load(ClassSkillCatalog.get_skill_icon_path(fsid)) as Texture2D
		fbox.add_child(fico)

		_add_label(fbox, str(fdef["name"]), Vector2(6, 68), Vector2(134, 16), 9, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(fbox, str(ClassSkillCatalog.RARITY_LABELS.get(frar, "")), Vector2(6, 84), Vector2(134, 14), 8, fcol, HORIZONTAL_ALIGNMENT_CENTER)

	_add_label(showcase, "RATES:   COMMON 52%%   ·   RARE 30%%   ·   EPIC 14%%   ·   LEGENDARY 4%%", Vector2(24, 164), Vector2(640, 20), 11, Color("9ad8ff"))
	_add_label(showcase, "10x SUMMON SAVES 10%% (9 SOULS) AND GUARANTEES AT LEAST ONE RARE+ SKILL!", Vector2(24, 188), Vector2(640, 22), 12, Color("ffd048"))

	# Right side: Big Summon 1x & Summon 10x Buttons
	var can_1 := _run_manager.can_afford_gacha(1)
	var btn_1 := _add_button(
		showcase,
		"SUMMON 1x   —   1 SOUL",
		Vector2(692, 34),
		Vector2(408, 62),
		Color("2a4d66"),
		_do_gacha_pull.bind(1),
		can_1
	)
	btn_1.name = "GachaPull1Button"
	btn_1.add_theme_font_size_override("font_size", 16)
	btn_1.disabled = not can_1

	var can_10 := _run_manager.can_afford_gacha(10)
	var btn_10 := _add_button(
		showcase,
		"SUMMON 10x   —   9 SOULS  (-10%%)",
		Vector2(692, 110),
		Vector2(408, 66),
		Color("5a3818"),
		_do_gacha_pull.bind(10),
		can_10
	)
	btn_10.name = "GachaPull10Button"
	btn_10.add_theme_font_size_override("font_size", 16)
	btn_10.disabled = not can_10
	if can_10:
		btn_10.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(1.0, 0.86, 0.45, 1.0)))
		btn_10.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(1.0, 0.94, 0.62, 1.0)))

	_add_label(showcase, "First kill guarantees 1 Soul  ·  40% mob drop  ·  Mini-bosses drop 2 Souls", Vector2(692, 188), Vector2(408, 22), 10, Color("c4b8cc"), HORIZONTAL_ALIGNMENT_CENTER)

	# ---- LOWER RESULTS CHAMBER ----
	var chamber := Panel.new()
	chamber.position = Vector2(18.0, 322.0)
	chamber.size = Vector2(1128.0, 298.0)
	var ch_st := StyleBoxFlat.new()
	ch_st.bg_color = Color(0.032, 0.022, 0.044, 0.94)
	ch_st.border_color = Color("462e42")
	ch_st.set_border_width_all(1)
	ch_st.set_corner_radius_all(4)
	chamber.add_theme_stylebox_override("panel", ch_st)
	content.add_child(chamber)

	if _last_gacha_results.is_empty():
		_add_label(chamber, "OFFER SOULS TO AWAKEN CLASS SKILLS", Vector2(40, 102), Vector2(1048, 36), 22, Color("f4e6ce"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(chamber, "Press SUMMON 1x or SUMMON 10x above to invoke the full-screen Soul Ritual.\nDuplicates automatically convert into Skill Shards to upgrade your skills in the Skills & Loadout window.", Vector2(120, 148), Vector2(888, 56), 13, Color("b8aac8"), HORIZONTAL_ALIGNMENT_CENTER)
		return

	_add_label(chamber, "RECENT SUMMON RESULTS", Vector2(20, 10), Vector2(400, 20), 11, Color("ffd28d"))
	var is_multi := _last_gacha_results.size() > 1
	var card_w_g := 210.0 if is_multi else 210.0
	var card_h_g := 124.0 if is_multi else 244.0
	var start_x_g := 20.0 if is_multi else (1128.0 - card_w_g) * 0.5
	var start_y_g := 36.0 if is_multi else 36.0

	for ri in range(mini(10, _last_gacha_results.size())):
		var r: Dictionary = _last_gacha_results[ri]
		var sid := str(r["skill_id"])
		var rar := str(r["rarity"])
		var is_new := bool(r["is_new"])
		var shards_gained := int(r["shards_gained"])
		var rar_col: Color = ClassSkillCatalog.RARITY_COLORS.get(rar, Color("9ab0c8"))

		var col := ri % 5
		var row := int(ri / 5)
		var rcard := Control.new()
		rcard.position = Vector2(start_x_g + float(col) * (card_w_g + 10.0), start_y_g + float(row) * (card_h_g + 10.0)) if is_multi else Vector2(start_x_g, start_y_g)
		rcard.size = Vector2(card_w_g, card_h_g)
		chamber.add_child(rcard)

		var frame_rect := TextureRect.new()
		frame_rect.position = Vector2.ZERO
		frame_rect.size = Vector2(card_w_g, card_h_g)
		frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
		frame_rect.texture = load(str(ClassSkillCatalog.RARITY_FRAME_PATHS.get(rar, ClassSkillCatalog.RARITY_FRAME_PATHS["common"]))) as Texture2D
		frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rcard.add_child(frame_rect)

		if is_multi:
			var ico := TextureRect.new()
			ico.position = Vector2(14.0, 26.0)
			ico.size = Vector2(68.0, 68.0)
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.texture = load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
			rcard.add_child(ico)
			_add_label(rcard, str(r["name"]), Vector2(88, 22), Vector2(114, 34), 11, Color("f6efe4"))
			_add_label(rcard, str(ClassSkillCatalog.RARITY_LABELS.get(rar, "")), Vector2(88, 56), Vector2(114, 18), 9, rar_col)
			var b_txt := "NEW UNLOCK!" if is_new else "+%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"]
			_add_label(rcard, b_txt, Vector2(88, 78), Vector2(114, 20), 10, Color("88ffaa") if is_new else Color("78e4ff"))
		else:
			var ico_b := TextureRect.new()
			ico_b.position = Vector2((card_w_g - 108.0) * 0.5, 28.0)
			ico_b.size = Vector2(108.0, 108.0)
			ico_b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico_b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico_b.texture = load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
			rcard.add_child(ico_b)
			_add_label(rcard, str(r["name"]), Vector2(10, 146), Vector2(card_w_g - 20.0, 24), 14, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
			_add_label(rcard, str(ClassSkillCatalog.RARITY_LABELS.get(rar, "")), Vector2(10, 172), Vector2(card_w_g - 20.0, 18), 11, rar_col, HORIZONTAL_ALIGNMENT_CENTER)
			var b_txt_1 := "NEW UNLOCK!" if is_new else "+%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"]
			_add_label(rcard, b_txt_1, Vector2(10, 198), Vector2(card_w_g - 20.0, 22), 12, Color("88ffaa") if is_new else Color("78e4ff"), HORIZONTAL_ALIGNMENT_CENTER)


func _return_from_subwindow() -> void:
	if _subwindow_return == "menu":
		show_title_screen()
	else:
		_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)


func _set_workshop_tab(tab_name: String) -> void:
	if tab_name == "skills":
		_show_skills_window("workshop")
	elif tab_name == "gacha":
		_show_gacha_window("workshop")
	else:
		_workshop_tab = "stats"
		_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)


func _select_skill_for_inspector(skill_id: String) -> void:
	_selected_skill_id = skill_id
	_audio_manager.play_sfx("ui")
	_show_skills_window(_subwindow_return)


func _select_equip_slot(slot_index: int) -> void:
	_selected_equip_slot = clampi(slot_index, 0, ClassSkillCatalog.EQUIP_SLOT_COUNT - 1)
	_audio_manager.play_sfx("ui")
	_show_skills_window(_subwindow_return)


func _equip_skill_to_selected(skill_id: String) -> void:
	_selected_skill_id = skill_id
	if _run_manager.equip_skill(skill_id, _selected_equip_slot):
		_audio_manager.play_sfx("ui")
		_selected_equip_slot = (_selected_equip_slot + 1) % ClassSkillCatalog.EQUIP_SLOT_COUNT
	_show_skills_window(_subwindow_return)


func _unequip_slot(slot_index: int) -> void:
	if _run_manager.unequip_skill_slot(slot_index):
		_audio_manager.play_sfx("ui")
	_show_skills_window(_subwindow_return)


func _upgrade_skill_shards(skill_id: String) -> void:
	_selected_skill_id = skill_id
	if _run_manager.upgrade_skill_with_shards(skill_id):
		_audio_manager.play_sfx("upgrade_purchase")
	_show_skills_window(_subwindow_return)


func _do_gacha_pull(draw_count: int) -> void:
	var results := _run_manager.pull_gacha(draw_count)
	if results.is_empty():
		return
	_last_gacha_results = results
	_play_gacha_anim = false
	_show_gacha_window(_subwindow_return)
	_show_gacha_reveal_overlay(results)


func _show_gacha_reveal_overlay(results: Array[Dictionary]) -> void:
	_close_gacha_reveal_overlay()
	_gacha_reveal_results = results.duplicate(true)
	_gacha_reveal_stage = 1
	_audio_manager.play_sfx("boss_entrance")

	_gacha_reveal_layer = CanvasLayer.new()
	_gacha_reveal_layer.name = "GachaRevealLayer"
	_gacha_reveal_layer.layer = 25
	_gacha_reveal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_gacha_reveal_layer)

	_gacha_reveal_root = Control.new()
	_gacha_reveal_root.name = "GachaRevealRoot"
	_gacha_reveal_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_gacha_reveal_root.size = Vector2(1280.0, 720.0)
	_gacha_reveal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_gacha_reveal_layer.add_child(_gacha_reveal_root)
	_fit_design_canvas(_gacha_reveal_root)

	# Determine highest rarity pulled for ritual glow & flash color
	var rank_order := {"common": 0, "rare": 1, "epic": 2, "legendary": 3}
	var best_rarity := "common"
	for r in results:
		var rar := str(r.get("rarity", "common"))
		if int(rank_order.get(rar, 0)) > int(rank_order.get(best_rarity, 0)):
			best_rarity = rar
	var glow_col: Color = ClassSkillCatalog.RARITY_COLORS.get(best_rarity, Color("9ab0c8"))

	# Full-screen obsidian sanctum backdrop
	var bg := ColorRect.new()
	bg.name = "RitualBackdrop"
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.015, 0.008, 0.024, 0.96)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gacha_reveal_root.add_child(bg)

	# Full-screen ritual tint glow
	var ritual_tint := ColorRect.new()
	ritual_tint.name = "RitualTint"
	ritual_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ritual_tint.color = Color(glow_col.r, glow_col.g, glow_col.b, 0.0)
	ritual_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gacha_reveal_root.add_child(ritual_tint)

	# Full-screen press-anywhere catcher button (under labels/cards or transparent on top!)
	var press_catcher := Button.new()
	press_catcher.name = "PressAnywhereCatcher"
	press_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	press_catcher.flat = true
	press_catcher.focus_mode = Control.FOCUS_NONE
	press_catcher.text = ""
	var empty_sb := StyleBoxEmpty.new()
	press_catcher.add_theme_stylebox_override("normal", empty_sb)
	press_catcher.add_theme_stylebox_override("hover", empty_sb)
	press_catcher.add_theme_stylebox_override("pressed", empty_sb)
	press_catcher.add_theme_stylebox_override("focus", empty_sb)
	press_catcher.pressed.connect(_on_gacha_reveal_pressed)
	_gacha_reveal_root.add_child(press_catcher)

	# Phase 1: Full-Screen Summoning Portal Ritual
	var ritual_container := Control.new()
	ritual_container.name = "RitualStage"
	ritual_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ritual_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gacha_reveal_root.add_child(ritual_container)

	var portal_tex := load(ClassSkillCatalog.GACHA_SUMMON_VFX_PATH) as Texture2D
	var portal_anim := AnimatedSprite2D.new()
	portal_anim.name = "FullScreenSummonPortal"
	portal_anim.position = Vector2(640.0, 340.0)
	portal_anim.scale = Vector2(0.8, 0.8)
	portal_anim.modulate = glow_col.lightened(0.25)
	if portal_tex != null:
		var sf := SpriteFrames.new()
		if sf.has_animation("default"):
			sf.remove_animation("default")
		sf.add_animation("summon")
		sf.set_animation_speed("summon", 13.0)
		sf.set_animation_loop("summon", true)
		for i in range(12):
			var at := AtlasTexture.new()
			at.atlas = portal_tex
			at.region = Rect2(float(i) * 256.0, 0.0, 256.0, 256.0)
			sf.add_frame("summon", at)
		portal_anim.sprite_frames = sf
		portal_anim.play("summon")
	ritual_container.add_child(portal_anim)

	var ritual_title := _add_label(
		ritual_container,
		"SOUL RESONANCE  ·  %s" % str(ClassSkillCatalog.RARITY_LABELS.get(best_rarity, "SUMMONING")),
		Vector2(140.0, 540.0),
		Vector2(1000.0, 42.0),
		24,
		glow_col.lightened(0.25),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	ritual_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	ritual_title.add_theme_constant_override("shadow_offset_x", 2)
	ritual_title.add_theme_constant_override("shadow_offset_y", 2)
	_add_label(
		ritual_container,
		"CLICK ANYWHERE TO SKIP",
		Vector2(240.0, 646.0),
		Vector2(800.0, 28.0),
		12,
		Color("a898b4"),
		HORIZONTAL_ALIGNMENT_CENTER
	)

	var flash_rect := ColorRect.new()
	flash_rect.name = "RevealFlash"
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.color = Color(1.0, 0.96, 0.88, 0.0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gacha_reveal_root.add_child(flash_rect)

	if _gacha_reveal_tween != null and _gacha_reveal_tween.is_running():
		_gacha_reveal_tween.kill()
	_gacha_reveal_tween = create_tween()
	_gacha_reveal_tween.set_parallel(true)
	_gacha_reveal_tween.tween_property(portal_anim, "scale", Vector2(2.85, 2.85), 0.92).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_gacha_reveal_tween.tween_property(portal_anim, "rotation", PI * 1.15, 0.92).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_gacha_reveal_tween.tween_property(ritual_tint, "color:a", 0.24, 0.85)
	_gacha_reveal_tween.chain().tween_property(flash_rect, "color:a", 0.92, 0.14)
	_gacha_reveal_tween.chain().tween_callback(_enter_gacha_reveal_stage_two)


func _enter_gacha_reveal_stage_two() -> void:
	if _gacha_reveal_stage == 2 or not is_instance_valid(_gacha_reveal_root):
		return
	_gacha_reveal_stage = 2
	if _gacha_reveal_tween != null and _gacha_reveal_tween.is_running():
		_gacha_reveal_tween.kill()
	_audio_manager.play_sfx("upgrade_purchase")

	var ritual_stage := _gacha_reveal_root.get_node_or_null("RitualStage")
	if ritual_stage != null:
		ritual_stage.queue_free()

	var flash_rect := _gacha_reveal_root.get_node_or_null("RevealFlash") as ColorRect
	if flash_rect != null:
		flash_rect.color.a = 0.85
		var ft := create_tween()
		ft.tween_property(flash_rect, "color:a", 0.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var reveal_box := Control.new()
	reveal_box.name = "RevealStage"
	reveal_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reveal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gacha_reveal_root.add_child(reveal_box)
	# Keep flash & press catcher ordering clean (catcher listens globally too)
	var catcher := _gacha_reveal_root.get_node_or_null("PressAnywhereCatcher")
	if catcher != null:
		_gacha_reveal_root.move_child(catcher, _gacha_reveal_root.get_child_count() - 1)
	if flash_rect != null:
		_gacha_reveal_root.move_child(flash_rect, _gacha_reveal_root.get_child_count() - 1)

	var is_multi := _gacha_reveal_results.size() > 1
	var header_text := "SOUL SUMMON  ·  10x SKILLS AWAKENED" if is_multi else "SOUL SUMMON  ·  SKILL AWAKENED"
	var hdr := _add_label(reveal_box, header_text, Vector2(140, 26), Vector2(1000, 44), 30, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	hdr.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	hdr.add_theme_constant_override("shadow_offset_x", 2)
	hdr.add_theme_constant_override("shadow_offset_y", 3)
	_add_ornamental_divider(reveal_box, "RevealDivider", Vector2(400, 74), Vector2(480, 22))

	if not is_multi and not _gacha_reveal_results.is_empty():
		var r: Dictionary = _gacha_reveal_results[0]
		var card := _build_gacha_reveal_card(r, 290.0, 390.0, true)
		card.position = Vector2((1280.0 - 290.0) * 0.5, 134.0)
		card.pivot_offset = Vector2(145.0, 195.0)
		card.scale = Vector2(0.42, 0.42)
		card.modulate.a = 0.0
		reveal_box.add_child(card)
		var ct := create_tween()
		ct.set_parallel(true)
		ct.tween_property(card, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ct.tween_property(card, "modulate:a", 1.0, 0.24)
	else:
		var card_w := 204.0
		var card_h := 244.0
		var gap_x := 18.0
		var gap_y := 18.0
		var total_w := card_w * 5.0 + gap_x * 4.0
		var start_x := (1280.0 - total_w) * 0.5
		var start_y := 112.0
		for i in range(mini(10, _gacha_reveal_results.size())):
			var col := i % 5
			var row := int(i / 5)
			var card := _build_gacha_reveal_card(_gacha_reveal_results[i], card_w, card_h, false)
			card.position = Vector2(start_x + float(col) * (card_w + gap_x), start_y + float(row) * (card_h + gap_y))
			card.pivot_offset = Vector2(card_w * 0.5, card_h * 0.5)
			card.scale = Vector2(0.55, 0.55)
			card.modulate.a = 0.0
			reveal_box.add_child(card)
			var ct := create_tween()
			ct.tween_interval(float(i) * 0.055)
			ct.tween_property(card, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ct.parallel().tween_property(card, "modulate:a", 1.0, 0.22)

	var prompt := _add_label(
		reveal_box,
		"PRESS ANYWHERE TO CONTINUE",
		Vector2(240.0, 646.0),
		Vector2(800.0, 36.0),
		16,
		Color("ffe2a8"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	prompt.name = "PressAnywherePrompt"
	prompt.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	prompt.add_theme_constant_override("shadow_offset_x", 2)
	prompt.add_theme_constant_override("shadow_offset_y", 2)
	var pt := prompt.create_tween()
	pt.set_loops()
	pt.tween_property(prompt, "modulate:a", 0.38, 0.72).set_trans(Tween.TRANS_SINE)
	pt.tween_property(prompt, "modulate:a", 1.0, 0.72).set_trans(Tween.TRANS_SINE)


func _build_gacha_reveal_card(r: Dictionary, card_w: float, card_h: float, detailed: bool) -> Control:
	var sid := str(r.get("skill_id", ""))
	var rar := str(r.get("rarity", "common"))
	var is_new := bool(r.get("is_new", false))
	var shards_gained := int(r.get("shards_gained", 0))
	var sdef := ClassSkillCatalog.get_skill_def(sid)
	var rar_col: Color = ClassSkillCatalog.RARITY_COLORS.get(rar, Color("9ab0c8"))

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(card_w, card_h)
	holder.size = Vector2(card_w, card_h)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var frame_rect := TextureRect.new()
	frame_rect.position = Vector2.ZERO
	frame_rect.size = Vector2(card_w, card_h)
	frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
	frame_rect.texture = load(str(ClassSkillCatalog.RARITY_FRAME_PATHS.get(rar, ClassSkillCatalog.RARITY_FRAME_PATHS["common"]))) as Texture2D
	frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(frame_rect)

	var rar_lbl := _add_label(
		holder,
		str(ClassSkillCatalog.RARITY_LABELS.get(rar, "COMMON")),
		Vector2(14.0, 18.0 if detailed else 14.0),
		Vector2(card_w - 28.0, 20.0),
		12 if detailed else 10,
		rar_col,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	rar_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))

	var ico_size := 132.0 if detailed else 94.0
	var ico := TextureRect.new()
	ico.position = Vector2((card_w - ico_size) * 0.5, 48.0 if detailed else 38.0)
	ico.size = Vector2(ico_size, ico_size)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture = load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(ico)

	var name_y := 196.0 if detailed else 142.0
	_add_label(
		holder,
		str(r.get("name", sid)),
		Vector2(14.0, name_y),
		Vector2(card_w - 28.0, 28.0),
		18 if detailed else 13,
		Color("f8f2ea"),
		HORIZONTAL_ALIGNMENT_CENTER
	)

	if detailed:
		var desc := _add_label(
			holder,
			str(sdef.get("description", "")),
			Vector2(22.0, 232.0),
			Vector2(card_w - 44.0, 68.0),
			12,
			Color("d0c4ce"),
			HORIZONTAL_ALIGNMENT_CENTER
		)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_add_label(
			holder,
			"COOLDOWN: %.1fs" % float(sdef.get("cooldown", 4.0)),
			Vector2(22.0, 304.0),
			Vector2(card_w - 44.0, 20.0),
			11,
			Color("9ec8e4"),
			HORIZONTAL_ALIGNMENT_CENTER
		)

	var badge_bg := ColorRect.new()
	badge_bg.position = Vector2(18.0, card_h - (54.0 if detailed else 46.0))
	badge_bg.size = Vector2(card_w - 36.0, 32.0 if detailed else 28.0)
	badge_bg.color = Color(0.08, 0.24, 0.14, 0.92) if is_new else Color(0.07, 0.16, 0.26, 0.92)
	badge_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(badge_bg)

	var badge_txt := "NEW SKILL UNLOCKED!" if is_new else ("DUPLICATE  ·  +%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"] if detailed else "+%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"])
	var badge_col := Color("88ffaa") if is_new else Color("8ce8ff")
	_add_label(
		holder,
		badge_txt,
		badge_bg.position + Vector2(4.0, 4.0),
		badge_bg.size - Vector2(8.0, 8.0),
		12 if detailed else 11,
		badge_col,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	return holder


func _on_gacha_reveal_pressed() -> void:
	if _gacha_reveal_stage == 1:
		_enter_gacha_reveal_stage_two()
	elif _gacha_reveal_stage == 2:
		_audio_manager.play_sfx("ui")
		_close_gacha_reveal_overlay()


func _close_gacha_reveal_overlay() -> void:
	_gacha_reveal_stage = 0
	if _gacha_reveal_tween != null and _gacha_reveal_tween.is_running():
		_gacha_reveal_tween.kill()
	_gacha_reveal_tween = null
	if _gacha_reveal_layer != null and is_instance_valid(_gacha_reveal_layer):
		_gacha_reveal_layer.queue_free()
	_gacha_reveal_layer = null
	_gacha_reveal_root = null


func _buy_upgrade(upgrade_id: String) -> void:
	if _run_manager.purchase_upgrade(upgrade_id):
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
	var pclass := str(summary.get("player_class", "swordsman")).to_upper()
	_profile_summary_label.text = (
		"%s  [%s]  ·  RUNS %02d  ·  SCRAP %d  ·  SOULS %d  ·  ECHOES %d"
		% [
			username.to_upper(),
			pclass,
			int(summary["attempts"]),
			int(summary["points"]),
			int(summary.get("souls", 0)),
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
	_pending_profile_username = username
	_show_class_picker_modal(username)


func _show_class_picker_modal(username: String) -> void:
	_clear_class_picker_modal()
	_class_picker_layer = CanvasLayer.new()
	_class_picker_layer.name = "ClassPickerLayer"
	_class_picker_layer.layer = 16
	add_child(_class_picker_layer)

	var picker_root := Control.new()
	picker_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	picker_root.size = Vector2(1280.0, 720.0)
	picker_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_class_picker_layer.add_child(picker_root)
	_fit_design_canvas(picker_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.01, 0.008, 0.018, 0.88)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	picker_root.add_child(scrim)

	var panel := _make_panel(picker_root, Vector2(56, 46), Vector2(1168, 628))
	var content := _panel_content(panel)
	_add_label(content, "NEW SURVIVOR  /  %s" % username.to_upper(), Vector2(24, 14), Vector2(1096, 22), 13, Color("ff5d70"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(content, "CHOOSE YOUR CLASS", Vector2(24, 36), Vector2(1096, 46), 36, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(content, "Your chosen class permanently sets your combat style, base stats, weapon, and 12 unique gacha skills.", Vector2(24, 84), Vector2(1096, 22), 13, Color("cfb2a4"), HORIZONTAL_ALIGNMENT_CENTER)

	var card_w := 256.0
	var gap := 16.0
	var start_x := 36.0
	for idx in range(ClassSkillCatalog.CLASS_ORDER.size()):
		var cid := ClassSkillCatalog.CLASS_ORDER[idx]
		var cdef := ClassSkillCatalog.get_class_def(cid)
		var accent: Color = cdef["accent"] as Color
		var secondary: Color = cdef["secondary"] as Color
		var cx := start_x + float(idx) * (card_w + gap)
		var ccard := Panel.new()
		ccard.name = "ClassCard_%s" % cid
		ccard.position = Vector2(cx, 120.0)
		ccard.size = Vector2(card_w, 420.0)
		var cst := StyleBoxFlat.new()
		cst.bg_color = Color(0.042, 0.032, 0.056, 0.96)
		cst.border_color = accent
		cst.set_border_width_all(2)
		cst.set_corner_radius_all(4)
		ccard.add_theme_stylebox_override("panel", cst)
		content.add_child(ccard)

		var emb := TextureRect.new()
		emb.position = Vector2((card_w - 110.0) * 0.5, 16.0)
		emb.size = Vector2(110.0, 110.0)
		emb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emb.texture = load(str(cdef["emblem_path"])) as Texture2D
		emb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ccard.add_child(emb)

		_add_label(ccard, str(cdef["name"]), Vector2(12, 134), Vector2(card_w - 24.0, 28), 20, secondary, HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(ccard, "%s  ·  %s" % [str(cdef["title"]), str(cdef["weapon_name"])], Vector2(12, 162), Vector2(card_w - 24.0, 18), 10, accent, HORIZONTAL_ALIGNMENT_CENTER)

		var stats_text := "HP: %d     ATK: %d\nSPD: %d    DEF: %d%%" % [
			int(cdef["base_health"]),
			int(cdef["base_damage"]),
			int(cdef["base_speed"]),
			roundi(float(cdef["damage_reduction"]) * 100.0),
		]
		var stat_box := ColorRect.new()
		stat_box.position = Vector2(16, 188)
		stat_box.size = Vector2(card_w - 32.0, 54.0)
		stat_box.color = Color(0.022, 0.018, 0.032, 0.92)
		stat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ccard.add_child(stat_box)
		_add_label(ccard, stats_text, Vector2(18, 194), Vector2(card_w - 36.0, 44.0), 12, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)

		_add_label(ccard, str(cdef["description"]), Vector2(16, 254), Vector2(card_w - 32.0, 92.0), 11, Color("c8bcc4"), HORIZONTAL_ALIGNMENT_CENTER)

		var pick_btn := _add_button(
			ccard,
			"CHOOSE %s" % str(cdef["name"]),
			Vector2(18, 356),
			Vector2(card_w - 36.0, 46.0),
			Color.WHITE,
			_confirm_create_profile_with_class.bind(cid),
			true
		)
		pick_btn.name = "ChooseClass_%s" % cid
		pick_btn.add_theme_font_size_override("font_size", 12)

	var cancel_btn := _add_button(content, "CANCEL", Vector2(468, 554), Vector2(204, 42), Color.WHITE, _clear_class_picker_modal, false)
	cancel_btn.add_theme_font_size_override("font_size", 12)


func _confirm_create_profile_with_class(chosen_class: String) -> void:
	var username := _pending_profile_username.strip_edges()
	_clear_class_picker_modal()
	if not _run_manager.create_profile(username, chosen_class):
		_profile_status.text = "The profile could not be saved. Check available storage and try again."
		return
	_last_gacha_results.clear()
	show_title_screen()


func _clear_class_picker_modal() -> void:
	if _class_picker_layer != null and is_instance_valid(_class_picker_layer):
		_class_picker_layer.queue_free()
	_class_picker_layer = null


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
		"WASD Move  ·  SPACE Attack  ·  1 / 2 / 3 Equipped Skills\nSHIFT Dash  ·  E Potion  ·  Click Lock Target",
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
