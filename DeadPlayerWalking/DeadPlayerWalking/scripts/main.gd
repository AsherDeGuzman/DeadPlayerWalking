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
const FORGE_LOCK_ICON := preload("res://ASSETS/UI ASSETS/Menus/Icon — Forge Lock.png")
const FORGE_UNLOCKED_SEAL := preload("res://ASSETS/UI ASSETS/Menus/Icon — Forge Unlocked Seal.png")
const DIFFICULTY_LOCK_SEAL_TEX := preload("res://ASSETS/UI ASSETS/Difficulty/Difficulty — Lock Seal.png")
const DIFFICULTY_CLEARED_CROWN_TEX := preload("res://ASSETS/UI ASSETS/Difficulty/Difficulty — Cleared Crown.png")
const DIFFICULTY_ASCENSION_BANNER_TEX := preload("res://ASSETS/UI ASSETS/Difficulty/Banner — Difficulty Ascension.png")
const NOTIF_PIP_TEX := preload("res://ASSETS/UI ASSETS/HUD/Hud Notification Pip.png")
const TUTORIAL_FORGE_ART := preload("res://ASSETS/UI ASSETS/Tutorials/Tutorial — Forge Skills Equipment.png")
const TUTORIAL_ECHO_ART := preload("res://ASSETS/UI ASSETS/Tutorials/Tutorial — Previous Self Revival.png")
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
		"description": "Move with the on-screen joystick or WASD / arrow keys. Press Space or attack to strike with your class weapon; use keys 1, 2, and 3 for equipped skills.",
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
var _screen_backdrop_holder: Control
var _screen_root: Control
var _profile_backdrop_layer: CanvasLayer
var _profile_roster_container: Control
var _pending_delete_username := ""
var _selected_create_class := "swordsman"
var _create_name_input: LineEdit
var _create_status_label: Label
var _display_mode_button: Button
var _overlay_layer: CanvasLayer
var _is_between_runs := false
var _workshop_tab := "stats"
var _selected_equip_slot := 0
var _selected_skill_id := ""
var _subwindow_return := "workshop"
var _last_gacha_results: Array[Dictionary] = []
var _play_gacha_anim := false
var _pending_profile_username := ""
var _pending_profile_difficulty := DifficultyCatalog.DEFAULT_DIFFICULTY
var _class_picker_layer: CanvasLayer
var _class_picker_root: Control
var _difficulty_picker_cards: Dictionary = {}
var _difficulty_picker_note: Label
var _difficulty_ascension_layer: CanvasLayer
var _difficulty_ascension_root: Control
var _selected_ascension_difficulty := ""
var _ascension_cards: Dictionary = {}
var _ascension_confirm_button: Button
var _ascension_from_victory := false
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
var _last_run_floor_reached := 1
var _last_run_room_reached := 1
var _return_to_menu_after_abandon := false
var _music_percent_label: Label
var _sfx_percent_label: Label
var _current_menu_screen := "profile"
var _guided_tutorial_layer: CanvasLayer
var _guided_tutorial_root: Control
var _guided_tutorial_kind := ""  # "" | "forge" | "echo_revival"
var _guided_tutorial_step := 0
var _guided_tutorial_return_screen := "workshop"
var _guided_echo_node: Node2D
var _guided_grave_node: Node2D
var _guided_echo_record: Dictionary = {}
var _last_skill_click_id := ""
var _last_skill_click_ms := 0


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
	_apply_initial_fullscreen()
	_show_profile_screen()
	_refresh_responsive_layout()


func _apply_initial_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var current_mode := DisplayServer.window_get_mode()
	if current_mode != DisplayServer.WINDOW_MODE_FULLSCREEN and current_mode != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _toggle_fullscreen_mode() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_update_display_mode_button_text()
	call_deferred("_refresh_responsive_layout")


func _is_fullscreen_active() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _update_display_mode_button_text() -> void:
	if is_instance_valid(_display_mode_button):
		_display_mode_button.text = "DISPLAY: FULLSCREEN  (F11 TO SWITCH)" if _is_fullscreen_active() else "DISPLAY: MAXIMIZED WINDOW  (F11 FOR FULLSCREEN)"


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
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var fs_key := event as InputEventKey
		if fs_key.keycode == KEY_F11 or (fs_key.alt_pressed and fs_key.keycode in [KEY_ENTER, KEY_KP_ENTER]):
			_toggle_fullscreen_mode()
			get_viewport().set_input_as_handled()
			return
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
	if not _guided_tutorial_kind.is_empty():
		if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
			var key_ev := event as InputEventKey
			if key_ev.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_RIGHT]:
				_advance_guided_tutorial()
				get_viewport().set_input_as_handled()
				return
			elif key_ev.keycode == KEY_LEFT:
				_prev_guided_tutorial()
				get_viewport().set_input_as_handled()
				return
			elif key_ev.keycode == KEY_ESCAPE:
				_close_guided_tutorial(true)
				get_viewport().set_input_as_handled()
				return
		return
	if _tutorial_demo_active:
		if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
			var t_key := event as InputEventKey
			if t_key.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_RIGHT]:
				_advance_tutorial_step()
				get_viewport().set_input_as_handled()
				return
			elif t_key.keycode == KEY_LEFT and _tutorial_step > 0:
				_tutorial_step -= 1
				_update_tutorial_step()
				get_viewport().set_input_as_handled()
				return
			elif t_key.keycode == KEY_ESCAPE and not _tutorial_required_for_this_entry:
				_close_tutorial()
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var nav_key := event as InputEventKey
		if nav_key.keycode == KEY_ESCAPE:
			if _difficulty_ascension_layer != null and is_instance_valid(_difficulty_ascension_layer):
				if not _ascension_from_victory:
					_clear_difficulty_ascension_modal()
				get_viewport().set_input_as_handled()
				return
			if _class_picker_layer != null and is_instance_valid(_class_picker_layer):
				_clear_class_picker_modal()
				get_viewport().set_input_as_handled()
				return
			if _stage == null and not _profile_root.visible:
				if _current_menu_screen == "settings":
					_leave_settings()
					get_viewport().set_input_as_handled()
					return
				elif _current_menu_screen in ["skills", "gacha"]:
					_return_from_subwindow()
					get_viewport().set_input_as_handled()
					return
				elif _current_menu_screen == "workshop" and not _is_between_runs:
					show_title_screen()
					get_viewport().set_input_as_handled()
					return
	if event.is_action_pressed("pause") and _stage != null and not _is_between_runs:
		_toggle_pause()
		get_viewport().set_input_as_handled()


func show_title_screen() -> void:
	_close_guided_tutorial(false)
	_clear_difficulty_ascension_modal()
	_current_menu_screen = "title"
	_clear_stage()
	_clear_overlay()
	_clear_screen()
	_hide_profile_full_bleed_backdrop()
	_profile_root.visible = false
	_tutorial_panel.visible = false
	_tutorial_button.visible = true
	_profile_button.visible = true
	_profile_button.text = _run_manager.active_profile_name
	_profile_button.tooltip_text = "Switch character (%s)" % _run_manager.active_profile_name
	var chibi_btn_tex := load(ClassSkillCatalog.get_class_chibi_icon_path(_run_manager.player_class)) as Texture2D
	_profile_button.icon = chibi_btn_tex
	_profile_button.expand_icon = true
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
	var forge_unlocked := _run_manager.is_forge_unlocked()
	var souls_count := int(snapshot["souls"])
	var affordable_upgrades := _run_manager.get_affordable_stat_upgrade_count()
	var has_skill_action := _run_manager.has_upgradable_skill() or _run_manager.has_empty_equip_slot_with_available_skill()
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
		{"number": "01", "text": "ENTER THE DUNGEON", "primary": true, "locked": false, "action": _begin_run, "y": 462.0, "h": 48.0, "notif": ""},
		{
			"number": "02",
			"text": "PERMANENT UPGRADES" if forge_unlocked else "PERMANENT UPGRADES  ·  LOCKED",
			"primary": false,
			"locked": not forge_unlocked,
			"action": _show_workshop.bind(false, 0, false),
			"y": 518.0,
			"h": 44.0,
			"notif": ("%d READY" % affordable_upgrades) if affordable_upgrades > 0 else "",
		},
	]
	for menu_button in full_buttons:
		var is_primary := bool(menu_button["primary"])
		var is_locked := bool(menu_button["locked"])
		var button := _add_button(
			_screen_root,
			str(menu_button["text"]),
			Vector2(72.0, float(menu_button["y"])),
			Vector2(484.0, float(menu_button["h"])),
			Color.WHITE,
			menu_button["action"],
			is_primary
		)
		button.disabled = is_locked
		button.add_theme_font_size_override("font_size", 17 if is_primary else 14)
		button.add_theme_color_override("font_color", Color("faf2eb") if is_primary else Color("efe5df"))
		button.add_theme_color_override("font_hover_color", Color("fff4e8"))
		button.add_theme_color_override("font_disabled_color", Color("8a747c"))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if is_locked:
			button.tooltip_text = "Locked — Die on your first dungeon run to awaken Permanent Upgrades, Skills & Soul Gacha."
			button.add_theme_stylebox_override("disabled", _make_gothic_button_style(BTN_SECONDARY_TEX, 72.0, Color(0.54, 0.46, 0.50, 0.86)))
		else:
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
			Color("ffd296") if is_primary else (Color("7a5a64") if is_locked else Color("ff6574"))
		)
		number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if is_locked:
			_add_lock_badge_icon(button, Vector2(button.size.x - 42.0, (button.size.y - 24.0) * 0.5), 24.0)
		else:
			var notif_text := str(menu_button["notif"])
			if not notif_text.is_empty():
				_add_button_notif_badge(button, notif_text, Color("ffd26a"), Vector2(button.size.x - 134.0, (button.size.y - 22.0) * 0.5), 88.0)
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

	var skills_badge := "UPG!" if _run_manager.has_upgradable_skill() else ("EQUIP!" if _run_manager.has_empty_equip_slot_with_available_skill() else "")
	var gacha_badge := ("%d★" % souls_count) if _run_manager.can_afford_gacha(1) else ""
	var split_rows := [
		[
			{
				"number": "03",
				"text": "SKILLS & LOADOUT" if forge_unlocked else "SKILLS  ·  LOCKED",
				"tint": Color(0.76, 0.90, 1.0, 1.0),
				"num_col": Color("86d6ff"),
				"locked": not forge_unlocked,
				"action": _show_skills_window.bind("menu"),
				"notif": skills_badge if has_skill_action else "",
				"notif_col": Color("86e4ff"),
			},
			{
				"number": "04",
				"text": "SOUL GACHA" if forge_unlocked else "GACHA  ·  LOCKED",
				"tint": Color(1.0, 0.88, 0.58, 1.0),
				"num_col": Color("ffd048"),
				"locked": not forge_unlocked,
				"action": _show_gacha_window.bind("menu"),
				"notif": gacha_badge,
				"notif_col": Color("ffd048"),
			},
		],
		[
			{"number": "05", "text": "SETTINGS", "tint": Color.WHITE, "num_col": Color("ff6574"), "locked": false, "action": _show_settings.bind(false), "notif": "", "notif_col": Color.WHITE},
			{"number": "06", "text": "EXIT GAME", "tint": Color.WHITE, "num_col": Color("ff6574"), "locked": false, "action": _exit_game, "notif": "", "notif_col": Color.WHITE},
		],
	]
	for r_idx in range(split_rows.size()):
		var row_items: Array = split_rows[r_idx]
		var ry := 570.0 + float(r_idx) * 52.0
		for c_idx in range(row_items.size()):
			var item: Dictionary = row_items[c_idx]
			var bx := 72.0 + float(c_idx) * 248.0
			var is_locked := bool(item["locked"])
			var sbtn := _add_button(
				_screen_root,
				str(item["text"]),
				Vector2(bx, ry),
				Vector2(236.0, 44.0),
				Color.WHITE,
				item["action"],
				false
			)
			sbtn.disabled = is_locked
			sbtn.add_theme_font_size_override("font_size", 12 if is_locked else 13)
			sbtn.add_theme_color_override("font_color", Color("f2eae4"))
			sbtn.add_theme_color_override("font_hover_color", Color("fff8ec"))
			sbtn.add_theme_color_override("font_disabled_color", Color("86727a"))
			sbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var tint: Color = item["tint"]
			if is_locked:
				sbtn.tooltip_text = "Locked — Die on your first dungeon run to unlock Skills, Loadout & Soul Gacha."
				sbtn.add_theme_stylebox_override("disabled", _make_gothic_button_style(BTN_SECONDARY_TEX, 54.0, Color(0.52, 0.44, 0.48, 0.86)))
			else:
				sbtn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_SECONDARY_TEX, 54.0, tint))
				sbtn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint))
				sbtn.add_theme_stylebox_override("pressed", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint.darkened(0.14)))
				sbtn.add_theme_stylebox_override("focus", _make_gothic_button_style(BTN_HOVER_TEX, 54.0, tint))
			var num_lbl := _add_label(sbtn, str(item["number"]), Vector2(20.0, 0.0), Vector2(30.0, sbtn.size.y), 11, Color("7a5a64") if is_locked else item["num_col"])
			num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if is_locked:
				_add_lock_badge_icon(sbtn, Vector2(sbtn.size.x - 32.0, (sbtn.size.y - 20.0) * 0.5), 20.0)
			else:
				var s_notif := str(item["notif"])
				if not s_notif.is_empty():
					_add_button_notif_badge(sbtn, s_notif, item["notif_col"] as Color, Vector2(sbtn.size.x - 66.0, (sbtn.size.y - 20.0) * 0.5), 54.0)

	# Compact active survivor class & sanctum status card on the lower-right
	_add_title_survivor_card(snapshot, forge_unlocked)


func _add_lock_badge_icon(parent: Control, pos: Vector2, icon_size: float) -> TextureRect:
	var lock_icon := TextureRect.new()
	lock_icon.name = "LockIcon"
	lock_icon.position = pos
	lock_icon.size = Vector2(icon_size, icon_size)
	lock_icon.texture = FORGE_LOCK_ICON
	lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lock_icon)
	return lock_icon


func _add_button_notif_badge(parent: Control, text: String, accent: Color, pos: Vector2, width: float) -> void:
	var pill := Panel.new()
	pill.name = "NotifBadge"
	pill.position = pos
	pill.size = Vector2(width, 20.0)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.05, 0.09, 0.94)
	st.border_color = accent
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	pill.add_theme_stylebox_override("panel", st)
	parent.add_child(pill)

	var pip := TextureRect.new()
	pip.position = Vector2(4.0, 3.0)
	pip.size = Vector2(14.0, 14.0)
	pip.texture = NOTIF_PIP_TEX
	pip.modulate = accent
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(pip)

	var lbl := _add_label(pill, text, Vector2(18.0, 0.0), Vector2(width - 20.0, 20.0), 9, accent, HORIZONTAL_ALIGNMENT_CENTER)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _add_title_survivor_card(snapshot: Dictionary, forge_unlocked: bool) -> void:
	var cdef := _run_manager.get_class_definition()
	var ddef := _run_manager.get_difficulty_definition()
	var diff_id := _run_manager.get_difficulty()
	var diff_accent: Color = ddef["accent"] as Color
	var diff_secondary: Color = ddef["secondary"] as Color
	var diff_cleared := _run_manager.has_cleared_difficulty(diff_id)
	var can_ascend := _run_manager.can_ascend_difficulty()
	var accent: Color = cdef.get("accent", Color("ff405a"))
	var panel := _make_panel(_screen_root, Vector2(820.0, 470.0), Vector2(398.0, 202.0))
	panel.name = "SurvivorStatusCard"
	var content := _panel_content(panel)

	var emb := TextureRect.new()
	emb.name = "SurvivorChibiPortrait"
	emb.position = Vector2(14.0, 10.0)
	emb.size = Vector2(56.0, 56.0)
	emb.texture = load(ClassSkillCatalog.get_class_chibi_icon_path(_run_manager.player_class)) as Texture2D
	emb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(emb)

	_add_label(content, str(cdef["name"]), Vector2(76.0, 10.0), Vector2(180.0, 24.0), 18, cdef.get("secondary", Color("f6efe4")) as Color)
	_add_label(content, str(cdef["weapon_name"]), Vector2(76.0, 34.0), Vector2(190.0, 18.0), 10, accent)
	_add_label(content, "SOULS: %d" % int(snapshot["souls"]), Vector2(266.0, 12.0), Vector2(106.0, 22.0), 12, Color("8ce0ff"), HORIZONTAL_ALIGNMENT_RIGHT)
	_add_label(content, "%d/12 SKILLS" % _run_manager.get_unlocked_skill_count(), Vector2(266.0, 34.0), Vector2(106.0, 18.0), 10, Color("ffd28d"), HORIZONTAL_ALIGNMENT_RIGHT)

	_add_color_rect(content, "SurvivorDiffRule", Vector2(14.0, 72.0), Vector2(354.0, 1.0), Color("462936"))

	var diff_crest := TextureRect.new()
	diff_crest.name = "TitleDifficultyCrest"
	diff_crest.position = Vector2(14.0, 78.0)
	diff_crest.size = Vector2(36.0, 36.0)
	diff_crest.texture = load(str(ddef["icon_path"])) as Texture2D
	diff_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	diff_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	diff_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(diff_crest)

	var diff_tag := "%s DIFFICULTY" % str(ddef["name"])
	if diff_cleared:
		diff_tag += "  ·  CLEARED"
	var diff_lbl := _add_label(content, diff_tag, Vector2(56.0, 76.0), Vector2(204.0, 20.0), 11, diff_secondary)
	diff_lbl.name = "TitleDifficultyLabel"
	_add_label(
		content,
		DifficultyCatalog.format_multiplier_summary(diff_id),
		Vector2(56.0, 96.0),
		Vector2(210.0, 18.0),
		9,
		diff_accent
	)

	if can_ascend:
		var ascend_btn := _add_button(
			content,
			"ASCEND ▲",
			Vector2(266.0, 80.0),
			Vector2(102.0, 32.0),
			Color.WHITE,
			_show_difficulty_clear_prompt.bind(false),
			true
		)
		ascend_btn.name = "TitleAscendDifficultyButton"
		ascend_btn.add_theme_font_size_override("font_size", 10)
		ascend_btn.tooltip_text = "Ascend permanently to a higher difficulty tier."
	else:
		var seal_badge := TextureRect.new()
		seal_badge.name = "TitleDifficultyLockSeal"
		seal_badge.position = Vector2(276.0, 84.0)
		seal_badge.size = Vector2(22.0, 22.0)
		seal_badge.texture = DIFFICULTY_CLEARED_CROWN_TEX if diff_cleared else DIFFICULTY_LOCK_SEAL_TEX
		seal_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seal_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		seal_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(seal_badge)
		_add_label(
			content,
			"MASTERED" if diff_cleared else "LOCKED",
			Vector2(300.0, 85.0),
			Vector2(68.0, 20.0),
			9,
			Color("ffd26a") if diff_cleared else Color("c496a0"),
			HORIZONTAL_ALIGNMENT_LEFT
		)

	_add_color_rect(content, "SurvivorCardRule", Vector2(14.0, 122.0), Vector2(354.0, 1.0), Color("462936"))

	if not forge_unlocked:
		var lock_s := TextureRect.new()
		lock_s.position = Vector2(14.0, 132.0)
		lock_s.size = Vector2(30.0, 30.0)
		lock_s.texture = FORGE_LOCK_ICON
		lock_s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(lock_s)
		var lock_lbl := _add_label(
			content,
			"SANCTUM SEALED\nDie in your first run to unlock Forge, Skills & Gacha.",
			Vector2(50.0, 128.0),
			Vector2(318.0, 42.0),
			10,
			Color("e6b0b8")
		)
		lock_lbl.name = "SanctumLockNotice"
	else:
		var seal_s := TextureRect.new()
		seal_s.position = Vector2(14.0, 132.0)
		seal_s.size = Vector2(30.0, 30.0)
		seal_s.texture = FORGE_UNLOCKED_SEAL
		seal_s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seal_s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		seal_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(seal_s)
		var eq := _run_manager.get_equipped_skills()
		var eq_count := 0
		for sid in eq:
			if not sid.is_empty():
				eq_count += 1
		_add_label(
			content,
			"SANCTUM AWAKENED  ·  %d / 3 SKILLS EQUIPPED\nForge stats, summon skills, and surpass your Echoes." % eq_count,
			Vector2(50.0, 128.0),
			Vector2(318.0, 42.0),
			10,
			Color("d6ccb8")
		)


func _begin_run() -> void:
	if _run_manager.active_profile_name.is_empty():
		_show_profile_screen()
	elif _run_manager.entry_tutorial_completed:
		_start_run()
	else:
		_tutorial_required_for_this_entry = true
		_start_tutorial_demo()


func _start_run() -> void:
	_close_guided_tutorial(false)
	_clear_difficulty_ascension_modal()
	_current_menu_screen = "gameplay"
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
	_hide_profile_full_bleed_backdrop()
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
		_run_manager.should_guarantee_first_kill_soul(),
		_run_manager.is_forge_unlocked(),
		_run_manager.get_difficulty()
	)


func _start_tutorial_demo() -> void:
	if _stage != null:
		return
	_close_guided_tutorial(false)
	_current_menu_screen = "tutorial"
	_tutorial_demo_active = true
	_tutorial_step = 0
	_hide_profile_full_bleed_backdrop()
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
		int(progress_snapshot["souls"]),
		false,
		_run_manager.is_forge_unlocked(),
		_run_manager.get_difficulty()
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
	if not _stage.echo_revival_observed.is_connected(_on_echo_revival_observed):
		_stage.echo_revival_observed.connect(_on_echo_revival_observed)


func _on_level_finished(completed: bool, record: Dictionary) -> void:
	_last_run_floor_reached = maxi(1, int(record.get("reached_floor", record.get("death_floor", 1))))
	_last_run_room_reached = maxi(1, int(record.get("reached_room", record.get("death_room", 1))))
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
	_close_guided_tutorial(false)
	_clear_difficulty_ascension_modal()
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
		if completed and _run_manager.did_last_run_clear_difficulty():
			_show_difficulty_clear_prompt(true)
		elif _run_manager.is_forge_unlocked() and not _run_manager.forge_tutorial_completed:
			call_deferred("_start_forge_tutorial", "workshop")


func _show_workshop(between_runs: bool, reward: int = 0, recorded_echo: bool = false) -> void:
	var forge_unlocked := _run_manager.is_forge_unlocked()
	if not between_runs and not forge_unlocked:
		show_title_screen()
		return
	_current_menu_screen = "workshop"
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
	var just_awakened := between_runs and _run_manager.did_last_run_unlock_forge()
	var diff_id := _run_manager.get_difficulty()
	var diff_def := _run_manager.get_difficulty_definition()
	var diff_name := str(diff_def["name"])
	if between_runs:
		var is_victory := _last_outcome_text == "LEVEL COMPLETE"
		var souls_earned := _run_manager.get_last_run_souls_earned()
		_add_label(
			workshop_content,
			"RUN SUMMARY  /  ATTEMPT %02d  ·  F%02d R%02d  ·  %s" % [int(snapshot["attempts"]), _last_run_floor_reached, _last_run_room_reached, diff_name],
			Vector2(34, 28),
			Vector2(396, 24),
			12,
			diff_def["accent"] as Color
		)
		var outcome_title := "FACILITY CLEARED" if is_victory else "SURVIVOR LOST"
		var outcome_detail := (
			"OBJECTIVE REACHED  /  +%d SCRAP  ·  +%d SOULS" % [reward, souls_earned]
			if is_victory
			else "HEALTH DEPLETED  /  +%d SCRAP  ·  +%d SOULS" % [reward, souls_earned]
		)
		var outcome_color := Color("b9e2c6") if is_victory else Color("f2b0a6")
		_add_label(workshop_content, outcome_title, Vector2(32, 58), Vector2(404, 52), 34, outcome_color)
		_add_ornamental_divider(workshop_content, "OutcomeDivider", Vector2(32, 114), Vector2(376, 22))
		_add_label(workshop_content, outcome_detail, Vector2(34, 142), Vector2(396, 26), 13, Color("ffd494"))

		var summary_box := _make_panel(workshop_content, Vector2(32, 178), Vector2(394, 186))
		summary_box.name = "RunSummaryBox"
		var summary_content := _panel_content(summary_box)
		_add_label(summary_content, "ECHO STATUS", Vector2(18, 10), Vector2(342, 18), 11, Color("b098a0"))
		_add_label(
			summary_content,
			"PREVIOUS SELF RECORDED  (F%02d · R%02d)" % [_last_run_floor_reached, _last_run_room_reached] if recorded_echo else "NO NEW ECHO RECORDED",
			Vector2(18, 30),
			Vector2(342, 24),
			13,
			Color("ff788a") if recorded_echo else Color("9cd8b8")
		)
		_add_color_rect(summary_content, "SummarySep", Vector2(18, 60), Vector2(342, 1), Color("462936"))
		_add_label(
			summary_content,
			"%d SCRAP   ·   %d SOULS" % [points, souls],
			Vector2(18, 70),
			Vector2(236 if _run_manager.can_ascend_difficulty() else 342, 26),
			14,
			Color("dfd0d6")
		)
		if _run_manager.can_ascend_difficulty():
			var sum_ascend := _add_button(summary_content, "ASCEND ▲", Vector2(258, 68), Vector2(104, 28), Color.WHITE, _show_difficulty_clear_prompt.bind(false), true)
			sum_ascend.name = "SummaryAscendDifficultyButton"
			sum_ascend.add_theme_font_size_override("font_size", 10)
		if just_awakened:
			var seal := TextureRect.new()
			seal.position = Vector2(16.0, 104.0)
			seal.size = Vector2(42.0, 42.0)
			seal.texture = FORGE_UNLOCKED_SEAL
			seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
			summary_content.add_child(seal)
			var awake_lbl := _add_label(
				summary_content,
				"SANCTUM AWAKENED!\nForge, Skills & Soul Gacha are now unlocked.",
				Vector2(66.0, 102.0),
				Vector2(296.0, 48.0),
				11,
				Color("ffd680")
			)
			awake_lbl.name = "SanctumAwakenedLabel"
		elif not forge_unlocked:
			_add_label(
				summary_content,
				"SANCTUM STILL SEALED\nOnly a fallen survivor awakens the Forge.",
				Vector2(18.0, 104.0),
				Vector2(342.0, 44.0),
				11,
				Color("cfa0aa")
			)
		else:
			_add_label(
				summary_content,
				"Spend Scrap on stats, summon skills with Souls, and equip up to 3 skills before descending.",
				Vector2(18.0, 102.0),
				Vector2(342.0, 48.0),
				11,
				Color("b8a8b4")
			)
	else:
		_add_label(workshop_content, "BETWEEN RUNS  /  FORGE ALTAR  ·  %s" % diff_name, Vector2(34, 48), Vector2(396, 26), 13, diff_def["accent"] as Color)
		var class_def_l := _run_manager.get_class_definition()
		_add_label(workshop_content, "FORGE &\nSANCTUM", Vector2(32, 82), Vector2(398, 120), 48, Color("f6efe4"))
		_add_ornamental_divider(workshop_content, "WorkshopDivider", Vector2(32, 208), Vector2(376, 24))
		_add_label(
			workshop_content,
			"CLASS: %s (%s)  ·  %s\nSpend Scrap on stats, summon class skills in the Soul Gacha, and equip up to 3 skills!" % [str(class_def_l["name"]), str(class_def_l["weapon_name"]), DifficultyCatalog.format_multiplier_summary(diff_id)],
			Vector2(34, 240),
			Vector2(386, 82),
			12,
			Color("cfb09e")
		)
		var guide_btn := _add_button(workshop_content, "? SKILLS & EQUIPMENT GUIDE", Vector2(32, 326), Vector2(246, 34), Color.WHITE, _start_forge_tutorial.bind("workshop"), false)
		guide_btn.name = "WorkshopGuideButton"
		guide_btn.add_theme_font_size_override("font_size", 11)
		if _run_manager.can_ascend_difficulty():
			var ws_ascend := _add_button(workshop_content, "ASCEND ▲", Vector2(288, 326), Vector2(138, 34), Color.WHITE, _show_difficulty_clear_prompt.bind(false), true)
			ws_ascend.name = "WorkshopAscendDifficultyButton"
			ws_ascend.add_theme_font_size_override("font_size", 11)

	var card := _make_panel(workshop_content, Vector2(452, 22), Vector2(680, 598))
	card.name = "UpgradeCard"
	var card_content := _panel_content(card)

	if not forge_unlocked:
		var lock_big := TextureRect.new()
		lock_big.position = Vector2(276.0, 152.0)
		lock_big.size = Vector2(104.0, 104.0)
		lock_big.texture = FORGE_LOCK_ICON
		lock_big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_big.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_content.add_child(lock_big)
		_add_label(card_content, "FORGE, SKILLS & GACHA SEALED", Vector2(40, 276), Vector2(576, 36), 24, Color("ff788a"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(card_content, "The Sanctum only awakens after your character falls in battle.\nDie on a dungeon run to unlock permanent stat upgrades, class skills, and the Soul Gacha Altar.", Vector2(64, 324), Vector2(528, 72), 14, Color("d4c0c8"), HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_add_label(card_content, "SCRAP", Vector2(20, 10), Vector2(110, 18), 10, Color("e3b57f"))
		_add_label(card_content, "%d" % points, Vector2(20, 28), Vector2(124, 34), 24, Color("ffd28d"))
		_add_label(card_content, "SOULS", Vector2(150, 10), Vector2(110, 18), 10, Color("86d6ff"))
		_add_label(card_content, "%d" % souls, Vector2(150, 28), Vector2(120, 34), 24, Color("a6e3ff"))
		_add_label(card_content, "PERMANENT STAT FORGE", Vector2(276, 12), Vector2(258, 24), 15, Color("f6efe4"), HORIZONTAL_ALIGNMENT_RIGHT)
		if between_runs:
			var br_guide := _add_button(card_content, "? GUIDE", Vector2(546, 14), Vector2(96, 38), Color.WHITE, _start_forge_tutorial.bind("workshop"), false)
			br_guide.name = "WorkshopGuideButton"
			br_guide.add_theme_font_size_override("font_size", 11)
		else:
			_add_label(card_content, "EQUIPMENT & STATS", Vector2(276, 38), Vector2(360, 20), 11, Color("b49ca6"), HORIZONTAL_ALIGNMENT_RIGHT)
		_add_color_rect(card_content, "CardHeaderRule", Vector2(18, 72), Vector2(620, 1), Color("3c2430"))

		var upgrades: Dictionary = snapshot["upgrades"]
		var stats: Dictionary = _run_manager.get_player_stats()
		var cdef := _run_manager.get_class_definition()
		var rdef := ClassSkillCatalog.get_class_resource_def(_run_manager.player_class)
		var cur_hp := int(stats["max_health"])
		var cur_atk := int(stats["attack_damage"])
		var cur_spd := int(stats["move_speed"])
		var cur_wpn_pct := roundi(float(stats["weapon_damage_multiplier"]) * 100.0)
		var base_regen := float(rdef["regen_per_sec"])
		var cur_regen_mult := float(stats.get("resource_regen_multiplier", 1.0))
		var cur_regen_rate := base_regen * cur_regen_mult
		var next_regen_mult := cur_regen_mult + PersistentRunManager.RESOURCE_REGEN_STEP
		var next_regen_rate := base_regen * next_regen_mult
		var regen_res_name := str(rdef["name"])
		var rows := [
			{
				"id": "health",
				"name": "VITALS",
				"detail": ("MAXED  /  %d HP" % cur_hp) if _run_manager.is_upgrade_maxed("health") else ("NOW %d HP  →  NEXT %d HP (+%d)" % [cur_hp, cur_hp + PersistentRunManager.HEALTH_PER_LEVEL, PersistentRunManager.HEALTH_PER_LEVEL]),
			},
			{
				"id": "damage",
				"name": "POWER",
				"detail": ("MAXED  /  %d ATK" % cur_atk) if _run_manager.is_upgrade_maxed("damage") else ("NOW %d ATK  →  NEXT %d ATK (+%d)" % [cur_atk, cur_atk + PersistentRunManager.DAMAGE_PER_LEVEL, PersistentRunManager.DAMAGE_PER_LEVEL]),
			},
			{
				"id": "speed",
				"name": "MOBILITY",
				"detail": ("MAXED  /  %d SPD" % cur_spd) if _run_manager.is_upgrade_maxed("speed") else ("NOW %d SPD  →  NEXT %d SPD (+%d)" % [cur_spd, cur_spd + int(PersistentRunManager.SPEED_PER_LEVEL), int(PersistentRunManager.SPEED_PER_LEVEL)]),
			},
			{
				"id": "weapon",
				"name": str(cdef["weapon_name"]),
				"detail": ("MAXED  /  %d%% DMG" % cur_wpn_pct) if _run_manager.is_upgrade_maxed("weapon") else ("NOW %d%%  →  NEXT %d%% WEAPON & SKILL DMG" % [cur_wpn_pct, cur_wpn_pct + roundi(PersistentRunManager.WEAPON_DAMAGE_STEP * 100.0)]),
			},
			{
				"id": "resource_regen",
				"name": "%s REGEN" % regen_res_name,
				"detail": ("MAXED  /  %.1f/s (%d%%)" % [cur_regen_rate, roundi(cur_regen_mult * 100.0)]) if _run_manager.is_upgrade_maxed("resource_regen") else ("NOW %.1f/s (%d%%)  →  NEXT %.1f/s (%d%%)" % [cur_regen_rate, roundi(cur_regen_mult * 100.0), next_regen_rate, roundi(next_regen_mult * 100.0)]),
				"description": "+%d%% passive & attack %s regeneration" % [roundi(PersistentRunManager.RESOURCE_REGEN_STEP * 100.0), regen_res_name.to_lower()],
			},
		]

		var row_y := 84.0
		var row_step := 92.0
		for row in rows:
			var upgrade_id: String = row["id"]
			var definition: Dictionary = PersistentRunManager.UPGRADE_DEFINITIONS[upgrade_id]
			var level := int(upgrades.get(upgrade_id, 0))
			var maximum_level := int(PersistentRunManager.UPGRADE_MAX_LEVELS[upgrade_id])
			var price := int(_run_manager.get_upgrade_cost(upgrade_id))
			var maxed := _run_manager.is_upgrade_maxed(upgrade_id)
			var can_afford := not maxed and points >= price

			var row_bg := Panel.new()
			row_bg.position = Vector2(14.0, row_y - 2.0)
			row_bg.size = Vector2(628.0, 82.0)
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
			if upgrade_id == "weapon":
				upgrade_icon.texture = load(str(cdef["emblem_path"])) as Texture2D
			elif upgrade_id == "resource_regen":
				var regen_tex := load(str(rdef.get("upgrade_icon_path", ""))) as Texture2D
				if regen_tex == null:
					regen_tex = load("res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Resource Regen.png") as Texture2D
				upgrade_icon.texture = regen_tex
			else:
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
				"%s  /  %02d OF %02d" % [str(row["name"]), level, maximum_level],
				Vector2(82, row_y + 2),
				Vector2(378, 20),
				13,
				Color("f0f0e4") if can_afford else Color("cdc7c4")
			)
			_add_label(card_content, row["detail"], Vector2(82, row_y + 22), Vector2(378, 18), 11, Color("ffdca8") if can_afford else Color("d4c0b8"))
			_add_label(card_content, str(row.get("description", definition["description"])), Vector2(82, row_y + 40), Vector2(378, 16), 10, Color("9e8e94"))

			var bar_bg := _add_color_rect(card_content, "%sProgressBg" % upgrade_id, Vector2(82.0, row_y + 62.0), Vector2(370.0, 5.0), Color("1d121a"))
			var bar_ratio := clampf(float(level) / float(maxi(1, maximum_level)), 0.0, 1.0)
			_add_color_rect(
				card_content,
				"%sProgressFill" % upgrade_id,
				bar_bg.position,
				Vector2(bar_bg.size.x * bar_ratio, bar_bg.size.y),
				Color("f0c46c") if maxed else (rdef["color"] as Color if upgrade_id == "resource_regen" else Color("ff4c64"))
			)

			var purchase := _add_button(
				card_content,
				"MAXED" if maxed else "%d  /  BUY" % price,
				Vector2(470, row_y + 16),
				Vector2(164, 44),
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
	var nav_y := 382.0 if between_runs else 372.0
	var skills_win_btn := _add_button(
		workshop_content,
		"SKILLS & LOADOUT" if forge_unlocked else "SKILLS  [LOCKED]",
		Vector2(32.0, nav_y),
		Vector2(191.0, 48.0),
		Color.WHITE,
		_show_skills_window.bind("workshop"),
		false
	)
	skills_win_btn.name = "OpenSkillsWindowButton"
	skills_win_btn.disabled = not forge_unlocked
	skills_win_btn.add_theme_font_size_override("font_size", 12)
	if forge_unlocked:
		skills_win_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(0.66, 0.88, 1.0, 1.0)))
		skills_win_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(0.78, 0.94, 1.0, 1.0)))
		if _run_manager.has_upgradable_skill() or _run_manager.has_empty_equip_slot_with_available_skill():
			var pip_s := TextureRect.new()
			pip_s.position = Vector2(168.0, 6.0)
			pip_s.size = Vector2(16.0, 16.0)
			pip_s.texture = NOTIF_PIP_TEX
			pip_s.modulate = Color("86e4ff")
			pip_s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pip_s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pip_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
			skills_win_btn.add_child(pip_s)

	var gacha_win_btn := _add_button(
		workshop_content,
		("SOUL GACHA (%d)" % souls) if forge_unlocked else "GACHA  [LOCKED]",
		Vector2(235.0, nav_y),
		Vector2(191.0, 48.0),
		Color.WHITE,
		_show_gacha_window.bind("workshop"),
		false
	)
	gacha_win_btn.name = "OpenGachaWindowButton"
	gacha_win_btn.disabled = not forge_unlocked
	gacha_win_btn.add_theme_font_size_override("font_size", 12)
	if forge_unlocked:
		gacha_win_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_PRIMARY_TEX, 10.0, Color(1.0, 0.84, 0.44, 1.0)))
		gacha_win_btn.add_theme_stylebox_override("hover", _make_gothic_button_style(BTN_HOVER_TEX, 10.0, Color(1.0, 0.92, 0.62, 1.0)))
		if _run_manager.can_afford_gacha(1):
			var pip_g := TextureRect.new()
			pip_g.position = Vector2(168.0, 6.0)
			pip_g.size = Vector2(16.0, 16.0)
			pip_g.texture = NOTIF_PIP_TEX
			pip_g.modulate = Color("ffd048")
			pip_g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pip_g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pip_g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gacha_win_btn.add_child(pip_g)

	if between_runs:
		var echoes := int(snapshot["echo_count"])
		var echo_label := "HISTORY  /  %d ECHO RECORD" % echoes if echoes == 1 else "HISTORY  /  %d ECHO RECORDS" % echoes
		if forge_unlocked:
			_add_label(card_content, echo_label, Vector2(20, 554), Vector2(580, 22), 11, Color("b18c9a"))
		var next_run_btn := _add_button(workshop_content, "START THE NEXT RUN", Vector2(32, 448), Vector2(394, 54), Color.WHITE, _start_run, true)
		next_run_btn.add_theme_font_size_override("font_size", 15)
		_add_button(workshop_content, "RETURN TO MAIN MENU", Vector2(32, 514), Vector2(394, 48), Color.WHITE, show_title_screen, false)
	else:
		_add_label(card_content, "UPGRADE COSTS ESCALATE WITH EVERY RANK  ·  DIE, FORGE, AND RETURN STRONGER", Vector2(18, 554), Vector2(624, 22), 10, Color("a89a9e"))
		var back_btn := _add_button(workshop_content, "BACK TO THE FACILITY LOG", Vector2(32, 444), Vector2(394, 54), Color.WHITE, show_title_screen, false)
		back_btn.add_theme_font_size_override("font_size", 14)


# ==============================================================================
# DEDICATED FULL-SIZE SKILLS & LOADOUT WINDOW (Separate from Forge & Gacha)
# ==============================================================================
func _show_skills_window(return_target: String = "") -> void:
	if not _run_manager.is_forge_unlocked():
		show_title_screen()
		return
	if not return_target.is_empty():
		_subwindow_return = return_target
	_current_menu_screen = "skills"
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
		"WEAPON: %s   ·   %d / 12 UNLOCKED   ·   DOUBLE-CLICK ANY UNLOCKED SKILL TO EQUIP" % [str(cdef["weapon_name"]), unlocked_count],
		Vector2(74, 38),
		Vector2(620, 20),
		11,
		Color("9cc6e6")
	)

	var guide_btn := _add_button(content, "? GUIDE", Vector2(716, 12), Vector2(96, 42), Color.WHITE, _start_forge_tutorial.bind("skills"), false)
	guide_btn.name = "SkillsGuideButton"
	guide_btn.add_theme_font_size_override("font_size", 11)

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
	var loadout_bounds := Control.new()
	loadout_bounds.name = "LoadoutColumnBox"
	loadout_bounds.position = Vector2(14.0, 72.0)
	loadout_bounds.size = Vector2(366.0, 236.0)
	loadout_bounds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(loadout_bounds)

	_add_label(content, "ACTIVE LOADOUT  (KEYS 1 / 2 / 3)", Vector2(18, 76), Vector2(226, 20), 10, Color("ffd28d"))
	var auto_eq_btn := _add_button(content, "AUTO-EQUIP BEST", Vector2(246, 72), Vector2(130, 24), Color("284862"), _auto_equip_best_skills, unlocked_count > 0)
	auto_eq_btn.name = "AutoEquipBestButton"
	auto_eq_btn.add_theme_font_size_override("font_size", 9)
	auto_eq_btn.disabled = unlocked_count <= 0
	for slot_i in range(ClassSkillCatalog.EQUIP_SLOT_COUNT):
		var sy := 100.0 + float(slot_i) * 68.0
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
			var eff_cd := maxf(1.0, float(sdef["cooldown"]) * (1.0 - float(lv - 1) * 0.05))
			_add_label(slot_panel, "[%d]  %s" % [slot_i + 1, str(sdef["name"])], Vector2(64, 10), Vector2(246, 20), 12, Color("f6efe4"))
			_add_label(slot_panel, "LV.%d / 5   ·   %.1fs COOLDOWN" % [lv, eff_cd], Vector2(64, 34), Vector2(246, 18), 10, Color("86d6ff"))
			var clr_btn := _add_button(slot_panel, "×", Vector2(322, 16), Vector2(28, 30), Color("4a1c28"), _unequip_slot.bind(slot_i), false)
			clr_btn.tooltip_text = "Unequip Slot %d" % (slot_i + 1)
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
		var base_mult := float(sel_def.get("damage_mult", 1.5))
		var base_cd := float(sel_def["cooldown"])
		var cur_mult := base_mult * (1.0 + float(maxi(0, sel_lv - 1)) * 0.12)
		var cur_cd := maxf(1.0, base_cd * (1.0 - float(maxi(0, sel_lv - 1)) * 0.05))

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
		_add_label(insp, rank_str, Vector2(104, 60), Vector2(240, 18), 11, Color("86d6ff") if sel_unlocked else Color("e88496"))
		var sel_rdef := ClassSkillCatalog.get_class_resource_def(str(sel_def.get("class_id", "swordsman")))
		var sel_rcost := roundi(ClassSkillCatalog.get_skill_resource_cost(_selected_skill_id))
		var sel_fore := ClassSkillCatalog.get_skill_foreswing(_selected_skill_id)
		var sel_back := ClassSkillCatalog.get_skill_backswing(_selected_skill_id)
		var cur_heal_frac := ClassSkillCatalog.get_skill_heal_fraction(_selected_skill_id, maxi(1, sel_lv))
		_add_label(insp, "CD: %.1fs · DMG x%.2f · %d %s" % [cur_cd, cur_mult, sel_rcost, str(sel_rdef["short"])], Vector2(104, 78), Vector2(240, 16), 10, Color("d8c6b8"))
		var timing_line := "CAST %.2fs · REC %.2fs" % [sel_fore, sel_back]
		if cur_heal_frac > 0.0:
			timing_line += " · HEAL %d%% DMG" % roundi(cur_heal_frac * 100.0)
		_add_label(insp, timing_line, Vector2(104, 94), Vector2(240, 15), 9, Color("b8a8c2"))
		if sel_unlocked and not sel_maxed:
			var next_mult := base_mult * (1.0 + float(sel_lv) * 0.12)
			var next_cd := maxf(1.0, base_cd * (1.0 - float(sel_lv) * 0.05))
			var next_line := "NEXT LV.%d: x%.2f DMG · %.1fs CD" % [sel_lv + 1, next_mult, next_cd]
			if cur_heal_frac > 0.0:
				var next_heal_frac := ClassSkillCatalog.get_skill_heal_fraction(_selected_skill_id, sel_lv + 1)
				next_line += " · %d%% HEAL" % roundi(next_heal_frac * 100.0)
			_add_label(insp, next_line, Vector2(104, 108), Vector2(240, 14), 9, Color("98f0b8"))

		var desc_lbl := _add_label(insp, str(sel_def["description"]), Vector2(14, 126), Vector2(330, 50), 12, Color("d8ced8"))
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
		upg_btn.name = "InspectorUpgradeButton"
		upg_btn.add_theme_font_size_override("font_size", 12)
		upg_btn.disabled = not sel_can_upg

	# ---- RIGHT COLUMN: Spacious 3x4 Grid of all 12 Class Skills ----
	var grimoire_bounds := Control.new()
	grimoire_bounds.name = "SkillGrimoireBox"
	grimoire_bounds.position = Vector2(390.0, 74.0)
	grimoire_bounds.size = Vector2(760.0, 548.0)
	grimoire_bounds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(grimoire_bounds)

	_add_label(content, "ALL 12 %s SKILLS  (CLICK TO INSPECT · DOUBLE-CLICK TO EQUIP)" % str(cdef["name"]), Vector2(394, 76), Vector2(750, 18), 10, Color("e3b57f"))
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
	if not _run_manager.is_forge_unlocked():
		show_title_screen()
		return
	if not return_target.is_empty():
		_subwindow_return = return_target
	_current_menu_screen = "gacha"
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
	var unlocked_skills_count := _run_manager.get_unlocked_skill_count()

	# Header bar
	var emblem := TextureRect.new()
	emblem.position = Vector2(18.0, 10.0)
	emblem.size = Vector2(46.0, 46.0)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture = load(str(cdef["emblem_path"])) as Texture2D
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(emblem)

	_add_label(content, "%s  SOUL SUMMON ALTAR" % str(cdef["name"]), Vector2(74, 8), Vector2(480, 30), 22, Color("ffe4a8"))
	_add_label(content, "%d / 12 SKILLS COLLECTED  ·  DUPLICATES AWARD SKILL SHARDS" % unlocked_skills_count, Vector2(74, 38), Vector2(490, 20), 11, Color("c8badc"))

	# Glowing Souls Pill
	var soul_pill := Panel.new()
	soul_pill.position = Vector2(562.0, 12.0)
	soul_pill.size = Vector2(146.0, 42.0)
	var sp_st := StyleBoxFlat.new()
	sp_st.bg_color = Color(0.055, 0.088, 0.135, 0.95)
	sp_st.border_color = Color("76d4ff")
	sp_st.set_border_width_all(2)
	sp_st.set_corner_radius_all(4)
	soul_pill.add_theme_stylebox_override("panel", sp_st)
	content.add_child(soul_pill)
	_add_label(soul_pill, "SOULS:  %d" % souls, Vector2(8, 8), Vector2(130, 26), 15, Color("a6e8ff"), HORIZONTAL_ALIGNMENT_CENTER)

	var guide_btn := _add_button(content, "? GUIDE", Vector2(716, 12), Vector2(96, 42), Color.WHITE, _start_forge_tutorial.bind("gacha"), false)
	guide_btn.name = "GachaGuideButton"
	guide_btn.add_theme_font_size_override("font_size", 11)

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
	showcase.name = "GachaShowcasePanel"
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

	var single_cost := ClassSkillCatalog.GACHA_SINGLE_COST
	var multi_cost := ClassSkillCatalog.GACHA_MULTI_COST
	_add_label(
		showcase,
		"RATES:   COMMON %d%%   ·   RARE %d%%   ·   EPIC %d%%   ·   LEGENDARY %d%%" % [
			int(ClassSkillCatalog.RARITY_WEIGHTS["common"]),
			int(ClassSkillCatalog.RARITY_WEIGHTS["rare"]),
			int(ClassSkillCatalog.RARITY_WEIGHTS["epic"]),
			int(ClassSkillCatalog.RARITY_WEIGHTS["legendary"]),
		],
		Vector2(24, 164),
		Vector2(640, 20),
		11,
		Color("9ad8ff")
	)
	_add_label(
		showcase,
		"10x SUMMON (%d SOULS) GUARANTEES AT LEAST ONE RARE+ SKILL!" % multi_cost,
		Vector2(24, 188),
		Vector2(640, 22),
		12,
		Color("ffd048")
	)

	# Right side: Big Summon 1x & Summon 10x Buttons
	var can_1 := _run_manager.can_afford_gacha(1)
	var btn_1 := _add_button(
		showcase,
		"SUMMON 1x   —   %d SOUL%s" % [single_cost, "" if single_cost == 1 else "S"],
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
		"SUMMON 10x   —   %d SOULS" % multi_cost,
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
	var now_ms := Time.get_ticks_msec()
	var is_double_click := (skill_id == _last_skill_click_id and now_ms - _last_skill_click_ms <= 360)
	_last_skill_click_id = skill_id
	_last_skill_click_ms = now_ms
	_selected_skill_id = skill_id
	if is_double_click and _run_manager.is_skill_unlocked(skill_id):
		_equip_skill_to_selected(skill_id)
		return
	_audio_manager.play_sfx("ui")
	_show_skills_window(_subwindow_return)


func _auto_equip_best_skills() -> void:
	if _run_manager.auto_equip_best_skills() > 0:
		_audio_manager.play_sfx("upgrade_purchase")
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

	var full_bg := ColorRect.new()
	full_bg.name = "FullViewportRitualBackdrop"
	full_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_bg.color = Color(0.015, 0.008, 0.024, 0.96)
	full_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_gacha_reveal_layer.add_child(full_bg)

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
	bg.color = Color(0.0, 0.0, 0.0, 0.0)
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

	var auto_slot := int(r.get("auto_equipped_slot", -1))
	var badge_txt := ""
	if is_new:
		if auto_slot >= 0:
			badge_txt = ("NEW! · EQUIPPED SLOT [%d]" % (auto_slot + 1)) if detailed else ("NEW · SLOT [%d]" % (auto_slot + 1))
		else:
			badge_txt = "NEW SKILL UNLOCKED!" if detailed else "NEW UNLOCK!"
	else:
		badge_txt = ("DUPLICATE  ·  +%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"] if detailed else "+%d SHARD%s" % [shards_gained, "" if shards_gained == 1 else "S"])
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
	_current_menu_screen = "settings"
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
	_build_audio_settings(content, 166.0)
	_display_mode_button = _add_button(content, "", Vector2(56, 366), Vector2(448, 44), Color.WHITE, _toggle_fullscreen_mode, false)
	_display_mode_button.name = "DisplayModeToggle"
	_display_mode_button.add_theme_font_size_override("font_size", 12)
	_update_display_mode_button_text()
	_add_button(content, "SAVE AND RETURN", Vector2(56, 422), Vector2(448, 54), Color.WHITE, _leave_settings, true)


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

	var background_texture := load(background_path) as Texture2D
	if background_texture == null:
		push_error("Could not load screen background: %s" % background_path)

	# Full-bleed edge-to-edge viewport backdrop so fullscreen / maximized windows have zero black borders
	_screen_backdrop_holder = Control.new()
	_screen_backdrop_holder.name = "FullBleedBackdrop"
	_screen_backdrop_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_backdrop_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_layer.add_child(_screen_backdrop_holder)
	if background_texture != null:
		var full_bg := TextureRect.new()
		full_bg.name = "FullBleedBackground"
		full_bg.texture = background_texture
		full_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		full_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		full_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		full_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		full_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen_backdrop_holder.add_child(full_bg)
	var full_shade := ColorRect.new()
	full_shade.name = "FullBleedShade"
	full_shade.color = Color(0.012, 0.008, 0.016, shade_alpha)
	full_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_backdrop_holder.add_child(full_shade)

	_screen_root = Control.new()
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_screen_root.size = Vector2(1280.0, 720.0)
	_screen_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen_layer.add_child(_screen_root)
	_fit_design_canvas(_screen_root)

	if background_texture != null:
		var background := TextureRect.new()
		background.name = "Background"
		background.texture = background_texture
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.modulate.a = 0.0
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen_root.add_child(background)
		_screen_root.move_child(background, 0)


func _clear_screen() -> void:
	if _screen_layer != null and is_instance_valid(_screen_layer):
		_screen_layer.queue_free()
	_screen_layer = null
	_screen_backdrop_holder = null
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
	_close_guided_tutorial(false)
	_clear_difficulty_ascension_modal()
	_current_menu_screen = "profile"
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
	_pending_delete_username = ""
	_ensure_profile_full_bleed_backdrop()
	_refresh_profile_options()
	_rebuild_character_roster_cards()
	_audio_manager.set_music_theme("menu")


func _ensure_profile_full_bleed_backdrop() -> void:
	var profile_layer := $ProfileLayer as CanvasLayer
	if profile_layer == null:
		return
	var legacy_bg := _profile_root.get_node_or_null("Background") as Control
	var legacy_scrim := _profile_root.get_node_or_null("Scrim") as Control
	var legacy_card := _profile_root.get_node_or_null("Card") as Control
	if legacy_bg != null:
		legacy_bg.visible = false
	if legacy_scrim != null:
		legacy_scrim.visible = false
	if legacy_card != null:
		legacy_card.visible = false

	var holder := profile_layer.get_node_or_null("ProfileFullBleed") as Control
	if holder == null:
		holder = Control.new()
		holder.name = "ProfileFullBleed"
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		profile_layer.add_child(holder)
		profile_layer.move_child(holder, 0)

		var bg_tex := load("res://ASSETS/UI ASSETS/Menus/Menu Backdrop — Profile Registry.png") as Texture2D
		if bg_tex != null:
			var bg := TextureRect.new()
			bg.name = "ProfileBgTex"
			bg.texture = bg_tex
			bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(bg)
		var scrim := ColorRect.new()
		scrim.name = "ProfileBgScrim"
		scrim.color = Color(0.012, 0.008, 0.018, 0.48)
		scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(scrim)
	holder.visible = true


func _hide_profile_full_bleed_backdrop() -> void:
	var profile_layer := $ProfileLayer as CanvasLayer
	if profile_layer == null:
		return
	var holder := profile_layer.get_node_or_null("ProfileFullBleed") as Control
	if holder != null:
		holder.visible = false


func _rebuild_character_roster_cards() -> void:
	if _profile_roster_container != null and is_instance_valid(_profile_roster_container):
		_profile_roster_container.queue_free()
	_profile_roster_container = Control.new()
	_profile_roster_container.name = "CharacterRosterRoot"
	_profile_roster_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_profile_roster_container.mouse_filter = Control.MOUSE_FILTER_PASS
	_profile_root.add_child(_profile_roster_container)
	# Keep DeleteConfirmation on top of the roster UI
	if is_instance_valid(_profile_delete_confirmation):
		_profile_root.move_child(_profile_delete_confirmation, _profile_root.get_child_count() - 1)

	var panel := _make_panel(_profile_roster_container, Vector2(54.0, 34.0), Vector2(1172.0, 652.0))
	panel.name = "CharacterRosterPanel"
	var content := _panel_content(panel)
	var profiles := _run_manager.get_profiles()

	# Header bar
	_add_label(
		content,
		"D E A D   P L A Y E R   W A L K I N G   /   C H A R A C T E R   R O S T E R",
		Vector2(28.0, 16.0),
		Vector2(660.0, 20.0),
		12,
		Color("ff5d70")
	)
	_add_label(
		content,
		"SELECT YOUR CHARACTER",
		Vector2(28.0, 36.0),
		Vector2(540.0, 44.0),
		34,
		Color("f6efe4")
	)
	var count_text := "%d CHARACTER" % profiles.size() if profiles.size() == 1 else "%d CHARACTERS" % profiles.size()
	_add_label(
		content,
		"%s  ·  CLICK A CHARACTER CARD TO ENTER THE SANCTUM" % count_text,
		Vector2(28.0, 80.0),
		Vector2(660.0, 20.0),
		11,
		Color("c6aeb8")
	)

	var create_new_btn := _add_button(
		content,
		"+ CREATE NEW CHARACTER",
		Vector2(852.0, 28.0),
		Vector2(276.0, 52.0),
		Color.WHITE,
		_show_create_character_modal,
		true
	)
	create_new_btn.name = "CreateNewCharacterButton"
	create_new_btn.add_theme_font_size_override("font_size", 14)

	_add_color_rect(content, "RosterHeaderRule", Vector2(24.0, 108.0), Vector2(1108.0, 1.0), Color("462936"))

	if profiles.is_empty():
		var empty_box := Panel.new()
		empty_box.name = "EmptyRosterPanel"
		empty_box.position = Vector2(256.0, 186.0)
		empty_box.size = Vector2(644.0, 316.0)
		var est := StyleBoxFlat.new()
		est.bg_color = Color(0.036, 0.024, 0.048, 0.94)
		est.border_color = Color("5a3446")
		est.set_border_width_all(2)
		est.set_corner_radius_all(6)
		empty_box.add_theme_stylebox_override("panel", est)
		content.add_child(empty_box)

		# Preview row of all 4 cute chibi icons in the empty state!
		for ci in range(ClassSkillCatalog.CLASS_ORDER.size()):
			var cid := ClassSkillCatalog.CLASS_ORDER[ci]
			var c_ico := TextureRect.new()
			c_ico.position = Vector2(138.0 + float(ci) * 96.0, 28.0)
			c_ico.size = Vector2(80.0, 80.0)
			c_ico.texture = load(ClassSkillCatalog.get_class_chibi_icon_path(cid)) as Texture2D
			c_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			c_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			empty_box.add_child(c_ico)

		_add_label(empty_box, "NO CHARACTERS CREATED YET", Vector2(36.0, 126.0), Vector2(572.0, 34.0), 24, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(
			empty_box,
			"Create a survivor and choose your class — Swordsman, Marksman, Tank, or Mage.\nEach character keeps its own Scrap, Souls, Skills, and Previous Selves.",
			Vector2(44.0, 166.0),
			Vector2(556.0, 56.0),
			13,
			Color("c8b4be"),
			HORIZONTAL_ALIGNMENT_CENTER
		)
		var first_create_btn := _add_button(
			empty_box,
			"+ CREATE YOUR FIRST CHARACTER",
			Vector2(142.0, 236.0),
			Vector2(360.0, 52.0),
			Color.WHITE,
			_show_create_character_modal,
			true
		)
		first_create_btn.name = "CreateFirstCharacterButton"
		first_create_btn.add_theme_font_size_override("font_size", 14)
		return

	var scroll := ScrollContainer.new()
	scroll.name = "CharacterCardsScroll"
	scroll.position = Vector2(24.0, 122.0)
	scroll.size = Vector2(1108.0, 496.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)

	var grid := GridContainer.new()
	grid.name = "CharacterCardsGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	var card_w := 352.0
	var card_h := 222.0
	for username in profiles:
		var summary := _run_manager.get_profile_summary(username)
		var pclass := str(summary.get("player_class", "swordsman"))
		var cdef := ClassSkillCatalog.get_class_def(pclass)
		var accent: Color = cdef.get("accent", Color("ff4460")) as Color
		var secondary: Color = cdef.get("secondary", Color("ffd690")) as Color
		var is_last := not _run_manager.last_active_profile_name.is_empty() and username.to_lower() == _run_manager.last_active_profile_name.to_lower()

		var card := Panel.new()
		card.name = "CharacterCard_%s" % username
		card.custom_minimum_size = Vector2(card_w, card_h)
		card.size = Vector2(card_w, card_h)
		var cst := StyleBoxFlat.new()
		cst.bg_color = Color(0.056, 0.036, 0.068, 0.96) if is_last else Color(0.038, 0.026, 0.048, 0.94)
		cst.border_color = Color("ffd058") if is_last else accent.darkened(0.15)
		cst.set_border_width_all(2)
		cst.set_corner_radius_all(6)
		card.add_theme_stylebox_override("panel", cst)
		grid.add_child(card)

		# Accent top strip
		_add_color_rect(card, "AccentStrip", Vector2(2.0, 2.0), Vector2(card_w - 4.0, 4.0), accent)

		# Clickable upper card area launches directly into this character
		var card_click := Button.new()
		card_click.position = Vector2(0.0, 0.0)
		card_click.size = Vector2(card_w, 160.0)
		card_click.flat = true
		card_click.focus_mode = Control.FOCUS_NONE
		card_click.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card_click.pressed.connect(_play_character_card.bind(username))
		card.add_child(card_click)

		# Framed Chibi Class Portrait
		var portrait_frame := Panel.new()
		portrait_frame.position = Vector2(14.0, 18.0)
		portrait_frame.size = Vector2(102.0, 102.0)
		portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pf_st := StyleBoxFlat.new()
		pf_st.bg_color = Color("120b18")
		pf_st.border_color = accent
		pf_st.set_border_width_all(2)
		pf_st.set_corner_radius_all(6)
		portrait_frame.add_theme_stylebox_override("panel", pf_st)
		card.add_child(portrait_frame)

		var chibi := TextureRect.new()
		chibi.name = "ChibiPortrait"
		chibi.position = Vector2(3.0, 3.0)
		chibi.size = Vector2(96.0, 96.0)
		chibi.texture = load(ClassSkillCatalog.get_class_chibi_icon_path(pclass)) as Texture2D
		chibi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		chibi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		chibi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait_frame.add_child(chibi)

		_add_label(card, username, Vector2(128.0, 16.0), Vector2(210.0, 28.0), 19, Color("faf2ea"))
		_add_label(card, "%s  ·  %s" % [str(cdef["name"]), str(cdef["weapon_name"])], Vector2(128.0, 44.0), Vector2(210.0, 18.0), 10, secondary)

		if is_last:
			var recent_badge := Panel.new()
			recent_badge.position = Vector2(252.0, 14.0)
			recent_badge.size = Vector2(86.0, 18.0)
			recent_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var rb_st := StyleBoxFlat.new()
			rb_st.bg_color = Color(0.22, 0.16, 0.05, 0.94)
			rb_st.border_color = Color("ffd058")
			rb_st.set_border_width_all(1)
			rb_st.set_corner_radius_all(3)
			recent_badge.add_theme_stylebox_override("panel", rb_st)
			card.add_child(recent_badge)
			_add_label(recent_badge, "LAST PLAYED", Vector2(2.0, 0.0), Vector2(82.0, 18.0), 8, Color("ffe294"), HORIZONTAL_ALIGNMENT_CENTER)

		var stats_box := ColorRect.new()
		stats_box.position = Vector2(128.0, 68.0)
		stats_box.size = Vector2(210.0, 52.0)
		stats_box.color = Color(0.022, 0.016, 0.032, 0.90)
		stats_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(stats_box)
		_add_label(
			stats_box,
			"RUNS %02d   ·   ECHOES %d\nSCRAP %d   ·   SOULS %d" % [
				int(summary.get("attempts", 0)),
				int(summary.get("echo_count", 0)),
				int(summary.get("points", 0)),
				int(summary.get("souls", 0)),
			],
			Vector2(8.0, 4.0),
			Vector2(194.0, 44.0),
			11,
			Color("dfd2dc")
		)

		var has_echoes := int(summary.get("echo_count", 0)) > 0
		var p_diff := DifficultyCatalog.normalize_difficulty(str(summary.get("difficulty", DifficultyCatalog.DEFAULT_DIFFICULTY)))
		var p_ddef := DifficultyCatalog.get_difficulty_def(p_diff)
		var p_cleared_list: Array = summary.get("cleared_difficulties", []) as Array
		var p_diff_cleared := p_diff in p_cleared_list
		var diff_icon_sm := TextureRect.new()
		diff_icon_sm.name = "CardDifficultyCrest"
		diff_icon_sm.position = Vector2(14.0, 126.0)
		diff_icon_sm.size = Vector2(24.0, 24.0)
		diff_icon_sm.texture = load(str(p_ddef["icon_path"])) as Texture2D
		diff_icon_sm.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		diff_icon_sm.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		diff_icon_sm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(diff_icon_sm)
		var status_line := "%s%s  ·  %s" % [
			str(p_ddef["name"]),
			" ★" if p_diff_cleared else "",
			"SANCTUM AWAKENED" if has_echoes else "FIRST RUN",
		]
		_add_label(card, status_line, Vector2(44.0, 129.0), Vector2(294.0, 18.0), 10, p_ddef["secondary"] as Color)

		var play_btn := _add_button(
			card,
			"PLAY",
			Vector2(14.0, 160.0),
			Vector2(216.0, 44.0),
			Color.WHITE,
			_play_character_card.bind(username),
			true
		)
		play_btn.name = "PlayCharacter_%s" % username
		play_btn.add_theme_font_size_override("font_size", 13)

		var del_btn := _add_button(
			card,
			"DELETE",
			Vector2(238.0, 160.0),
			Vector2(100.0, 44.0),
			Color.WHITE,
			_request_delete_character.bind(username),
			false
		)
		del_btn.name = "DeleteCharacter_%s" % username
		del_btn.add_theme_font_size_override("font_size", 11)
		del_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_SECONDARY_TEX, 10.0, Color(1.0, 0.72, 0.76, 1.0)))


func _play_character_card(username: String) -> void:
	if not _run_manager.select_profile(username):
		return
	_hide_profile_full_bleed_backdrop()
	show_title_screen()


func _request_delete_character(username: String) -> void:
	if not _run_manager.get_profiles().has(username):
		return
	_pending_delete_username = username
	_profile_delete_description.text = (
		"Delete %s and permanently erase its runs, scrap, upgrades, tutorial status, "
		+ "and Previous Selves? This cannot be undone."
	) % username
	_profile_delete_confirmation.visible = true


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
	var preferred_name := _run_manager.active_profile_name if not _run_manager.active_profile_name.is_empty() else _run_manager.last_active_profile_name
	for index in profiles.size():
		_profile_selector.add_item(profiles[index])
		if not preferred_name.is_empty() and profiles[index].to_lower() == preferred_name.to_lower():
			selected_index = index
	if selected_index < 0 and not profiles.is_empty():
		selected_index = 0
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
	var pdiff := str(DifficultyCatalog.get_difficulty_def(str(summary.get("difficulty", DifficultyCatalog.DEFAULT_DIFFICULTY)))["name"])
	_profile_summary_label.text = (
		"%s  [%s · %s]  ·  RUNS %02d  ·  SCRAP %d  ·  SOULS %d  ·  ECHOES %d"
		% [
			username.to_upper(),
			pclass,
			pdiff,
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
	_hide_profile_full_bleed_backdrop()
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
	_pending_delete_username = username
	_profile_delete_description.text = (
		"Delete %s and permanently erase its runs, scrap, upgrades, tutorial status, "
		+ "and Previous Selves? This cannot be undone."
	) % username
	_profile_delete_confirmation.visible = true


func _cancel_profile_delete() -> void:
	_pending_delete_username = ""
	_profile_delete_confirmation.visible = false


func _confirm_profile_delete() -> void:
	var username := _pending_delete_username
	if username.is_empty():
		var selected_index := _profile_selector.selected
		if selected_index >= 0 and selected_index < _profile_selector.item_count:
			username = _profile_selector.get_item_text(selected_index)
	if username.is_empty():
		_profile_delete_confirmation.visible = false
		_profile_status.text = "Select a saved profile first."
		return
	if not _run_manager.delete_profile(username):
		_profile_delete_confirmation.visible = false
		_profile_status.text = "The profile could not be deleted. Check available storage and try again."
		return
	_pending_delete_username = ""
	_profile_delete_confirmation.visible = false
	_profile_status.text = "%s was deleted." % username
	_refresh_profile_options()
	_rebuild_character_roster_cards()


func _create_profile() -> void:
	var username := _profile_username.text.strip_edges()
	var validation_error := _run_manager.validate_profile_name(username)
	if not validation_error.is_empty():
		_profile_status.text = validation_error
		return
	_pending_profile_username = username
	_pending_profile_difficulty = DifficultyCatalog.DEFAULT_DIFFICULTY
	_show_class_picker_modal(username)


func _show_create_character_modal() -> void:
	_pending_profile_username = ""
	_selected_create_class = "swordsman"
	_pending_profile_difficulty = DifficultyCatalog.DEFAULT_DIFFICULTY
	_show_class_picker_modal("")


func _show_class_picker_modal(username: String) -> void:
	_clear_class_picker_modal()
	_difficulty_picker_cards.clear()
	_class_picker_layer = CanvasLayer.new()
	_class_picker_layer.name = "ClassPickerLayer"
	_class_picker_layer.layer = 16
	add_child(_class_picker_layer)

	# Full-viewport scrim behind the design canvas so maximized/ultrawide screens have zero gaps
	var full_scrim := ColorRect.new()
	full_scrim.name = "FullScrim"
	full_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_scrim.color = Color(0.01, 0.008, 0.018, 0.88)
	full_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_class_picker_layer.add_child(full_scrim)

	var picker_root := Control.new()
	picker_root.name = "ClassPickerRoot"
	picker_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	picker_root.size = Vector2(1280.0, 720.0)
	picker_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_class_picker_layer.add_child(picker_root)
	_fit_design_canvas(picker_root)

	var panel := _make_panel(picker_root, Vector2(44, 16), Vector2(1192, 688))
	var content := _panel_content(panel)
	_add_label(content, "C R E A T E   N E W   C H A R A C T E R", Vector2(24, 6), Vector2(1120, 18), 11, Color("ff5d70"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_label(content, "NAME, DIFFICULTY & CLASS", Vector2(24, 22), Vector2(1120, 34), 26, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)

	# Character Name Input Bar
	_add_label(content, "CHARACTER NAME", Vector2(32, 62), Vector2(150, 36), 11, Color("ffd28d"))
	_create_name_input = LineEdit.new()
	_create_name_input.name = "CreateCharacterNameInput"
	_create_name_input.position = Vector2(174.0, 60.0)
	_create_name_input.size = Vector2(420.0, 38.0)
	_create_name_input.max_length = PersistentRunManager.MAX_PROFILE_NAME_LENGTH
	_create_name_input.placeholder_text = "Enter character name (max 20 chars)..."
	_create_name_input.text = username
	_create_name_input.add_theme_font_size_override("font_size", 14)
	_create_name_input.add_theme_color_override("font_color", Color("f6efe4"))
	_create_name_input.add_theme_color_override("font_placeholder_color", Color("8c7884"))
	var in_norm := StyleBoxFlat.new()
	in_norm.bg_color = Color(0.055, 0.036, 0.052, 0.96)
	in_norm.border_color = Color("6a3a4c")
	in_norm.set_border_width_all(2)
	in_norm.set_corner_radius_all(4)
	in_norm.content_margin_left = 12.0
	in_norm.content_margin_right = 12.0
	var in_foc := in_norm.duplicate() as StyleBoxFlat
	in_foc.border_color = Color("ff5c72")
	_create_name_input.add_theme_stylebox_override("normal", in_norm)
	_create_name_input.add_theme_stylebox_override("focus", in_foc)
	_create_name_input.text_submitted.connect(func(_t: String) -> void: _confirm_create_profile_with_class(_selected_create_class))
	content.add_child(_create_name_input)

	_create_status_label = _add_label(content, "", Vector2(610.0, 60.0), Vector2(526.0, 38.0), 12, Color("ff788a"))
	_create_status_label.name = "CreateCharacterStatus"

	# ---- STEP 1: DIFFICULTY SELECTOR (PERMANENT & IRREVERSIBLE) ----
	var diff_header_icon := TextureRect.new()
	diff_header_icon.position = Vector2(32.0, 105.0)
	diff_header_icon.size = Vector2(18.0, 18.0)
	diff_header_icon.texture = DIFFICULTY_LOCK_SEAL_TEX
	diff_header_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	diff_header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	diff_header_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(diff_header_icon)
	_add_label(
		content,
		"DIFFICULTY  (PERMANENT ON CREATION — CANNOT BE REVERTED LATER; ONLY ASCEND AFTER CLEARING)",
		Vector2(54.0, 104.0),
		Vector2(1080.0, 20.0),
		10,
		Color("ffb0bc")
	)

	var card_w := 264.0
	var gap := 14.0
	var start_x := 32.0
	for d_idx in range(DifficultyCatalog.DIFFICULTY_ORDER.size()):
		var did := DifficultyCatalog.DIFFICULTY_ORDER[d_idx]
		var ddef := DifficultyCatalog.get_difficulty_def(did)
		var d_accent: Color = ddef["accent"] as Color
		var d_secondary: Color = ddef["secondary"] as Color
		var d_selected := did == _pending_profile_difficulty
		var dx := start_x + float(d_idx) * (card_w + gap)

		var dcard := Panel.new()
		dcard.name = "DifficultyCard_%s" % did
		dcard.position = Vector2(dx, 126.0)
		dcard.size = Vector2(card_w, 100.0)
		var dst := StyleBoxFlat.new()
		dst.bg_color = Color(0.082, 0.052, 0.104, 0.98) if d_selected else Color(0.034, 0.024, 0.048, 0.92)
		dst.border_color = Color("ffd058") if d_selected else d_accent.darkened(0.25)
		dst.set_border_width_all(3 if d_selected else 1)
		dst.set_corner_radius_all(6)
		dcard.add_theme_stylebox_override("panel", dst)
		content.add_child(dcard)
		_difficulty_picker_cards[did] = dcard

		var d_btn := Button.new()
		d_btn.name = "ChooseDifficulty_%s" % did
		d_btn.position = Vector2.ZERO
		d_btn.size = Vector2(card_w, 100.0)
		d_btn.flat = true
		d_btn.focus_mode = Control.FOCUS_NONE
		d_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		d_btn.tooltip_text = "%s — %s" % [str(ddef["name"]), str(ddef["description"])]
		d_btn.pressed.connect(_select_create_difficulty.bind(did))
		dcard.add_child(d_btn)

		var d_crest := TextureRect.new()
		d_crest.name = "DifficultyCrest_%s" % did
		d_crest.position = Vector2(10.0, 18.0)
		d_crest.size = Vector2(64.0, 64.0)
		d_crest.texture = load(str(ddef["icon_path"])) as Texture2D
		d_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		d_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		d_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dcard.add_child(d_crest)

		_add_label(dcard, str(ddef["name"]), Vector2(80.0, 10.0), Vector2(114.0, 22.0), 16, d_secondary)
		var sel_tag := _add_label(dcard, "SELECTED" if d_selected else "", Vector2(184.0, 12.0), Vector2(72.0, 16.0), 9, Color("ffd058"), HORIZONTAL_ALIGNMENT_RIGHT)
		sel_tag.name = "SelectedTag"
		_add_label(dcard, str(ddef["title"]), Vector2(80.0, 32.0), Vector2(176.0, 16.0), 9, d_accent)
		_add_label(dcard, DifficultyCatalog.format_multiplier_summary(did), Vector2(80.0, 52.0), Vector2(176.0, 18.0), 9, Color("ece2e8"))
		var reward_pct := roundi((float(ddef["reward_mult"]) - 1.0) * 100.0)
		var sub_note := ("+%d%% SCRAP · LOCKED" % reward_pct) if reward_pct > 0 else "IRREVERSIBLE"
		_add_label(dcard, sub_note, Vector2(80.0, 72.0), Vector2(176.0, 16.0), 9, Color("ffd28d") if reward_pct > 0 else Color("a8909c"))

	# ---- STEP 2: CLASS CARDS ----
	for idx in range(ClassSkillCatalog.CLASS_ORDER.size()):
		var cid := ClassSkillCatalog.CLASS_ORDER[idx]
		var cdef := ClassSkillCatalog.get_class_def(cid)
		var accent: Color = cdef["accent"] as Color
		var secondary: Color = cdef["secondary"] as Color
		var is_selected := cid == _selected_create_class
		var cx := start_x + float(idx) * (card_w + gap)
		var ccard := Panel.new()
		ccard.name = "ClassCard_%s" % cid
		ccard.position = Vector2(cx, 238.0)
		ccard.size = Vector2(card_w, 356.0)
		var cst := StyleBoxFlat.new()
		cst.bg_color = Color(0.068, 0.044, 0.088, 0.97) if is_selected else Color(0.038, 0.028, 0.052, 0.94)
		cst.border_color = Color("ffd058") if is_selected else accent
		cst.set_border_width_all(3 if is_selected else 2)
		cst.set_corner_radius_all(6)
		ccard.add_theme_stylebox_override("panel", cst)
		content.add_child(ccard)

		var select_card_btn := Button.new()
		select_card_btn.position = Vector2.ZERO
		select_card_btn.size = Vector2(card_w, 296.0)
		select_card_btn.flat = true
		select_card_btn.focus_mode = Control.FOCUS_NONE
		select_card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		select_card_btn.pressed.connect(_select_create_class.bind(cid))
		ccard.add_child(select_card_btn)

		# Framed Chibi Class Portrait
		var portrait_box := Panel.new()
		portrait_box.position = Vector2((card_w - 94.0) * 0.5, 10.0)
		portrait_box.size = Vector2(94.0, 94.0)
		portrait_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pb_st := StyleBoxFlat.new()
		pb_st.bg_color = Color("120a18")
		pb_st.border_color = Color("ffd058") if is_selected else accent
		pb_st.set_border_width_all(2)
		pb_st.set_corner_radius_all(6)
		portrait_box.add_theme_stylebox_override("panel", pb_st)
		ccard.add_child(portrait_box)

		var chibi_img := TextureRect.new()
		chibi_img.name = "ChibiClassIcon_%s" % cid
		chibi_img.position = Vector2(3.0, 3.0)
		chibi_img.size = Vector2(88.0, 88.0)
		chibi_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		chibi_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		chibi_img.texture = load(ClassSkillCatalog.get_class_chibi_icon_path(cid)) as Texture2D
		chibi_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait_box.add_child(chibi_img)

		_add_label(ccard, str(cdef["name"]), Vector2(12, 108), Vector2(card_w - 24.0, 24), 18, secondary, HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(ccard, "%s  ·  %s" % [str(cdef["title"]), str(cdef["weapon_name"])], Vector2(12, 132), Vector2(card_w - 24.0, 16), 9, accent, HORIZONTAL_ALIGNMENT_CENTER)

		var stats_text := "HP: %d  ATK: %d  DEF: %d%%\nASPD: %.2f/s  ·  %s" % [
			int(cdef["base_health"]),
			int(cdef["base_damage"]),
			roundi(float(cdef["damage_reduction"]) * 100.0),
			float(cdef.get("attack_speed", 1.8)),
			str(cdef.get("resource_name", "STAMINA")),
		]
		var stat_box := ColorRect.new()
		stat_box.position = Vector2(14, 152)
		stat_box.size = Vector2(card_w - 28.0, 46.0)
		stat_box.color = Color(0.022, 0.018, 0.032, 0.92)
		stat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ccard.add_child(stat_box)
		_add_label(ccard, stats_text, Vector2(16, 155), Vector2(card_w - 32.0, 40.0), 11, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)

		_add_label(ccard, str(cdef["description"]), Vector2(14, 204), Vector2(card_w - 28.0, 86.0), 10, Color("c8bcc4"), HORIZONTAL_ALIGNMENT_CENTER)

		var pick_btn := _add_button(
			ccard,
			"CHOOSE %s" % str(cdef["name"]),
			Vector2(16, 298),
			Vector2(card_w - 32.0, 44.0),
			Color.WHITE,
			_confirm_create_profile_with_class.bind(cid),
			true
		)
		pick_btn.name = "ChooseClass_%s" % cid
		pick_btn.add_theme_font_size_override("font_size", 12)

	var sel_ddef := DifficultyCatalog.get_difficulty_def(_pending_profile_difficulty)
	_difficulty_picker_note = _add_label(
		content,
		"LOCKED DIFFICULTY: %s (%s) — CANNOT BE REVERTED" % [
			str(sel_ddef["name"]),
			DifficultyCatalog.format_multiplier_summary(_pending_profile_difficulty),
		],
		Vector2(32, 608),
		Vector2(570, 42),
		11,
		sel_ddef["secondary"] as Color
	)
	_difficulty_picker_note.name = "DifficultyLockNote"

	var cancel_btn := _add_button(content, "CANCEL", Vector2(618, 608), Vector2(170, 44), Color.WHITE, _clear_class_picker_modal, false)
	cancel_btn.add_theme_font_size_override("font_size", 12)

	var confirm_btn := _add_button(
		content,
		"CREATE %s (%s)" % [
			str(ClassSkillCatalog.get_class_def(_selected_create_class)["name"]),
			str(sel_ddef["name"]),
		],
		Vector2(804, 608),
		Vector2(324, 44),
		Color.WHITE,
		func() -> void: _confirm_create_profile_with_class(_selected_create_class),
		true
	)
	confirm_btn.name = "ConfirmCreateCharacterButton"
	confirm_btn.add_theme_font_size_override("font_size", 12)

	if is_instance_valid(_create_name_input):
		_create_name_input.grab_focus()


func _select_create_class(chosen_class: String) -> void:
	_selected_create_class = ClassSkillCatalog.normalize_class(chosen_class)
	var typed := _create_name_input.text if is_instance_valid(_create_name_input) else _pending_profile_username
	_audio_manager.play_sfx("ui")
	_show_class_picker_modal(typed)


func _select_create_difficulty(chosen_difficulty: String) -> void:
	_pending_profile_difficulty = DifficultyCatalog.normalize_difficulty(chosen_difficulty)
	var typed := _create_name_input.text if is_instance_valid(_create_name_input) else _pending_profile_username
	_audio_manager.play_sfx("ui")
	_show_class_picker_modal(typed)


func _confirm_create_profile_with_class(chosen_class: String) -> void:
	var username := (
		_create_name_input.text.strip_edges()
		if is_instance_valid(_create_name_input)
		else _pending_profile_username.strip_edges()
	)
	var chosen_difficulty := DifficultyCatalog.normalize_difficulty(_pending_profile_difficulty)
	var validation_error := _run_manager.validate_profile_name(username)
	if not validation_error.is_empty():
		if is_instance_valid(_create_status_label):
			_create_status_label.text = validation_error
		return
	_clear_class_picker_modal()
	if not _run_manager.create_profile(username, chosen_class, chosen_difficulty):
		_profile_status.text = "The profile could not be saved. Check available storage and try again."
		return
	_last_gacha_results.clear()
	_hide_profile_full_bleed_backdrop()
	show_title_screen()


func _clear_class_picker_modal() -> void:
	_difficulty_picker_cards.clear()
	_difficulty_picker_note = null
	if _class_picker_layer != null and is_instance_valid(_class_picker_layer):
		_class_picker_layer.queue_free()
	_class_picker_layer = null


# ==============================================================================
# DIFFICULTY CLEARED & HIGHER DIFFICULTY ASCENSION PROMPT
# ==============================================================================
func _show_difficulty_clear_prompt(from_victory: bool = true) -> void:
	_clear_difficulty_ascension_modal()
	var current_diff := _run_manager.get_difficulty()
	var current_def := DifficultyCatalog.get_difficulty_def(current_diff)
	var higher_diffs := _run_manager.get_higher_difficulties()
	if not from_victory and (not _run_manager.can_ascend_difficulty() or higher_diffs.is_empty()):
		return

	_ascension_from_victory = from_victory
	_selected_ascension_difficulty = higher_diffs[0] if not higher_diffs.is_empty() else ""
	_ascension_cards.clear()
	_ascension_confirm_button = null

	_difficulty_ascension_layer = CanvasLayer.new()
	_difficulty_ascension_layer.name = "DifficultyAscensionLayer"
	_difficulty_ascension_layer.layer = 24
	add_child(_difficulty_ascension_layer)

	var full_scrim := ColorRect.new()
	full_scrim.name = "AscensionFullScrim"
	full_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_scrim.color = Color(0.008, 0.006, 0.016, 0.90)
	full_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_difficulty_ascension_layer.add_child(full_scrim)

	_difficulty_ascension_root = Control.new()
	_difficulty_ascension_root.name = "DifficultyAscensionRoot"
	_difficulty_ascension_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_difficulty_ascension_root.size = Vector2(1280.0, 720.0)
	_difficulty_ascension_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_difficulty_ascension_layer.add_child(_difficulty_ascension_root)
	_fit_design_canvas(_difficulty_ascension_root)

	var panel := _make_panel(_difficulty_ascension_root, Vector2(84.0, 32.0), Vector2(1112.0, 656.0))
	panel.name = "DifficultyAscensionPanel"
	var content := _panel_content(panel)

	# ---- TOP CELEBRATION BANNER ----
	var banner_box := Panel.new()
	banner_box.name = "AscensionBannerBox"
	banner_box.position = Vector2(18.0, 14.0)
	banner_box.size = Vector2(1060.0, 194.0)
	banner_box.clip_contents = true
	var b_style := StyleBoxFlat.new()
	b_style.bg_color = Color(0.04, 0.024, 0.056, 0.96)
	b_style.border_color = current_def["accent"] as Color
	b_style.set_border_width_all(2)
	b_style.set_corner_radius_all(6)
	banner_box.add_theme_stylebox_override("panel", b_style)
	content.add_child(banner_box)

	var banner_art := TextureRect.new()
	banner_art.name = "AscensionBannerArt"
	banner_art.position = Vector2(2.0, 2.0)
	banner_art.size = Vector2(1056.0, 190.0)
	banner_art.texture = DIFFICULTY_ASCENSION_BANNER_TEX
	banner_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	banner_art.modulate = Color(1.0, 1.0, 1.0, 0.72)
	banner_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.add_child(banner_art)

	var banner_scrim := ColorRect.new()
	banner_scrim.position = Vector2(2.0, 2.0)
	banner_scrim.size = Vector2(1056.0, 190.0)
	banner_scrim.color = Color(0.018, 0.010, 0.028, 0.56)
	banner_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.add_child(banner_scrim)

	var cleared_crest := TextureRect.new()
	cleared_crest.name = "ClearedDifficultyCrest"
	cleared_crest.position = Vector2(46.0, 48.0)
	cleared_crest.size = Vector2(98.0, 98.0)
	cleared_crest.texture = load(str(current_def["icon_path"])) as Texture2D
	cleared_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cleared_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cleared_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.add_child(cleared_crest)

	var crown_badge := TextureRect.new()
	crown_badge.name = "ClearedCrownBadge"
	crown_badge.position = Vector2(106.0, 24.0)
	crown_badge.size = Vector2(46.0, 46.0)
	crown_badge.texture = DIFFICULTY_CLEARED_CROWN_TEX
	crown_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.add_child(crown_badge)

	var eyebrow := (
		"V I C T O R Y   ·   F L O O R   1 0   C O N Q U E R E D"
		if from_victory
		else "S A N C T U M   A S C E N S I O N   ·   %s CLEARED" % str(current_def["name"])
	)
	_add_label(banner_box, eyebrow, Vector2(174.0, 20.0), Vector2(844.0, 22.0), 12, Color("ffd478"))
	var heading_text := (
		"%s DIFFICULTY CLEARED!" % str(current_def["name"])
		if from_victory
		else "ASCEND TO A HIGHER DIFFICULTY"
	)
	var heading_lbl := _add_label(banner_box, heading_text, Vector2(174.0, 44.0), Vector2(844.0, 46.0), 34, Color("faf2ea"))
	heading_lbl.name = "AscensionTitle"
	heading_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	heading_lbl.add_theme_constant_override("shadow_offset_x", 2)
	heading_lbl.add_theme_constant_override("shadow_offset_y", 2)

	var sub_text := ""
	if not higher_diffs.is_empty():
		sub_text = (
			"You defeated the Hollow Warden on %s. Do you wish to continue and ascend to a higher difficulty, stay on %s, or stop here?\nAscending permanently increases all mob and boss base stats and cannot be reverted."
			% [str(current_def["name"]), str(current_def["name"])]
			if from_victory
			else "Having conquered %s, you may permanently ascend this survivor to a higher difficulty tier.\nHigher difficulties strengthen every dungeon mob and boss and cannot be reverted."
			% str(current_def["name"])
		)
	else:
		sub_text = "You conquered INSANE — the highest trial in Dead Player Walking!\nNo higher difficulty remains. Choose whether to continue playing or return to the Main Menu."
	_add_label(banner_box, sub_text, Vector2(174.0, 96.0), Vector2(844.0, 82.0), 13, Color("e6d8e0"))

	# ---- MIDDLE SECTION: HIGHER DIFFICULTY CHOICES OR INSANE MASTERY ----
	if not higher_diffs.is_empty():
		var lock_ico := TextureRect.new()
		lock_ico.position = Vector2(22.0, 222.0)
		lock_ico.size = Vector2(20.0, 20.0)
		lock_ico.texture = DIFFICULTY_LOCK_SEAL_TEX
		lock_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(lock_ico)
		_add_label(
			content,
			"CHOOSE A HIGHER DIFFICULTY  (ONE-WAY ASCENSION — CANNOT REVERT TO %s OR LOWER)" % str(current_def["name"]),
			Vector2(48.0, 222.0),
			Vector2(1020.0, 22.0),
			11,
			Color("ffb4c0")
		)

		var card_count := higher_diffs.size()
		var card_w := 328.0 if card_count == 3 else (420.0 if card_count == 2 else 520.0)
		var card_gap := 20.0
		var total_w := float(card_count) * card_w + float(maxi(0, card_count - 1)) * card_gap
		var start_x := (1096.0 - total_w) * 0.5

		for idx in range(card_count):
			var did := higher_diffs[idx]
			var ddef := DifficultyCatalog.get_difficulty_def(did)
			var d_accent: Color = ddef["accent"] as Color
			var d_secondary: Color = ddef["secondary"] as Color
			var is_sel := did == _selected_ascension_difficulty
			var cx := start_x + float(idx) * (card_w + card_gap)

			var card := Panel.new()
			card.name = "AscendCard_%s" % did
			card.position = Vector2(cx, 254.0)
			card.size = Vector2(card_w, 276.0)
			var cst := StyleBoxFlat.new()
			cst.bg_color = Color(0.085, 0.052, 0.112, 0.98) if is_sel else Color(0.038, 0.026, 0.054, 0.94)
			cst.border_color = Color("ffd058") if is_sel else d_accent
			cst.set_border_width_all(3 if is_sel else 2)
			cst.set_corner_radius_all(6)
			card.add_theme_stylebox_override("panel", cst)
			content.add_child(card)
			_ascension_cards[did] = card

			var pick_btn := Button.new()
			pick_btn.name = "AscendOption_%s" % did
			pick_btn.position = Vector2.ZERO
			pick_btn.size = Vector2(card_w, 276.0)
			pick_btn.flat = true
			pick_btn.focus_mode = Control.FOCUS_NONE
			pick_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			pick_btn.pressed.connect(_select_ascension_difficulty.bind(did))
			card.add_child(pick_btn)

			var crest := TextureRect.new()
			crest.position = Vector2((card_w - 86.0) * 0.5, 14.0)
			crest.size = Vector2(86.0, 86.0)
			crest.texture = load(str(ddef["icon_path"])) as Texture2D
			crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(crest)

			var badge_lbl := _add_label(
				card,
				"SELECTED" if is_sel else ("NEXT TIER" if idx == 0 else "HIGHER TIER"),
				Vector2(14.0, 10.0),
				Vector2(card_w - 28.0, 18.0),
				9,
				Color("ffd058") if is_sel else Color("a898b0"),
				HORIZONTAL_ALIGNMENT_RIGHT
			)
			badge_lbl.name = "SelectionBadge"

			_add_label(card, str(ddef["name"]), Vector2(14.0, 104.0), Vector2(card_w - 28.0, 26.0), 22, d_secondary, HORIZONTAL_ALIGNMENT_CENTER)
			_add_label(card, str(ddef["title"]), Vector2(14.0, 130.0), Vector2(card_w - 28.0, 18.0), 10, d_accent, HORIZONTAL_ALIGNMENT_CENTER)

			var stat_panel := ColorRect.new()
			stat_panel.position = Vector2(18.0, 154.0)
			stat_panel.size = Vector2(card_w - 36.0, 50.0)
			stat_panel.color = Color(0.022, 0.016, 0.036, 0.92)
			stat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(stat_panel)
			var reward_pct := roundi((float(ddef["reward_mult"]) - 1.0) * 100.0)
			var bonus_line := ("+%d%% SCRAP REWARDS" % reward_pct) if reward_pct > 0 else "STANDARD SCRAP REWARDS"
			_add_label(
				stat_panel,
				"%s\n%s" % [DifficultyCatalog.format_multiplier_summary(did), bonus_line],
				Vector2(8.0, 4.0),
				Vector2(card_w - 52.0, 42.0),
				11,
				Color("f6efe4"),
				HORIZONTAL_ALIGNMENT_CENTER
			)

			_add_label(card, str(ddef["description"]), Vector2(18.0, 210.0), Vector2(card_w - 36.0, 56.0), 11, Color("cfc2ce"), HORIZONTAL_ALIGNMENT_CENTER)
	else:
		# Highest tier (INSANE) cleared — Sovereign Mastery showcase
		var mastery_box := Panel.new()
		mastery_box.name = "InsaneMasteryBox"
		mastery_box.position = Vector2(148.0, 238.0)
		mastery_box.size = Vector2(800.0, 286.0)
		var mst := StyleBoxFlat.new()
		mst.bg_color = Color(0.056, 0.030, 0.088, 0.96)
		mst.border_color = Color("ffd058")
		mst.set_border_width_all(2)
		mst.set_corner_radius_all(6)
		mastery_box.add_theme_stylebox_override("panel", mst)
		content.add_child(mastery_box)

		var big_crown := TextureRect.new()
		big_crown.position = Vector2(360.0, 18.0)
		big_crown.size = Vector2(80.0, 80.0)
		big_crown.texture = DIFFICULTY_CLEARED_CROWN_TEX
		big_crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		big_crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		big_crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mastery_box.add_child(big_crown)

		_add_label(mastery_box, "ABYSSAL SOVEREIGN — INSANE MASTERED", Vector2(28.0, 104.0), Vector2(744.0, 32.0), 22, Color("ffd878"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_label(
			mastery_box,
			"Every floor, mini-boss, and the Hollow Warden at maximum 2.00× HP / 1.75× DMG have fallen before you.\nWould you like to continue delving on INSANE or rest at the Main Menu?",
			Vector2(44.0, 144.0),
			Vector2(712.0, 56.0),
			13,
			Color("e2d4ec"),
			HORIZONTAL_ALIGNMENT_CENTER
		)

		var badge_row_x := 112.0
		for d_id in DifficultyCatalog.DIFFICULTY_ORDER:
			var dd := DifficultyCatalog.get_difficulty_def(d_id)
			var was_cleared := _run_manager.has_cleared_difficulty(d_id)
			var mini_c := TextureRect.new()
			mini_c.position = Vector2(badge_row_x, 212.0)
			mini_c.size = Vector2(44.0, 44.0)
			mini_c.texture = load(str(dd["icon_path"])) as Texture2D
			mini_c.modulate = Color.WHITE if was_cleared else Color(0.5, 0.48, 0.56, 0.65)
			mini_c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mini_c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mini_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mastery_box.add_child(mini_c)
			_add_label(
				mastery_box,
				"%s%s" % [str(dd["name"]), " ★" if was_cleared else ""],
				Vector2(badge_row_x + 48.0, 222.0),
				Vector2(96.0, 22.0),
				10,
				dd["secondary"] as Color if was_cleared else Color("8a7c92")
			)
			badge_row_x += 150.0

	# ---- BOTTOM ACTION BUTTONS ----
	if from_victory:
		if not higher_diffs.is_empty():
			var sel_name := str(DifficultyCatalog.get_difficulty_def(_selected_ascension_difficulty)["name"])
			_ascension_confirm_button = _add_button(
				content,
				"CONTINUE & ASCEND TO %s" % sel_name,
				Vector2(24.0, 556.0),
				Vector2(408.0, 56.0),
				Color.WHITE,
				_confirm_ascend_difficulty,
				true
			)
			_ascension_confirm_button.name = "AscendContinueButton"
			_ascension_confirm_button.add_theme_font_size_override("font_size", 14)

			var stay_btn := _add_button(
				content,
				"CONTINUE ON %s" % str(current_def["name"]),
				Vector2(448.0, 556.0),
				Vector2(292.0, 56.0),
				Color.WHITE,
				_stay_current_difficulty_after_clear,
				false
			)
			stay_btn.name = "StayCurrentDifficultyButton"
			stay_btn.add_theme_font_size_override("font_size", 12)

			var stop_btn := _add_button(
				content,
				"DO NOT CONTINUE (MAIN MENU)",
				Vector2(756.0, 556.0),
				Vector2(316.0, 56.0),
				Color.WHITE,
				_stop_after_difficulty_clear,
				false
			)
			stop_btn.name = "StopAfterClearButton"
			stop_btn.add_theme_font_size_override("font_size", 12)
		else:
			var cont_insane_btn := _add_button(
				content,
				"CONTINUE PLAYING (INSANE)",
				Vector2(96.0, 556.0),
				Vector2(436.0, 56.0),
				Color.WHITE,
				_stay_current_difficulty_after_clear,
				true
			)
			cont_insane_btn.name = "ContinueInsaneButton"
			cont_insane_btn.add_theme_font_size_override("font_size", 14)

			var stop_insane_btn := _add_button(
				content,
				"DO NOT CONTINUE (MAIN MENU)",
				Vector2(564.0, 556.0),
				Vector2(436.0, 56.0),
				Color.WHITE,
				_stop_after_difficulty_clear,
				false
			)
			stop_insane_btn.name = "StopAfterClearButton"
			stop_insane_btn.add_theme_font_size_override("font_size", 13)
	else:
		var sel_name_m := str(DifficultyCatalog.get_difficulty_def(_selected_ascension_difficulty)["name"])
		_ascension_confirm_button = _add_button(
			content,
			"ASCEND PERMANENTLY TO %s" % sel_name_m,
			Vector2(176.0, 556.0),
			Vector2(440.0, 56.0),
			Color.WHITE,
			_confirm_ascend_difficulty,
			true
		)
		_ascension_confirm_button.name = "AscendContinueButton"
		_ascension_confirm_button.add_theme_font_size_override("font_size", 14)

		var cancel_asc_btn := _add_button(
			content,
			"CANCEL",
			Vector2(640.0, 556.0),
			Vector2(280.0, 56.0),
			Color.WHITE,
			_clear_difficulty_ascension_modal,
			false
		)
		cancel_asc_btn.name = "CancelAscendButton"
		cancel_asc_btn.add_theme_font_size_override("font_size", 13)


func _select_ascension_difficulty(target_diff: String) -> void:
	if not DifficultyCatalog.can_ascend(_run_manager.get_difficulty(), target_diff):
		return
	_selected_ascension_difficulty = DifficultyCatalog.normalize_difficulty(target_diff)
	_audio_manager.play_sfx("ui")
	for did in _ascension_cards.keys():
		var card := _ascension_cards[did] as Panel
		if card == null or not is_instance_valid(card):
			continue
		var ddef := DifficultyCatalog.get_difficulty_def(str(did))
		var is_sel := str(did) == _selected_ascension_difficulty
		var st := card.get_theme_stylebox("panel") as StyleBoxFlat
		if st != null:
			st.bg_color = Color(0.085, 0.052, 0.112, 0.98) if is_sel else Color(0.038, 0.026, 0.054, 0.94)
			st.border_color = Color("ffd058") if is_sel else (ddef["accent"] as Color)
			st.set_border_width_all(3 if is_sel else 2)
		var badge := card.get_node_or_null("SelectionBadge") as Label
		if badge != null:
			badge.text = "SELECTED" if is_sel else "HIGHER TIER"
			badge.add_theme_color_override("font_color", Color("ffd058") if is_sel else Color("a898b0"))
	if is_instance_valid(_ascension_confirm_button):
		var sel_name := str(DifficultyCatalog.get_difficulty_def(_selected_ascension_difficulty)["name"])
		_ascension_confirm_button.text = (
			"CONTINUE & ASCEND TO %s" % sel_name
			if _ascension_from_victory
			else "ASCEND PERMANENTLY TO %s" % sel_name
		)


func _confirm_ascend_difficulty() -> void:
	if _selected_ascension_difficulty.is_empty():
		_clear_difficulty_ascension_modal()
		return
	var from_victory := _ascension_from_victory
	if not _run_manager.ascend_difficulty(_selected_ascension_difficulty):
		return
	_audio_manager.play_sfx("upgrade_purchase")
	_clear_difficulty_ascension_modal()
	if from_victory or _current_menu_screen == "workshop":
		_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)
	else:
		show_title_screen()


func _stay_current_difficulty_after_clear() -> void:
	_clear_difficulty_ascension_modal()
	if _current_menu_screen != "workshop":
		_show_workshop(true, _last_reward, _last_echo_recorded)


func _stop_after_difficulty_clear() -> void:
	_clear_difficulty_ascension_modal()
	show_title_screen()


func _clear_difficulty_ascension_modal() -> void:
	_ascension_cards.clear()
	_ascension_confirm_button = null
	_selected_ascension_difficulty = ""
	_ascension_from_victory = false
	if _difficulty_ascension_layer != null and is_instance_valid(_difficulty_ascension_layer):
		_difficulty_ascension_layer.queue_free()
	_difficulty_ascension_layer = null
	_difficulty_ascension_root = null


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

	var full_pause_shade := ColorRect.new()
	full_pause_shade.name = "FullViewportPauseShade"
	full_pause_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_pause_shade.color = Color(0.012, 0.008, 0.018, 0.84)
	full_pause_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_layer.add_child(full_pause_shade)

	_pause_root = Control.new()
	_pause_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_pause_root.size = Vector2(1280.0, 720.0)
	_pause_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_pause_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_layer.add_child(_pause_root)
	_fit_design_canvas(_pause_root)
	_show_pause_menu()


func _show_pause_menu() -> void:
	if _pause_root == null or not is_instance_valid(_pause_root):
		return
	_clear_control_children(_pause_root)
	var panel := _make_panel(_pause_root, Vector2(332, 74), Vector2(616, 572))
	var content := _panel_content(panel)
	var cdef := _run_manager.get_class_definition()
	var ddef := _run_manager.get_difficulty_definition()
	_add_label(content, "RUN PAUSED", Vector2(32, 20), Vector2(536, 48), 36, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "PauseDivider", Vector2(116, 68), Vector2(368, 20))
	_add_label(
		content,
		"%s  ·  %s  ·  %s  ·  FLOOR %02d / 10" % [str(cdef["name"]), str(cdef["weapon_name"]), str(ddef["name"]), _stage.get_current_floor_number() if _stage != null else 1],
		Vector2(20, 92),
		Vector2(560, 22),
		12,
		ddef["secondary"] as Color,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	var resume_btn := _add_button(content, "RESUME RUN  /  ESC", Vector2(68, 126), Vector2(464, 52), Color.WHITE, _toggle_pause, true)
	resume_btn.add_theme_font_size_override("font_size", 15)
	_add_button(content, "SETTINGS", Vector2(68, 188), Vector2(464, 48), Color.WHITE, _show_settings.bind(true), false)
	var leave_btn := _add_button(content, "RETURN TO MAIN MENU", Vector2(68, 246), Vector2(464, 48), Color.WHITE, _show_abandon_confirmation, false)
	leave_btn.add_theme_stylebox_override("normal", _make_gothic_button_style(BTN_SECONDARY_TEX, 12.0, Color(1.0, 0.72, 0.76, 1.0)))
	_add_label(
		content,
		"Leaving ends this attempt and records a defeat.",
		Vector2(42, 300),
		Vector2(516, 22),
		11,
		Color("cfaea0"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_add_color_rect(content, "PauseLoadoutRule", Vector2(68, 330), Vector2(464, 1), Color("462936"))
	_add_label(content, "EQUIPPED SKILLS  (KEYS 1 / 2 / 3)", Vector2(68, 338), Vector2(464, 18), 10, Color("86d6ff"), HORIZONTAL_ALIGNMENT_CENTER)
	var eq := _run_manager.get_equipped_skills()
	var slot_parts: Array[String] = []
	for si in range(ClassSkillCatalog.EQUIP_SLOT_COUNT):
		var sid := eq[si]
		if sid.is_empty():
			slot_parts.append("[%d] %s" % [si + 1, "EMPTY" if _run_manager.is_forge_unlocked() else "LOCKED"])
		else:
			var sdef := ClassSkillCatalog.get_skill_def(sid)
			slot_parts.append("[%d] %s (LV.%d)" % [si + 1, str(sdef.get("name", sid)), _run_manager.get_skill_level(sid)])
	_add_label(content, "   ·   ".join(slot_parts), Vector2(28, 360), Vector2(544, 34), 11, Color("f0e6e0"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_color_rect(content, "PauseControlsRule", Vector2(68, 404), Vector2(464, 1), Color("462936"))
	_add_label(
		content,
		"WASD Move  ·  SPACE Hold/Tap Attack  ·  1 / 2 / 3 Skills\nSHIFT Dash  ·  E Potion / Chest  ·  Click Lock Target",
		Vector2(36, 414),
		Vector2(528, 60),
		11,
		Color("a8949e"),
		HORIZONTAL_ALIGNMENT_CENTER
	)


func _show_pause_settings() -> void:
	if _pause_root == null or not is_instance_valid(_pause_root):
		return
	_clear_control_children(_pause_root)
	var panel := _make_panel(_pause_root, Vector2(352, 102), Vector2(576, 516))
	var content := _panel_content(panel)
	_add_label(content, "SETTINGS", Vector2(48, 22), Vector2(464, 50), 38, Color("f6efe4"), HORIZONTAL_ALIGNMENT_CENTER)
	_add_ornamental_divider(content, "PauseSettingsDivider", Vector2(96, 74), Vector2(368, 22))
	_build_audio_settings(content, 114.0)
	_display_mode_button = _add_button(
		content,
		"",
		Vector2(56, 336),
		Vector2(448, 48),
		Color.WHITE,
		_toggle_fullscreen_mode,
		false
	)
	_display_mode_button.name = "DisplayModeToggle"
	_display_mode_button.add_theme_font_size_override("font_size", 13)
	_update_display_mode_button_text()
	_add_button(content, "BACK TO PAUSE MENU", Vector2(56, 404), Vector2(448, 54), Color.WHITE, _leave_pause_settings, true)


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
		"Leaving ends the attempt as a defeat.\nYou get %d scrap and record this survivor as an echo." % PersistentRunManager.DEATH_REWARD,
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
	if _gacha_reveal_root != null and is_instance_valid(_gacha_reveal_root):
		_fit_design_canvas(_gacha_reveal_root)
	if _guided_tutorial_root != null and is_instance_valid(_guided_tutorial_root):
		_fit_design_canvas(_guided_tutorial_root)
	if _class_picker_layer != null and is_instance_valid(_class_picker_layer):
		var picker_root := _class_picker_layer.get_node_or_null("ClassPickerRoot") as Control
		if picker_root != null:
			_fit_design_canvas(picker_root)
	if _difficulty_ascension_root != null and is_instance_valid(_difficulty_ascension_root):
		_fit_design_canvas(_difficulty_ascension_root)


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


# ==============================================================================
# INTERACTIVE GUIDED TUTORIALS (Skills & Equipment + First Previous Self Revival)
# ==============================================================================
const FORGE_TUTORIAL_STEPS := [
	{
		"screen": "workshop",
		"target": "",
		"show_art": true,
		"title": "THE SANCTUM AWAKENS",
		"description": "Your first defeat shattered the seal on the Sanctum. Permanent Stat & Weapon Upgrades, the Soul Gacha Altar, and your 3-Slot Skill Loadout are now permanently unlocked for this survivor!",
	},
	{
		"screen": "workshop",
		"target": "UpgradeCard",
		"show_art": false,
		"title": "EQUIPMENT & PERMANENT STATS",
		"description": "Spend Scrap earned from enemies, floor clears, and runs to permanently boost VITALS, POWER, MOBILITY, and your CLASS WEAPON. Upgrading your Class Weapon amplifies both basic attacks and all class skills!",
	},
	{
		"screen": "gacha",
		"target": "GachaShowcasePanel",
		"show_art": false,
		"title": "SOUL GACHA ALTAR",
		"description": "Offer Souls (100% drop on your first kill, 40% from mobs, 2 from mini-bosses) to summon from your class's 12 unique skills across Common, Rare, Epic, and Legendary tiers. 1x Summon costs 5 Souls; 10x Summon costs 50 Souls and guarantees a Rare+ skill!",
	},
	{
		"screen": "skills",
		"target": "SkillGrimoireBox",
		"show_art": false,
		"title": "SKILL GRIMOIRE",
		"description": "Every unlocked class skill lives here. Click any card to inspect its damage multiplier, cooldown, and effect — click EQUIP or double-click an unlocked card to bind it, or use AUTO-EQUIP BEST.",
	},
	{
		"screen": "skills",
		"target": "LoadoutColumnBox",
		"show_art": false,
		"title": "ACTIVE 3-SLOT LOADOUT",
		"description": "Select Slot [1], [2], or [3] to bind up to three active skills for your next run. Cast them in battle with keys 1, 2, and 3 (or tap the HUD skill bar). Newly summoned skills auto-equip into open slots!",
	},
	{
		"screen": "skills",
		"target": "SkillInspectorPanel",
		"show_art": false,
		"title": "SKILL SHARDS & RANKING UP",
		"description": "Duplicate pulls convert into Skill Shards. Spend Shards in the Inspector to upgrade unlocked skills up to LV. 5 — each rank grants +12% skill damage and -5% cooldown. Replay this guide anytime via ? GUIDE!",
	},
]

const ECHO_REVIVAL_TUTORIAL_STEPS := [
	{
		"target": "echo",
		"show_art": true,
		"title": "WHY IT SPAWNED — YOUR PREVIOUS SELF",
		"description": "You fell in this exact room on a previous run! The dungeon binds every defeated survivor to their death site, reviving your past body from its grave as a hostile Echo carrying the exact stats, weapon, and skills you had when you died.",
	},
	{
		"target": "echo",
		"show_art": false,
		"title": "CONFRONT & SURPASS YOUR PAST",
		"description": "Every future death leaves another Echo where you fell. Slaying a Previous Self rewards 3× Gold Scrap and a guaranteed Soul for the Gacha Altar. Watch its attacks, dash through danger, and prove you've grown stronger!",
	},
]


func _start_forge_tutorial(return_screen: String = "workshop") -> void:
	if not _run_manager.is_forge_unlocked():
		return
	_close_guided_tutorial(false)
	_guided_tutorial_kind = "forge"
	_guided_tutorial_step = 0
	_guided_tutorial_return_screen = return_screen
	_audio_manager.play_sfx("ui")
	_render_guided_tutorial_step()


func _on_echo_revival_observed(
	echo_node: FacilityEnemy,
	grave_node: Node2D,
	record: Dictionary
) -> void:
	if (
		_tutorial_demo_active
		or _run_manager.echo_revival_tutorial_completed
		or not _guided_tutorial_kind.is_empty()
		or _stage == null
		or _is_paused
	):
		return
	if not is_instance_valid(echo_node) or not is_instance_valid(grave_node):
		return
	_guided_echo_node = echo_node
	_guided_grave_node = grave_node
	_guided_echo_record = record.duplicate(true)
	_guided_tutorial_kind = "echo_revival"
	_guided_tutorial_step = 0
	get_tree().paused = true
	_audio_manager.set_gameplay_paused(true)
	_audio_manager.play_sfx("echo")
	_render_guided_tutorial_step()


func _get_guided_tutorial_steps() -> Array:
	if _guided_tutorial_kind == "forge":
		return FORGE_TUTORIAL_STEPS
	if _guided_tutorial_kind == "echo_revival":
		return ECHO_REVIVAL_TUTORIAL_STEPS
	return []


func _advance_guided_tutorial() -> void:
	var steps := _get_guided_tutorial_steps()
	if steps.is_empty():
		_close_guided_tutorial(true)
		return
	if _guided_tutorial_step >= steps.size() - 1:
		_audio_manager.play_sfx("ui")
		_close_guided_tutorial(true)
		return
	_guided_tutorial_step += 1
	_audio_manager.play_sfx("ui")
	_render_guided_tutorial_step()


func _prev_guided_tutorial() -> void:
	if _guided_tutorial_step <= 0:
		return
	_guided_tutorial_step -= 1
	_audio_manager.play_sfx("ui")
	_render_guided_tutorial_step()


func _close_guided_tutorial(completed_or_skipped: bool) -> void:
	var prev_kind := _guided_tutorial_kind
	var return_screen := _guided_tutorial_return_screen
	_guided_tutorial_kind = ""
	_guided_tutorial_step = 0
	_guided_echo_node = null
	_guided_grave_node = null
	_guided_echo_record.clear()
	if _guided_tutorial_layer != null and is_instance_valid(_guided_tutorial_layer):
		_guided_tutorial_layer.queue_free()
	_guided_tutorial_layer = null
	_guided_tutorial_root = null
	if prev_kind.is_empty():
		return
	if prev_kind == "forge":
		if completed_or_skipped:
			_run_manager.mark_forge_tutorial_completed()
			match return_screen:
				"skills":
					if _current_menu_screen != "skills":
						_show_skills_window(_subwindow_return)
				"gacha":
					if _current_menu_screen != "gacha":
						_show_gacha_window(_subwindow_return)
				_:
					if _current_menu_screen != "workshop":
						_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)
	elif prev_kind == "echo_revival":
		if completed_or_skipped:
			_run_manager.mark_echo_revival_tutorial_completed()
		if _stage != null and not _is_paused:
			get_tree().paused = false
			_resume_run_audio()
			_stage.grant_post_tutorial_grace(0.55)


func _ensure_guided_tutorial_overlay() -> void:
	if _guided_tutorial_layer != null and is_instance_valid(_guided_tutorial_layer):
		_clear_control_children(_guided_tutorial_root)
		return
	_guided_tutorial_layer = CanvasLayer.new()
	_guided_tutorial_layer.name = "GuidedTutorialLayer"
	_guided_tutorial_layer.layer = 28
	_guided_tutorial_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_guided_tutorial_layer)

	var full_scrim := ColorRect.new()
	full_scrim.name = "FullViewportGuidedScrim"
	full_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	full_scrim.color = Color(0.008, 0.006, 0.016, 0.66)
	full_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_guided_tutorial_layer.add_child(full_scrim)

	_guided_tutorial_root = Control.new()
	_guided_tutorial_root.name = "GuidedTutorialRoot"
	_guided_tutorial_root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_guided_tutorial_root.size = Vector2(1280.0, 720.0)
	_guided_tutorial_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_guided_tutorial_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_guided_tutorial_layer.add_child(_guided_tutorial_root)
	_fit_design_canvas(_guided_tutorial_root)


func _render_guided_tutorial_step() -> void:
	var steps := _get_guided_tutorial_steps()
	if steps.is_empty() or _guided_tutorial_step < 0 or _guided_tutorial_step >= steps.size():
		_close_guided_tutorial(true)
		return
	var step: Dictionary = steps[_guided_tutorial_step] as Dictionary
	var is_echo := _guided_tutorial_kind == "echo_revival"
	var accent := Color("b874ff") if is_echo else Color("ffd058")
	var accent_secondary := Color("ff5c78") if is_echo else Color("86dcff")

	# For the Forge/Skills/Equipment tutorial, switch live to the step's backing screen
	if _guided_tutorial_kind == "forge":
		var target_screen := str(step.get("screen", "workshop"))
		if target_screen == "workshop" and _current_menu_screen != "workshop":
			_show_workshop(_is_between_runs, _last_reward, _last_echo_recorded)
		elif target_screen == "gacha" and _current_menu_screen != "gacha":
			_show_gacha_window("workshop" if _is_between_runs else _subwindow_return)
		elif target_screen == "skills" and _current_menu_screen != "skills":
			_show_skills_window("workshop" if _is_between_runs else _subwindow_return)

	_ensure_guided_tutorial_overlay()

	var full_scrim := _guided_tutorial_layer.get_node_or_null("FullViewportGuidedScrim") as ColorRect
	if full_scrim != null:
		full_scrim.color = Color(0.008, 0.006, 0.016, 0.70 if not is_echo else 0.62)

	var scrim := ColorRect.new()
	scrim.name = "GuidedScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.0, 0.0, 0.0, 0.0)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_guided_tutorial_root.add_child(scrim)

	# Compute spotlight focus rect (either a live UI Control or the reviving Echo world node)
	var has_focus := false
	var focus_rect := Rect2()
	var target_name := str(step.get("target", ""))
	if target_name == "echo":
		var focus_node: Node2D = _guided_grave_node if is_instance_valid(_guided_grave_node) else _guided_echo_node
		if is_instance_valid(focus_node):
			focus_rect = _world_node_focus_rect(focus_node, Vector2(156.0, 176.0))
			has_focus = true
	elif not target_name.is_empty() and _screen_root != null and is_instance_valid(_screen_root):
		var target_ctrl := _screen_root.find_child(target_name, true, false) as Control
		if target_ctrl != null:
			focus_rect = _control_rect_in_root(target_ctrl, _screen_root).grow(6.0)
			has_focus = true

	if has_focus:
		focus_rect.position = focus_rect.position.clamp(
			Vector2(10.0, 10.0),
			Vector2(maxf(10.0, 1270.0 - focus_rect.size.x), maxf(10.0, 710.0 - focus_rect.size.y))
		)
		var focus_frame := Panel.new()
		focus_frame.name = "GuidedFocusFrame"
		focus_frame.position = focus_rect.position
		focus_frame.size = focus_rect.size
		focus_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_frame.z_index = 2
		var f_style := StyleBoxFlat.new()
		f_style.bg_color = Color(accent.r, accent.g, accent.b, 0.11)
		f_style.border_color = accent
		f_style.set_border_width_all(3)
		f_style.set_corner_radius_all(5)
		focus_frame.add_theme_stylebox_override("panel", f_style)
		_guided_tutorial_root.add_child(focus_frame)

		var pulse := focus_frame.create_tween()
		pulse.set_loops()
		pulse.tween_property(focus_frame, "modulate:a", 0.58, 0.65).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(focus_frame, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_SINE)

	var show_art := bool(step.get("show_art", false))
	var card_w := 560.0 if show_art else 492.0
	var card_h := 468.0 if show_art else (306.0 if is_echo else 284.0)
	var card_pos := Vector2((1280.0 - card_w) * 0.5, (720.0 - card_h) * 0.5)
	if has_focus:
		var fc := focus_rect.get_center()
		# Place card on whichever side has more open room so it never obscures the spotlight!
		var space_left := focus_rect.position.x - 24.0
		var space_right := 1256.0 - focus_rect.end.x
		var space_bottom := 700.0 - focus_rect.end.y
		var space_top := focus_rect.position.y - 20.0
		if space_right >= card_w + 16.0:
			card_pos = Vector2(minf(1256.0 - card_w, focus_rect.end.x + 28.0), clampf(fc.y - card_h * 0.5, 28.0, 692.0 - card_h))
		elif space_left >= card_w + 16.0:
			card_pos = Vector2(maxf(24.0, focus_rect.position.x - card_w - 28.0), clampf(fc.y - card_h * 0.5, 28.0, 692.0 - card_h))
		elif space_bottom >= card_h + 16.0:
			card_pos = Vector2(clampf(fc.x - card_w * 0.5, 24.0, 1256.0 - card_w), minf(696.0 - card_h, focus_rect.end.y + 22.0))
		elif space_top >= card_h + 16.0:
			card_pos = Vector2(clampf(fc.x - card_w * 0.5, 24.0, 1256.0 - card_w), maxf(24.0, focus_rect.position.y - card_h - 22.0))
		else:
			var cx := 34.0 if fc.x >= 640.0 else (1246.0 - card_w)
			var cy := 34.0 if fc.y >= 360.0 else (686.0 - card_h)
			card_pos = Vector2(cx, cy)

	if has_focus:
		var card_rect := Rect2(card_pos, Vector2(card_w, card_h))
		var focus_center := focus_rect.get_center()
		var line_start := Vector2(
			clampf(focus_center.x, card_rect.position.x, card_rect.end.x),
			clampf(focus_center.y, card_rect.position.y, card_rect.end.y)
		)
		var target_edge := Vector2(
			clampf(line_start.x, focus_rect.position.x, focus_rect.end.x),
			clampf(line_start.y, focus_rect.position.y, focus_rect.end.y)
		)
		var dir := (target_edge - line_start).normalized()
		if dir.is_zero_approx():
			dir = Vector2.UP
		var ptr_line := Line2D.new()
		ptr_line.name = "GuidedPointerLine"
		ptr_line.z_index = 3
		ptr_line.width = 4.0
		ptr_line.default_color = accent
		ptr_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		ptr_line.end_cap_mode = Line2D.LINE_CAP_ROUND
		ptr_line.points = PackedVector2Array([line_start, target_edge])
		_guided_tutorial_root.add_child(ptr_line)

		var ptr_head := Polygon2D.new()
		ptr_head.name = "GuidedPointerHead"
		ptr_head.z_index = 4
		ptr_head.color = accent
		ptr_head.polygon = PackedVector2Array([Vector2(0, 0), Vector2(22, -11), Vector2(22, 11)])
		ptr_head.position = target_edge
		ptr_head.rotation = dir.angle() + PI
		_guided_tutorial_root.add_child(ptr_head)

	var card := _make_panel(_guided_tutorial_root, card_pos, Vector2(card_w, card_h))
	card.name = "GuidedTutorialCard"
	card.z_index = 5
	var content := _panel_content(card)
	var inner_w := card_w - 52.0

	var kicker := "ECHO AWAKENING  ·  PREVIOUS SELF" if is_echo else "SANCTUM GUIDE  ·  SKILLS & EQUIPMENT"
	_add_label(content, kicker, Vector2(18, 12), Vector2(inner_w - 86.0, 20), 11, accent_secondary)
	_add_label(
		content,
		"%02d / %02d" % [_guided_tutorial_step + 1, steps.size()],
		Vector2(inner_w - 64.0, 10),
		Vector2(82.0, 22),
		13,
		accent,
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	# Progress pips
	var pip_gap := 6.0
	var pip_w := (inner_w - pip_gap * float(maxi(0, steps.size() - 1))) / float(maxi(1, steps.size()))
	for pi in range(steps.size()):
		var p_col := accent if pi == _guided_tutorial_step else (accent.darkened(0.45) if pi < _guided_tutorial_step else Color("2b1d2c"))
		_add_color_rect(content, "GuidedPip%d" % pi, Vector2(18.0 + float(pi) * (pip_w + pip_gap), 36.0), Vector2(pip_w, 5.0), p_col)

	var cursor_y := 52.0
	if show_art:
		var art_frame := Panel.new()
		art_frame.position = Vector2(18.0, cursor_y)
		art_frame.size = Vector2(inner_w, 186.0)
		art_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var af_st := StyleBoxFlat.new()
		af_st.bg_color = Color("110a16")
		af_st.border_color = accent
		af_st.set_border_width_all(2)
		af_st.set_corner_radius_all(4)
		art_frame.add_theme_stylebox_override("panel", af_st)
		content.add_child(art_frame)

		var art := TextureRect.new()
		art.name = "GuidedIllustration"
		art.position = Vector2(2.0, 2.0)
		art.size = Vector2(inner_w - 4.0, 182.0)
		art.texture = TUTORIAL_ECHO_ART if is_echo else TUTORIAL_FORGE_ART
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_frame.add_child(art)
		cursor_y += 196.0

	var title_lbl := _add_label(content, str(step["title"]), Vector2(18, cursor_y), Vector2(inner_w, 28), 18, Color("faf2ea"))
	title_lbl.name = "GuidedTitle"
	cursor_y += 30.0

	if is_echo and not _guided_echo_record.is_empty():
		var e_label := str(_guided_echo_record.get("label", "ECHO-01"))
		var e_class := str(_guided_echo_record.get("player_class", "swordsman")).to_upper()
		var e_hp := int(_guided_echo_record.get("max_health", 75))
		var e_atk := int(_guided_echo_record.get("attack_damage", 8))
		var stat_bar := Panel.new()
		stat_bar.position = Vector2(18.0, cursor_y)
		stat_bar.size = Vector2(inner_w, 26.0)
		stat_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb_st := StyleBoxFlat.new()
		sb_st.bg_color = Color(0.11, 0.05, 0.16, 0.92)
		sb_st.border_color = Color("864cb8")
		sb_st.set_border_width_all(1)
		sb_st.set_corner_radius_all(3)
		stat_bar.add_theme_stylebox_override("panel", sb_st)
		content.add_child(stat_bar)
		_add_label(
			stat_bar,
			"ECHO RECORD:  %s   ·   %s   ·   %d HP   ·   %d ATK" % [e_label, e_class, e_hp, e_atk],
			Vector2(8, 2),
			Vector2(inner_w - 16.0, 22),
			10,
			Color("e8c4ff"),
			HORIZONTAL_ALIGNMENT_CENTER
		)
		cursor_y += 34.0

	var desc_h := maxf(84.0, (card_h - 74.0) - cursor_y)
	var desc_lbl := _add_label(content, str(step["description"]), Vector2(18, cursor_y), Vector2(inner_w, desc_h), 13, Color("dcd2da"))
	desc_lbl.name = "GuidedDescription"
	desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var btn_y := card_h - 66.0
	var is_last := _guided_tutorial_step >= steps.size() - 1
	if _guided_tutorial_step > 0:
		var prev_btn := _add_button(content, "‹ BACK", Vector2(18, btn_y), Vector2(114, 42), Color.WHITE, _prev_guided_tutorial, false)
		prev_btn.name = "GuidedPrevButton"
		prev_btn.add_theme_font_size_override("font_size", 12)
	if not is_echo and not is_last:
		var skip_x := 142.0 if _guided_tutorial_step > 0 else 18.0
		var skip_btn := _add_button(content, "SKIP GUIDE", Vector2(skip_x, btn_y), Vector2(126, 42), Color.WHITE, _close_guided_tutorial.bind(true), false)
		skip_btn.name = "GuidedSkipButton"
		skip_btn.add_theme_font_size_override("font_size", 11)

	var next_text := ("FACE YOUR ECHO" if is_echo else "GOT IT!") if is_last else "NEXT ›"
	var next_w := 178.0 if is_last else 156.0
	var next_btn := _add_button(content, next_text, Vector2(18.0 + inner_w - next_w, btn_y), Vector2(next_w, 42), Color.WHITE, _advance_guided_tutorial, true)
	next_btn.name = "GuidedNextButton"
	next_btn.add_theme_font_size_override("font_size", 13)


func _control_rect_in_root(control: Control, root_ctrl: Control) -> Rect2:
	var pos := Vector2.ZERO
	var cur: Node = control
	while cur != null and cur != root_ctrl and cur is Control:
		pos += (cur as Control).position
		cur = cur.get_parent()
	return Rect2(pos, control.size)
