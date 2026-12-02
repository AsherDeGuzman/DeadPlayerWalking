extends CanvasLayer

const HUD_VITALS_MEDALLION := preload("res://ASSETS/UI ASSETS/HUD/Hud Vitals Medallion.png")
const HUD_HEALTH_FRAME := preload("res://ASSETS/UI ASSETS/HUD/Hud Health Frame 9Slice.png")
const HUD_INFO_PILL := preload("res://ASSETS/UI ASSETS/HUD/Hud Info Pill 9Slice.png")
const HUD_SCRAP_EMBLEM := preload("res://ASSETS/UI ASSETS/HUD/Hud Scrap Emblem.png")
const HUD_SOUL_EMBLEM := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Soul Currency/Soul — HUD Emblem.png")
const HUD_PAUSE_BUTTON := preload("res://ASSETS/UI ASSETS/HUD/Hud Pause Button.png")
const HUD_EXIT_ARROW := preload("res://ASSETS/UI ASSETS/HUD/Hud Exit Arrow.png")
const HUD_SHIELD_STAMINA_ICON := preload("res://ASSETS/UI ASSETS/HUD/Hud Shield Stamina Icon.png")
const FORGE_LOCK_ICON := preload("res://ASSETS/UI ASSETS/Menus/Icon — Forge Lock.png")
const WEAPON_ICON_ATLAS := preload("res://ASSETS/WEAPON ASSETS/Asset 16 — Weapon inventory icons.png")
const SKILL_ICON_ATLAS := preload("res://ASSETS/SKILL ASSETS/SKILL ICONS.jpg")
const WEAPON_ICON_REGIONS := {
	&"dungeon_edge": Rect2(0.0, 0.0, 887.0, 887.0),
	&"warden_crossbow": Rect2(887.0, 0.0, 887.0, 887.0),
}
const SKILL_SLOT_ACCENTS := {
	&"dungeon_edge": Color("ff4c64"),
	&"warden_crossbow": Color("72f0cb"),
}

signal attack_pressed
signal weapon_switch_pressed
signal dodge_pressed
signal interact_pressed
signal pause_pressed
signal skill_pressed(skill_index: int)

var _health_label: Label
var _points_label: Label
var _souls_label: Label
var _floor_number_label: Label
var _floor_name_label: Label
var _room_number_label: Label
var _zone_status_label: Label
var _weapon_label: Label
var _weapon_swap_hint: Label
var _weapon_icon: TextureRect
var _vitals_medallion: TextureRect
var _health_frame: NinePatchRect
var _weapon_pill: NinePatchRect
var _zone_pill: NinePatchRect
var _scrap_pill: NinePatchRect
var _scrap_emblem: TextureRect
var _soul_pill: NinePatchRect
var _soul_emblem: TextureRect
var _pause_icon: TextureRect
var _skill_bar: Control
var _skill_bar_frame: Panel
var _skill_slots: Array[ColorRect] = []
var _skill_icons: Array[TextureRect] = []
var _skill_cooldown_overlays: Array[ColorRect] = []
var _skill_outline_indicators: Array[SkillOutlineIndicator] = []
var _skill_cooldown_labels: Array[Label] = []
var _skill_key_labels: Array[Label] = []
var _skill_key_badges: Array[Panel] = []
var _skill_name_labels: Array[Label] = []
var _skill_ready_flashes: Array[ColorRect] = []
var _skill_buttons: Array[Button] = []
var _active_weapon_id: StringName = &"swordsman_blade"
var _player_class: String = "swordsman"
var _equipped_skills: Array[String] = ["", "", ""]
var _slot_cooldowns: Array[float] = [0.0, 0.0, 0.0]
var _slot_max_cooldowns: Array[float] = [1.0, 1.0, 1.0]
var _skill_cooldowns_by_weapon: Dictionary = {
	&"dungeon_edge": [0.0, 0.0, 0.0],
	&"warden_crossbow": [0.0, 0.0, 0.0],
}
var _skill_max_cooldowns_by_weapon: Dictionary = {
	&"dungeon_edge": [3.2, 7.0, 10.0],
	&"warden_crossbow": [3.4, 7.0, 12.0],
}
var _skill_unlock_levels: Dictionary = {}
var _touch_controls: TouchControls
var _screen: Control
var _boss_panel: Control
var _boss_chip_fill: ColorRect
var _boss_fill: ColorRect
var _boss_label: Label
var _boss_accent_rule: ColorRect
var _boss_ticks: Array[ColorRect] = []
var _hud_root: Control
var _pause_button: Button
var _health_track: Polygon2D
var _health_chip_segments: Array[ColorRect] = []
var _health_segments: Array[ColorRect] = []
var _health_segment_width := 0.0
var _boss_track: ColorRect
var _health_ratio := 1.0
var _health_chip_ratio := 1.0
var _previous_health := -1
var _previous_points := -1
var _previous_souls := -1
var _boss_health_ratio := 1.0
var _boss_chip_ratio := 1.0
var _zone_status_seconds_remaining := 0.0
var _toast_panel: PanelContainer
var _toast_tween: Tween
var _vignette_edges: Array[ColorRect] = []
var _damage_flash_alpha := 0.0
var _heal_flash_alpha := 0.0
var _low_health_pulse_time := 0.0
var _low_health_active := false
var _forge_unlocked := true
var _enemy_counter_pill: Panel
var _enemy_counter_label: Label
var _difficulty_pill: Panel
var _difficulty_crest: TextureRect
var _difficulty_label: Label
var _difficulty_id: String = DifficultyCatalog.DEFAULT_DIFFICULTY
var _combat_status_label: Label
var _guard_panel: Panel
var _guard_icon: TextureRect
var _guard_track: ColorRect
var _guard_fill: ColorRect
var _guard_label: Label
var _guard_ratio := 1.0
var _guard_is_blocking := false
var _guard_is_broken := false
var _guidance_root: Control
var _guidance_arrow: TextureRect
var _guidance_label: Label
var _guidance_pulse_time := 0.0
var _skill_lock_icons: Array[TextureRect] = []
var _skill_cost_labels: Array[Label] = []
var _resource_panel: Panel
var _resource_track: ColorRect
var _resource_fill: ColorRect
var _resource_sheen: ColorRect
var _resource_name_label: Label
var _resource_value_label: Label
var _resource_current := 100.0
var _resource_max := 100.0
var _resource_name := "STAMINA"
var _resource_color := Color("ff9e38")
var _resource_flash_alpha := 0.0
var _resource_error_flash := 0.0
var _cast_panel: Panel
var _cast_track: ColorRect
var _cast_fill: ColorRect
var _cast_label: Label
var _cast_phase: StringName = &""
var _cast_remaining := 0.0
var _cast_duration := 0.0
var _cast_skill_id := ""

@onready var _floor_transition := $UI/Screen/FloorTransition as FloorCutsceneController


func _ready() -> void:
	layer = 2
	_screen = $UI/Screen as Control
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floor_transition.visible = false

	_build_screen_vignette()

	_hud_root = Control.new()
	_hud_root.position = Vector2.ZERO
	_hud_root.size = Vector2(1280, 720)
	_hud_root.name = "HudRoot"
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_hud_root)

	_build_top_left_vitals_overlay()
	_build_top_right_status_overlay()
	_build_toast_banner()
	_build_boss_health_panel()
	_build_guidance_indicator()

	_touch_controls = TouchControls.new()
	_touch_controls.name = "TouchControls"
	_screen.add_child(_touch_controls)
	_touch_controls.attack_pressed.connect(func() -> void: attack_pressed.emit())
	_touch_controls.dodge_pressed.connect(func() -> void: dodge_pressed.emit())
	_touch_controls.interact_pressed.connect(func() -> void: interact_pressed.emit())

	_build_skill_bar()

	get_viewport().size_changed.connect(_apply_responsive_layout)
	_apply_responsive_layout()


func _build_top_left_vitals_overlay() -> void:
	_health_frame = _create_nine_patch("HealthFrame", HUD_HEALTH_FRAME, 20, 12, 20, 12)
	_hud_root.add_child(_health_frame)

	_health_track = Polygon2D.new()
	_health_track.name = "HealthTrack"
	_health_track.color = Color("220b12")
	_hud_root.add_child(_health_track)

	for segment_index in range(10):
		var chip := ColorRect.new()
		chip.name = "HealthChip%02d" % segment_index
		chip.color = Color("ffddb3")
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hud_root.add_child(chip)
		_health_chip_segments.append(chip)

		var segment := ColorRect.new()
		segment.name = "HealthSegment%02d" % segment_index
		segment.color = Color("ed3e53")
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hud_root.add_child(segment)
		_health_segments.append(segment)

	_vitals_medallion = TextureRect.new()
	_vitals_medallion.name = "VitalsMedallion"
	_vitals_medallion.texture = HUD_VITALS_MEDALLION
	_vitals_medallion.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vitals_medallion.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vitals_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_vitals_medallion)

	_health_label = _create_hud_value("HealthValue", "100 / 100", 15, Color("f3edf0"))
	_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_health_label, Color(0.0, 0.0, 0.0, 0.92), 1)
	_hud_root.add_child(_health_label)

	_resource_panel = Panel.new()
	_resource_panel.name = "ClassResourcePanel"
	_resource_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var res_style := StyleBoxFlat.new()
	res_style.bg_color = Color(0.055, 0.036, 0.062, 0.92)
	res_style.border_color = Color("ff9e38")
	res_style.set_border_width_all(1)
	res_style.set_corner_radius_all(4)
	_resource_panel.add_theme_stylebox_override("panel", res_style)
	_hud_root.add_child(_resource_panel)

	_resource_track = ColorRect.new()
	_resource_track.name = "ResourceTrack"
	_resource_track.color = Color("2a1a10")
	_resource_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_panel.add_child(_resource_track)

	_resource_fill = ColorRect.new()
	_resource_fill.name = "ResourceFill"
	_resource_fill.color = Color("ff9e38")
	_resource_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_panel.add_child(_resource_fill)

	_resource_sheen = ColorRect.new()
	_resource_sheen.name = "ResourceSheen"
	_resource_sheen.color = Color(1.0, 1.0, 1.0, 0.24)
	_resource_sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_panel.add_child(_resource_sheen)

	_resource_name_label = _create_hud_value("ResourceNameLabel", "STAMINA", 9, Color("ffe8c2"))
	_resource_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_resource_name_label, Color(0.0, 0.0, 0.0, 0.94), 1)
	_resource_panel.add_child(_resource_name_label)

	_resource_value_label = _create_hud_value("ResourceValueLabel", "100 / 100", 9, Color("fff7e8"))
	_resource_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_resource_value_label, Color(0.0, 0.0, 0.0, 0.94), 1)
	_resource_panel.add_child(_resource_value_label)

	_combat_status_label = _create_hud_value("CombatStatusValue", "", 11, Color("8ce8ff"))
	_combat_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_combat_status_label, Color(0.0, 0.0, 0.0, 0.92), 1)
	_combat_status_label.visible = false
	_hud_root.add_child(_combat_status_label)

	_weapon_pill = _create_nine_patch("WeaponPill", HUD_INFO_PILL, 18, 14, 18, 14)
	_weapon_pill.modulate = Color(1.0, 1.0, 1.0, 0.92)
	_hud_root.add_child(_weapon_pill)

	_weapon_icon = TextureRect.new()
	_weapon_icon.name = "WeaponIcon"
	_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weapon_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_weapon_pill.add_child(_weapon_icon)

	_weapon_label = _create_hud_value("WeaponName", "DUNGEON EDGE", 12, Color("f1e4e8"))
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_weapon_label, Color(0.0, 0.0, 0.0, 0.88), 1)
	_weapon_pill.add_child(_weapon_label)

	_weapon_swap_hint = _create_hud_value("WeaponSwapHint", "SWORDSMAN", 10, Color("e6c8a8"))
	_weapon_swap_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_weapon_swap_hint, Color(0.0, 0.0, 0.0, 0.85), 1)
	_weapon_pill.add_child(_weapon_swap_hint)

	_difficulty_pill = Panel.new()
	_difficulty_pill.name = "DifficultyPill"
	_difficulty_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var diff_style := StyleBoxFlat.new()
	diff_style.bg_color = Color(0.055, 0.032, 0.055, 0.88)
	diff_style.border_color = Color("f0b844")
	diff_style.set_border_width_all(1)
	diff_style.set_corner_radius_all(4)
	_difficulty_pill.add_theme_stylebox_override("panel", diff_style)
	_hud_root.add_child(_difficulty_pill)

	_difficulty_crest = TextureRect.new()
	_difficulty_crest.name = "DifficultyCrest"
	_difficulty_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_difficulty_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_difficulty_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_difficulty_pill.add_child(_difficulty_crest)

	_difficulty_label = _create_hud_value("DifficultyValue", "MEDIUM", 11, Color("fff0ba"))
	_difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_difficulty_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_difficulty_pill.add_child(_difficulty_label)
	set_difficulty(_difficulty_id)

	_guard_panel = Panel.new()
	_guard_panel.name = "TankGuardPanel"
	_guard_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guard_panel.visible = false
	var guard_style := StyleBoxFlat.new()
	guard_style.bg_color = Color(0.07, 0.055, 0.065, 0.90)
	guard_style.border_color = Color("d8a440")
	guard_style.set_border_width_all(1)
	guard_style.set_corner_radius_all(6)
	_guard_panel.add_theme_stylebox_override("panel", guard_style)
	_hud_root.add_child(_guard_panel)

	_guard_icon = TextureRect.new()
	_guard_icon.name = "GuardIcon"
	_guard_icon.texture = HUD_SHIELD_STAMINA_ICON
	_guard_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_guard_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_guard_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guard_panel.add_child(_guard_icon)

	_guard_track = ColorRect.new()
	_guard_track.name = "GuardTrack"
	_guard_track.color = Color(0.14, 0.11, 0.12, 0.94)
	_guard_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guard_panel.add_child(_guard_track)

	_guard_fill = ColorRect.new()
	_guard_fill.name = "GuardFill"
	_guard_fill.color = Color("f2bc46")
	_guard_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guard_panel.add_child(_guard_fill)

	_guard_label = _create_hud_value("GuardLabel", "GUARD 100%", 9, Color("fff0c2"))
	_guard_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_guard_label, Color(0.0, 0.0, 0.0, 0.92), 1)
	_guard_panel.add_child(_guard_label)


func _build_top_right_status_overlay() -> void:
	_zone_pill = _create_nine_patch("ZonePill", HUD_INFO_PILL, 18, 14, 18, 14)
	_zone_pill.modulate = Color(1.0, 1.0, 1.0, 0.92)
	_hud_root.add_child(_zone_pill)

	_floor_number_label = _create_hud_value("FloorNumber", "F01", 15, Color("ff5c6e"))
	_floor_number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_floor_number_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_zone_pill.add_child(_floor_number_label)

	_floor_name_label = _create_hud_value("FloorName", "UPPER DUNGEON", 12, Color("f2eaf0"))
	_floor_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_label_shadow(_floor_name_label, Color(0.0, 0.0, 0.0, 0.88), 1)
	_zone_pill.add_child(_floor_name_label)

	_room_number_label = _create_hud_value("RoomNumber", "01/02", 12, Color("d2c6cf"))
	_room_number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_room_number_label, Color(0.0, 0.0, 0.0, 0.88), 1)
	_zone_pill.add_child(_room_number_label)

	_enemy_counter_pill = Panel.new()
	_enemy_counter_pill.name = "EnemyCounterPill"
	_enemy_counter_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ec_style := StyleBoxFlat.new()
	ec_style.bg_color = Color(0.06, 0.032, 0.052, 0.86)
	ec_style.border_color = Color("7a3548")
	ec_style.set_border_width_all(1)
	ec_style.set_corner_radius_all(3)
	_enemy_counter_pill.add_theme_stylebox_override("panel", ec_style)
	_hud_root.add_child(_enemy_counter_pill)

	_enemy_counter_label = _create_hud_value("EnemyCounterValue", "", 11, Color("ffd2a0"))
	_enemy_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_label_shadow(_enemy_counter_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_enemy_counter_pill.add_child(_enemy_counter_label)
	_enemy_counter_pill.visible = false

	_scrap_pill = _create_nine_patch("ScrapPill", HUD_INFO_PILL, 18, 14, 18, 14)
	_scrap_pill.modulate = Color(1.0, 1.0, 1.0, 0.92)
	_hud_root.add_child(_scrap_pill)

	_scrap_emblem = TextureRect.new()
	_scrap_emblem.name = "ScrapEmblem"
	_scrap_emblem.texture = HUD_SCRAP_EMBLEM
	_scrap_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scrap_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_scrap_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scrap_pill.add_child(_scrap_emblem)

	_points_label = _create_hud_value("ScrapValue", "0", 20, Color("ffd28d"))
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_points_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_scrap_pill.add_child(_points_label)

	_soul_pill = _create_nine_patch("SoulPill", HUD_INFO_PILL, 18, 14, 18, 14)
	_soul_pill.modulate = Color(0.86, 0.94, 1.0, 0.92)
	_hud_root.add_child(_soul_pill)

	_soul_emblem = TextureRect.new()
	_soul_emblem.name = "SoulEmblem"
	_soul_emblem.texture = HUD_SOUL_EMBLEM
	_soul_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_soul_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_soul_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_soul_pill.add_child(_soul_emblem)

	_souls_label = _create_hud_value("SoulValue", "0", 17, Color("a6e3ff"))
	_souls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_label_shadow(_souls_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_soul_pill.add_child(_souls_label)

	_pause_button = Button.new()
	_pause_button.name = "PauseButton"
	_pause_button.text = ""
	_pause_button.tooltip_text = "Pause the run (ESC / P)"
	_pause_button.focus_mode = Control.FOCUS_NONE
	var pause_normal := StyleBoxEmpty.new()
	var pause_hover := StyleBoxFlat.new()
	pause_hover.bg_color = Color(1.0, 0.34, 0.44, 0.16)
	pause_hover.border_color = Color("ff5c6e")
	pause_hover.set_border_width_all(1)
	pause_hover.set_corner_radius_all(6)
	var pause_pressed_style := StyleBoxFlat.new()
	pause_pressed_style.bg_color = Color(1.0, 0.34, 0.44, 0.30)
	pause_pressed_style.border_color = Color("ff8090")
	pause_pressed_style.set_border_width_all(1)
	pause_pressed_style.set_corner_radius_all(6)
	_pause_button.add_theme_stylebox_override("normal", pause_normal)
	_pause_button.add_theme_stylebox_override("hover", pause_hover)
	_pause_button.add_theme_stylebox_override("pressed", pause_pressed_style)
	_pause_button.add_theme_stylebox_override("focus", pause_normal)
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	_hud_root.add_child(_pause_button)

	_pause_icon = TextureRect.new()
	_pause_icon.name = "PauseIcon"
	_pause_icon.texture = HUD_PAUSE_BUTTON
	_pause_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pause_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pause_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_button.add_child(_pause_icon)


func _build_screen_vignette() -> void:
	for edge_name in ["VignetteTop", "VignetteBottom", "VignetteLeft", "VignetteRight"]:
		var edge := ColorRect.new()
		edge.name = edge_name
		edge.color = Color(0.85, 0.10, 0.20, 0.0)
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.z_index = 1
		_screen.add_child(edge)
		_vignette_edges.append(edge)


func _build_toast_banner() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.name = "CombatToast"
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_panel.z_index = 8
	var style := _make_pill_stylebox(Color(1.0, 0.92, 0.94, 0.95), 18.0, 6.0)
	_toast_panel.add_theme_stylebox_override("panel", style)
	_screen.add_child(_toast_panel)

	_zone_status_label = _label("", Vector2.ZERO, Vector2(400, 26), 13, Color("fff0de"))
	_zone_status_label.name = "ZoneStatus"
	_zone_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zone_status_label.visible = false
	_apply_label_shadow(_zone_status_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	_toast_panel.add_child(_zone_status_label)


func _build_boss_health_panel() -> void:
	_boss_panel = PanelContainer.new()
	_boss_panel.name = "BossHealth"
	_boss_panel.position = Vector2(430, 14)
	_boss_panel.size = Vector2(420, 58)
	_boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_panel.visible = false
	var boss_style := _make_pill_stylebox(Color(1.0, 0.90, 0.92, 0.96), 0.0, 0.0)
	_boss_panel.add_theme_stylebox_override("panel", boss_style)
	_screen.add_child(_boss_panel)

	var boss_content := Control.new()
	boss_content.name = "Content"
	boss_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boss_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_content.clip_contents = true
	_boss_panel.add_child(boss_content)

	_boss_accent_rule = ColorRect.new()
	_boss_accent_rule.color = Color("ff405a")
	_boss_accent_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_content.add_child(_boss_accent_rule)

	_boss_track = ColorRect.new()
	_boss_track.position = Vector2(14, 32)
	_boss_track.size = Vector2(392, 14)
	_boss_track.color = Color("24121d")
	_boss_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_content.add_child(_boss_track)

	_boss_chip_fill = ColorRect.new()
	_boss_chip_fill.position = _boss_track.position
	_boss_chip_fill.size = _boss_track.size
	_boss_chip_fill.color = Color("ffd39c")
	_boss_chip_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_content.add_child(_boss_chip_fill)

	_boss_fill = ColorRect.new()
	_boss_fill.position = _boss_track.position
	_boss_fill.size = _boss_track.size
	_boss_fill.color = Color("e0385a")
	_boss_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_content.add_child(_boss_fill)

	for tick_index in range(3):
		var tick := ColorRect.new()
		tick.color = Color(0.03, 0.015, 0.025, 0.65)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		boss_content.add_child(tick)
		_boss_ticks.append(tick)

	_boss_label = _label("", Vector2(14, 6), Vector2(392, 22), 13, Color("fbe3ec"))
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_label_shadow(_boss_label, Color(0.0, 0.0, 0.0, 0.9), 1)
	boss_content.add_child(_boss_label)


func _build_guidance_indicator() -> void:
	_guidance_root = Control.new()
	_guidance_root.name = "GuidanceIndicator"
	_guidance_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guidance_root.visible = false
	_guidance_root.z_index = 6
	_screen.add_child(_guidance_root)

	_guidance_arrow = TextureRect.new()
	_guidance_arrow.name = "GuidanceArrow"
	_guidance_arrow.texture = HUD_EXIT_ARROW
	_guidance_arrow.size = Vector2(38.0, 38.0)
	_guidance_arrow.pivot_offset = Vector2(19.0, 19.0)
	_guidance_arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_guidance_arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_guidance_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guidance_root.add_child(_guidance_arrow)

	_guidance_label = _label("EXIT OPEN", Vector2(-44.0, 36.0), Vector2(126.0, 18.0), 10, Color("ffe294"))
	_guidance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_label_shadow(_guidance_label, Color(0.0, 0.0, 0.0, 0.95), 1)
	_guidance_root.add_child(_guidance_label)


func set_forge_unlocked(unlocked: bool) -> void:
	_forge_unlocked = unlocked
	_update_skill_slots()


func set_difficulty(diff_id: String) -> void:
	_difficulty_id = DifficultyCatalog.normalize_difficulty(diff_id)
	var ddef := DifficultyCatalog.get_difficulty_def(_difficulty_id)
	var accent: Color = ddef["accent"] as Color
	var secondary: Color = ddef["secondary"] as Color
	if _difficulty_pill != null:
		var st := _difficulty_pill.get_theme_stylebox("panel") as StyleBoxFlat
		if st != null:
			st.border_color = accent
	if _difficulty_crest != null:
		_difficulty_crest.texture = load(str(ddef["icon_path"])) as Texture2D
	if _difficulty_label != null:
		_difficulty_label.text = str(ddef["name"])
		_difficulty_label.add_theme_color_override("font_color", secondary)


func set_remaining_enemies(remaining: int, is_cleared: bool) -> void:
	if _enemy_counter_pill == null or _enemy_counter_label == null:
		return
	_enemy_counter_pill.visible = true
	var st := _enemy_counter_pill.get_theme_stylebox("panel") as StyleBoxFlat
	if is_cleared or remaining <= 0:
		_enemy_counter_label.text = "ROOM CLEARED  ↑"
		_enemy_counter_label.add_theme_color_override("font_color", Color("9af2be"))
		if st != null:
			st.border_color = Color("469c6c")
	else:
		_enemy_counter_label.text = "%d FOE LEFT" % remaining if remaining == 1 else "%d FOES LEFT" % remaining
		_enemy_counter_label.add_theme_color_override("font_color", Color("ff8c9a"))
		if st != null:
			st.border_color = Color("8c384b")


func set_combat_status(shield_points: int, _max_hp: int, buff_time: float) -> void:
	if _combat_status_label == null:
		return
	var parts: Array[String] = []
	if shield_points > 0:
		parts.append("SHIELD +%d" % shield_points)
	if buff_time > 0.05:
		parts.append("FURY %.1fs" % buff_time)
	if parts.is_empty():
		_combat_status_label.visible = false
	else:
		_combat_status_label.text = "  ·  ".join(parts)
		_combat_status_label.visible = true


func set_block_state(is_blocking: bool, stamina: float, max_stamina: float, guard_broken: bool) -> void:
	_guard_is_blocking = is_blocking
	_guard_is_broken = guard_broken
	_guard_ratio = clampf(stamina / maxf(max_stamina, 1.0), 0.0, 1.0)
	_refresh_guard_bar_visuals()


func set_class_resource(current: float, maximum: float, resource_name: String, resource_color: Color) -> void:
	var prev := _resource_current
	_resource_max = maxf(1.0, maximum)
	_resource_current = clampf(current, 0.0, _resource_max)
	if not resource_name.is_empty():
		_resource_name = resource_name
	_resource_color = resource_color
	if _resource_current > prev + 1.5:
		_resource_flash_alpha = 0.72
	_refresh_resource_bar_visuals()
	_update_skill_cooldown_visuals()


func flash_insufficient_resource(_resource_name_str: String, _required: float, _current: float) -> void:
	_resource_error_flash = 0.85
	_refresh_resource_bar_visuals()


func _refresh_resource_bar_visuals() -> void:
	if _resource_panel == null:
		return
	var rdef := ClassSkillCatalog.get_class_resource_def(_player_class)
	var track_col: Color = rdef.get("track", Color("24161e")) as Color
	var glow_col: Color = rdef.get("glow", Color.WHITE) as Color
	var ratio := clampf(_resource_current / maxf(_resource_max, 1.0), 0.0, 1.0)
	var fill_col := _resource_color
	if _resource_error_flash > 0.01:
		fill_col = fill_col.lerp(Color("ff3a54"), _resource_error_flash)
	elif _resource_flash_alpha > 0.01:
		fill_col = fill_col.lerp(glow_col, _resource_flash_alpha * 0.65)
	if _resource_track != null:
		_resource_track.color = track_col
	if _resource_fill != null:
		_resource_fill.color = fill_col
		_resource_fill.size.x = _resource_track.size.x * ratio
	if _resource_sheen != null:
		_resource_sheen.size.x = _resource_track.size.x * ratio
		_resource_sheen.color = Color(1.0, 1.0, 1.0, 0.24 + _resource_flash_alpha * 0.35)
	var style := _resource_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style != null:
		style.border_color = Color("ff4460") if _resource_error_flash > 0.1 else _resource_color.darkened(0.12)
	if _resource_name_label != null:
		_resource_name_label.text = _resource_name
		_resource_name_label.add_theme_color_override("font_color", Color("ff98a4") if _resource_error_flash > 0.1 else glow_col)
	if _resource_value_label != null:
		_resource_value_label.text = "%d / %d" % [floori(_resource_current + 0.05), roundi(_resource_max)]
		_resource_value_label.add_theme_color_override("font_color", Color("ffd0d8") if _resource_error_flash > 0.1 else Color("fff8ec"))


func set_skill_cast_state(phase: StringName, remaining: float, duration: float, skill_id: String) -> void:
	_cast_phase = phase
	_cast_remaining = maxf(0.0, remaining)
	_cast_duration = maxf(0.01, duration)
	_cast_skill_id = skill_id
	_refresh_skill_cast_bar()


func _refresh_skill_cast_bar() -> void:
	if _cast_panel == null or _cast_track == null or _cast_fill == null or _cast_label == null:
		return
	if _cast_phase == &"" or _cast_remaining <= 0.001:
		_cast_panel.visible = false
		return
	_cast_panel.visible = true
	var sdef := ClassSkillCatalog.get_skill_def(_cast_skill_id)
	var skill_title := str(sdef.get("name", "SKILL"))
	var skill_col: Color = sdef.get("color", _resource_color) as Color
	var style := _cast_panel.get_theme_stylebox("panel") as StyleBoxFlat
	var frac := clampf(_cast_remaining / maxf(_cast_duration, 0.01), 0.0, 1.0)
	if _cast_phase == &"foreswing":
		var progress := 1.0 - frac
		_cast_fill.color = skill_col.lightened(0.18)
		_cast_fill.size.x = _cast_track.size.x * progress
		_cast_label.text = "CASTING  %s" % skill_title
		_cast_label.add_theme_color_override("font_color", Color("fff6e4"))
		if style != null:
			style.border_color = skill_col
	else:
		_cast_fill.color = Color("b08a66")
		_cast_fill.size.x = _cast_track.size.x * frac
		_cast_label.text = "RECOVERY  %.2fs" % _cast_remaining
		_cast_label.add_theme_color_override("font_color", Color("e4d4c2"))
		if style != null:
			style.border_color = Color("7c6050")


func _refresh_guard_bar_visuals() -> void:
	if _guard_panel == null:
		return
	var is_tank := _player_class == "tank" or _active_weapon_id == &"tank_bulwark"
	_guard_panel.visible = is_tank
	if not is_tank:
		return
	var style := _guard_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if _guard_is_broken:
		_guard_fill.color = Color("ff5668")
		_guard_label.text = "GUARD BREAK"
		_guard_label.add_theme_color_override("font_color", Color("ff8c98"))
		if style != null:
			style.border_color = Color("ff5668")
	elif _guard_is_blocking:
		_guard_fill.color = Color("fff088")
		_guard_label.text = "BLOCKING %d%%" % roundi(_guard_ratio * 100.0)
		_guard_label.add_theme_color_override("font_color", Color("fff6c4"))
		if style != null:
			style.border_color = Color("fff088")
	else:
		_guard_fill.color = Color("f0b844")
		_guard_label.text = "GUARD %d%%" % roundi(_guard_ratio * 100.0)
		_guard_label.add_theme_color_override("font_color", Color("f2dca0"))
		if style != null:
			style.border_color = Color("b68634")
	if _guard_track != null and _guard_fill != null:
		_guard_fill.size.x = _guard_track.size.x * _guard_ratio


func set_guidance_indicator(target_screen_pos: Vector2, kind: String, label_text: String) -> void:
	if _guidance_root == null or _guidance_arrow == null or _guidance_label == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_guidance_root.visible = true
	var center := vp * 0.5
	var margin_x := 64.0
	var margin_y_top := 78.0
	var margin_y_bot := 124.0
	var is_on_screen := (
		target_screen_pos.x >= margin_x
		and target_screen_pos.x <= vp.x - margin_x
		and target_screen_pos.y >= margin_y_top
		and target_screen_pos.y <= vp.y - margin_y_bot
	)
	var bob := sin(_guidance_pulse_time * 5.2) * 5.0
	var tint := Color("ffd464") if kind == "chest" else (Color("ff7a92") if kind == "potion" else Color("ff9e5c"))
	_guidance_arrow.modulate = tint
	_guidance_label.add_theme_color_override("font_color", tint.lightened(0.25))
	_guidance_label.text = label_text
	if is_on_screen:
		# Hover neatly above the target pointing downward toward it
		_guidance_root.position = Vector2(target_screen_pos.x - 19.0, maxf(margin_y_top, target_screen_pos.y - 74.0 + bob))
		_guidance_arrow.rotation = PI * 0.5
		_guidance_label.position = Vector2(-44.0, -18.0)
	else:
		var dir := (target_screen_pos - center).normalized()
		if dir.is_zero_approx():
			dir = Vector2.UP
		var clamped := Vector2(
			clampf(target_screen_pos.x, margin_x, vp.x - margin_x),
			clampf(target_screen_pos.y, margin_y_top, vp.y - margin_y_bot)
		)
		_guidance_root.position = clamped - Vector2(19.0, 19.0) + dir * bob
		_guidance_arrow.rotation = dir.angle()
		_guidance_label.position = Vector2(-44.0, 38.0)


func hide_guidance_indicator() -> void:
	if _guidance_root != null:
		_guidance_root.visible = false


func _build_skill_bar() -> void:
	_skill_bar = Control.new()
	_skill_bar.name = "SkillBar"
	_skill_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_skill_bar)

	_skill_bar_frame = Panel.new()
	_skill_bar_frame.name = "SkillBarFrame"
	_skill_bar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_bar.add_child(_skill_bar_frame)
	_update_skill_bar_theme()

	_cast_panel = Panel.new()
	_cast_panel.name = "SkillCastPanel"
	_cast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_panel.visible = false
	var cast_style := StyleBoxFlat.new()
	cast_style.bg_color = Color(0.05, 0.032, 0.056, 0.94)
	cast_style.border_color = Color("ffd048")
	cast_style.set_border_width_all(1)
	cast_style.set_corner_radius_all(4)
	_cast_panel.add_theme_stylebox_override("panel", cast_style)
	_skill_bar.add_child(_cast_panel)

	_cast_track = ColorRect.new()
	_cast_track.name = "CastTrack"
	_cast_track.color = Color(0.11, 0.08, 0.13, 0.96)
	_cast_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_panel.add_child(_cast_track)

	_cast_fill = ColorRect.new()
	_cast_fill.name = "CastFill"
	_cast_fill.color = Color("ffd048")
	_cast_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_panel.add_child(_cast_fill)

	_cast_label = _label("", Vector2.ZERO, Vector2.ZERO, 9, Color("fff6e4"))
	_cast_label.name = "CastLabel"
	_cast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_label_shadow(_cast_label, Color(0.0, 0.0, 0.0, 0.95), 1)
	_cast_panel.add_child(_cast_label)

	for skill_index in range(3):
		var slot := ColorRect.new()
		slot.name = "SkillSlot%d" % (skill_index + 1)
		slot.color = Color("24151e")
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_skill_bar.add_child(slot)
		_skill_slots.append(slot)

		var icon := TextureRect.new()
		icon.name = "SkillIcon%d" % (skill_index + 1)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		_skill_icons.append(icon)

		var cooldown_overlay := ColorRect.new()
		cooldown_overlay.name = "CooldownOverlay"
		cooldown_overlay.color = Color(0.02, 0.015, 0.035, 0.78)
		cooldown_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cooldown_overlay.visible = false
		slot.add_child(cooldown_overlay)
		_skill_cooldown_overlays.append(cooldown_overlay)

		var lock_ico := TextureRect.new()
		lock_ico.name = "SkillLockIcon%d" % (skill_index + 1)
		lock_ico.texture = FORGE_LOCK_ICON
		lock_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_ico.visible = false
		slot.add_child(lock_ico)
		_skill_lock_icons.append(lock_ico)

		var ready_flash := ColorRect.new()
		ready_flash.name = "ReadyFlash"
		ready_flash.color = Color(1.0, 0.85, 0.55, 0.0)
		ready_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(ready_flash)
		_skill_ready_flashes.append(ready_flash)

		var outline_indicator := SkillOutlineIndicator.new()
		outline_indicator.name = "SkillOutlineIndicator%d" % (skill_index + 1)
		outline_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(outline_indicator)
		_skill_outline_indicators.append(outline_indicator)

		var key_badge := Panel.new()
		key_badge.name = "KeyBadge"
		key_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge_style := StyleBoxFlat.new()
		badge_style.bg_color = Color(0.06, 0.035, 0.055, 0.94)
		badge_style.border_color = Color("b5495c")
		badge_style.set_border_width_all(1)
		badge_style.set_corner_radius_all(2)
		key_badge.add_theme_stylebox_override("panel", badge_style)
		slot.add_child(key_badge)
		_skill_key_badges.append(key_badge)

		var key_label := _label(str(skill_index + 1), Vector2.ZERO, Vector2.ZERO, 11, Color("fff1d2"))
		key_label.name = "KeyHint"
		key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_apply_label_shadow(key_label, Color("160f19"), 1)
		slot.add_child(key_label)
		_skill_key_labels.append(key_label)

		var cooldown_label := _label("", Vector2.ZERO, Vector2.ZERO, 16, Color("fff3db"))
		cooldown_label.name = "CooldownLabel"
		cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_apply_label_shadow(cooldown_label, Color(0.0, 0.0, 0.0, 0.9), 1)
		cooldown_label.visible = false
		slot.add_child(cooldown_label)
		_skill_cooldown_labels.append(cooldown_label)

		var cost_label := _label("", Vector2.ZERO, Vector2.ZERO, 9, Color("ffe8c2"))
		cost_label.name = "SkillCostLabel%d" % (skill_index + 1)
		cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_apply_label_shadow(cost_label, Color(0.0, 0.0, 0.0, 0.96), 1)
		cost_label.visible = false
		slot.add_child(cost_label)
		_skill_cost_labels.append(cost_label)

		var name_label := _label("", Vector2.ZERO, Vector2.ZERO, 9, Color("d8c6ce"))
		name_label.name = "SkillName"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_apply_label_shadow(name_label, Color(0.0, 0.0, 0.0, 0.85), 1)
		_skill_bar.add_child(name_label)
		_skill_name_labels.append(name_label)

		var hit_button := Button.new()
		hit_button.name = "SkillButton%d" % (skill_index + 1)
		hit_button.text = ""
		hit_button.focus_mode = Control.FOCUS_NONE
		var btn_empty := StyleBoxEmpty.new()
		var btn_hover := StyleBoxFlat.new()
		btn_hover.bg_color = Color(1.0, 1.0, 1.0, 0.08)
		btn_hover.border_color = Color("ffd28d")
		btn_hover.set_border_width_all(2)
		var btn_pressed := StyleBoxFlat.new()
		btn_pressed.bg_color = Color(1.0, 0.35, 0.45, 0.22)
		btn_pressed.border_color = Color("ff5366")
		btn_pressed.set_border_width_all(2)
		hit_button.add_theme_stylebox_override("normal", btn_empty)
		hit_button.add_theme_stylebox_override("hover", btn_hover)
		hit_button.add_theme_stylebox_override("pressed", btn_pressed)
		hit_button.add_theme_stylebox_override("focus", btn_empty)
		hit_button.pressed.connect(func() -> void: skill_pressed.emit(skill_index))
		slot.add_child(hit_button)
		_skill_buttons.append(hit_button)


func _update_skill_bar_theme() -> void:
	if _skill_bar_frame == null:
		return
	var cdef := ClassSkillCatalog.get_class_def(_player_class)
	var accent: Color = cdef.get("accent", Color("ff4c64"))
	var tint := Color(0.75 + accent.r * 0.25, 0.75 + accent.g * 0.25, 0.75 + accent.b * 0.25, 0.94)
	var frame_style := _make_pill_stylebox(tint, 0.0, 0.0)
	_skill_bar_frame.add_theme_stylebox_override("panel", frame_style)


func set_health(current: int, maximum: int) -> void:
	if _health_label == null:
		return
	var safe_maximum := maxi(1, maximum)
	var safe_current := clampi(current, 0, safe_maximum)
	if _previous_health >= 0:
		if safe_current < _previous_health:
			_damage_flash_alpha = 0.42
		elif safe_current > _previous_health:
			_heal_flash_alpha = 0.28
	_previous_health = safe_current

	_health_label.text = "%d / %d" % [safe_current, safe_maximum]
	var next_ratio := clampf(float(current) / float(safe_maximum), 0.0, 1.0)
	if next_ratio > _health_chip_ratio:
		_health_chip_ratio = next_ratio
	_health_ratio = next_ratio
	_update_health_segments()
	var low_health := _health_ratio <= 0.25 and safe_current > 0
	_low_health_active = low_health
	_health_track.color = Color("4b1721") if low_health else Color("220b12")
	for segment in _health_segments:
		segment.color = Color("ff687b") if low_health else Color("ed3e53")
	_health_label.add_theme_color_override(
		"font_color",
		Color("ff7588") if low_health else Color("f3edf0")
	)
	if not low_health:
		if _vitals_medallion != null:
			_vitals_medallion.modulate = Color.WHITE
		if _health_frame != null:
			_health_frame.modulate = Color.WHITE


func set_points(value: int) -> void:
	if _points_label == null:
		return
	var safe_value := maxi(0, value)
	var increased := _previous_points >= 0 and safe_value > _previous_points
	_previous_points = safe_value
	_points_label.text = str(safe_value)
	_update_points_font_size()
	if increased:
		_points_label.pivot_offset = _points_label.size * 0.5
		_points_label.scale = Vector2.ONE * 1.24
		var pop := create_tween()
		pop.tween_property(_points_label, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_souls(value: int) -> void:
	if _souls_label == null:
		return
	var safe_value := maxi(0, value)
	var increased := _previous_souls >= 0 and safe_value > _previous_souls
	_previous_souls = safe_value
	_souls_label.text = str(safe_value)
	if increased:
		_souls_label.pivot_offset = _souls_label.size * 0.5
		_souls_label.scale = Vector2.ONE * 1.32
		var pop := create_tween()
		pop.tween_property(_souls_label, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_potion_count(count: int) -> void:
	if _touch_controls != null:
		_touch_controls.set_potion_count(count)


func set_zone(title: String) -> void:
	_zone_status_seconds_remaining = 0.0
	var parts := title.split("  ·  ")
	if parts.size() == 3:
		var floor_parts := parts[0].split(" / ")
		var room_parts := parts[2].split(" / ")
		if floor_parts.size() == 2 and room_parts.size() == 2:
			_floor_number_label.text = "F%s" % floor_parts[0].trim_prefix("FLOOR ")
			_floor_name_label.text = parts[1].to_upper()
			_room_number_label.text = "%s/%s" % [
				room_parts[0].trim_prefix("ROOM "),
				room_parts[1],
			]
			_hide_combat_toast()
			return
	_show_combat_toast(title.to_upper(), 2.4)


func show_zone_message(title: String) -> void:
	set_zone(title)
	_zone_status_seconds_remaining = 2.0


func _show_combat_toast(message: String, duration: float) -> void:
	if _toast_panel == null or _zone_status_label == null:
		return
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_zone_status_label.text = message
	_zone_status_label.visible = true
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	_zone_status_seconds_remaining = duration
	_layout_toast_banner(get_viewport().get_visible_rect().size)
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.14)


func _hide_combat_toast() -> void:
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	if _zone_status_label != null:
		_zone_status_label.visible = false
	if _toast_panel != null:
		_toast_panel.visible = false
		_toast_panel.modulate.a = 1.0


func _process(delta: float) -> void:
	_guidance_pulse_time += delta
	if _zone_status_seconds_remaining > 0.0:
		_zone_status_seconds_remaining = maxf(0.0, _zone_status_seconds_remaining - delta)
		if _zone_status_seconds_remaining <= 0.0:
			_hide_combat_toast()
		elif _zone_status_seconds_remaining < 0.22 and _toast_panel != null:
			_toast_panel.modulate.a = clampf(_zone_status_seconds_remaining / 0.22, 0.0, 1.0)

	# Smoothly drain player & boss damage-chip bars
	if _health_chip_ratio > _health_ratio:
		_health_chip_ratio = maxf(_health_ratio, _health_chip_ratio - delta * 0.55)
		_update_health_segments()
	if _boss_panel != null and _boss_panel.visible and _boss_chip_ratio > _boss_health_ratio:
		_boss_chip_ratio = maxf(_boss_health_ratio, _boss_chip_ratio - delta * 0.45)
		_boss_chip_fill.size.x = _boss_track.size.x * _boss_chip_ratio

	if _resource_flash_alpha > 0.0 or _resource_error_flash > 0.0:
		_resource_flash_alpha = maxf(0.0, _resource_flash_alpha - delta * 2.4)
		_resource_error_flash = maxf(0.0, _resource_error_flash - delta * 2.2)
		_refresh_resource_bar_visuals()

	# Smooth real-time skill cooldown sweeps on the equipped 3-slot skill bar
	var needs_skill_refresh := false
	for skill_index in range(mini(_slot_cooldowns.size(), _skill_icons.size())):
		var current_cd := float(_slot_cooldowns[skill_index])
		if current_cd > 0.0:
			var next_cd := maxf(0.0, current_cd - delta)
			if next_cd <= 0.02:
				next_cd = 0.0
			_slot_cooldowns[skill_index] = next_cd
			needs_skill_refresh = true
			if next_cd == 0.0:
				_trigger_skill_ready_flash(skill_index)
	if needs_skill_refresh:
		_update_skill_cooldown_visuals()

	# Fade damage/heal vignette flashes and low-health heartbeat edge & medallion pulse
	if _damage_flash_alpha > 0.0:
		_damage_flash_alpha = maxf(0.0, _damage_flash_alpha - delta * 1.45)
	if _heal_flash_alpha > 0.0:
		_heal_flash_alpha = maxf(0.0, _heal_flash_alpha - delta * 0.95)
	var vignette_color := Color(0.85, 0.10, 0.20, 0.0)
	if _low_health_active:
		_low_health_pulse_time += delta * 4.2
		var wave := sin(_low_health_pulse_time) * 0.5 + 0.5
		var pulse := 0.10 + wave * 0.16
		vignette_color = Color(0.88, 0.08, 0.18, maxf(pulse, _damage_flash_alpha))
		if _vitals_medallion != null:
			_vitals_medallion.modulate = Color(1.0, 0.72 + wave * 0.28, 0.76 + wave * 0.24, 1.0)
		if _health_frame != null:
			_health_frame.modulate = Color(1.0, 0.80 + wave * 0.20, 0.84 + wave * 0.16, 1.0)
	elif _damage_flash_alpha > 0.0:
		vignette_color = Color(0.92, 0.12, 0.22, _damage_flash_alpha)
	elif _heal_flash_alpha > 0.0:
		vignette_color = Color(0.22, 0.85, 0.62, _heal_flash_alpha)
	for edge in _vignette_edges:
		edge.color = vignette_color


func _trigger_skill_ready_flash(skill_index: int) -> void:
	if skill_index < 0:
		return
	if skill_index < _skill_outline_indicators.size():
		var outline := _skill_outline_indicators[skill_index]
		outline.flash_alpha = 0.92
		outline.queue_redraw()
		var outline_tween := create_tween()
		outline_tween.tween_method(
			func(alpha_val: float) -> void:
				outline.flash_alpha = alpha_val
				outline.queue_redraw(),
			0.92,
			0.0,
			0.38
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if skill_index < _skill_ready_flashes.size():
		var flash := _skill_ready_flashes[skill_index]
		flash.color = Color(1.0, 0.86, 0.56, 0.0)


func _update_points_font_size() -> void:
	var vp := get_viewport().get_visible_rect().size
	var scale_factor := minf(vp.x / 1280.0, vp.y / 720.0)
	var point_count_length := maxf(float(_points_label.text.length()), 2.0)
	var font_size := minf(22.0, 68.0 / point_count_length) * scale_factor
	_points_label.add_theme_font_size_override("font_size", maxi(12, roundi(font_size)))


func _update_health_segments() -> void:
	var filled_segments := _health_ratio * float(_health_segments.size())
	var chip_segments := _health_chip_ratio * float(_health_segments.size())
	for index in range(_health_segments.size()):
		var segment_fill := clampf(filled_segments - float(index), 0.0, 1.0)
		_health_segments[index].size.x = _health_segment_width * segment_fill
		if index < _health_chip_segments.size():
			var chip_fill := clampf(chip_segments - float(index), 0.0, 1.0)
			_health_chip_segments[index].size.x = _health_segment_width * chip_fill


func set_boss_health(boss_name: String, current: int, maximum: int) -> void:
	if _boss_panel == null:
		return
	var safe_maximum := maxi(1, maximum)
	var was_visible := _boss_panel.visible
	_boss_panel.visible = true
	if not was_visible:
		_boss_chip_ratio = 1.0
		_boss_panel.modulate.a = 0.0
		var fade := create_tween()
		fade.tween_property(_boss_panel, "modulate:a", 1.0, 0.28)
		_layout_toast_banner(get_viewport().get_visible_rect().size)
	_boss_label.text = "%s  /  %d%%" % [boss_name.to_upper(), roundi(float(current) / float(safe_maximum) * 100.0)]
	var next_ratio := clampf(float(current) / float(safe_maximum), 0.0, 1.0)
	if next_ratio > _boss_chip_ratio:
		_boss_chip_ratio = next_ratio
	_boss_health_ratio = next_ratio
	_boss_fill.size.x = _boss_track.size.x * _boss_health_ratio
	_boss_chip_fill.size.x = _boss_track.size.x * _boss_chip_ratio


func hide_boss_health() -> void:
	if _boss_panel != null:
		_boss_panel.visible = false
		_layout_toast_banner(get_viewport().get_visible_rect().size)


func is_boss_health_visible() -> bool:
	return _boss_panel != null and _boss_panel.visible


func show_room_transition() -> void:
	await _floor_transition.show_room_fade()


func hide_room_transition() -> void:
	await _floor_transition.hide_room_fade()


func show_floor_transition(floor_number: int, floor_name: String) -> void:
	await _floor_transition.show_floor_cutscene(floor_number, floor_name)


func hide_floor_transition() -> void:
	await _floor_transition.hide_floor_cutscene()


func show_victory_finale(player_class_name: String = "") -> void:
	await _floor_transition.show_victory_finale(player_class_name)


func request_skip_cutscene() -> void:
	if _floor_transition != null:
		_floor_transition.request_skip()


func _get_class_weapon_texture(class_id: String) -> Texture2D:
	match ClassSkillCatalog.normalize_class(class_id):
		"mage":
			return load("res://ASSETS/WEAPON ASSETS/Asset 17 — Arcane Staff.png") as Texture2D
		"tank":
			return load("res://ASSETS/WEAPON ASSETS/Asset 19 — Bastion Shield.png") as Texture2D
		"marksman":
			return load("res://ASSETS/WEAPON ASSETS/Asset 13 — Warden Crossbow.png") as Texture2D
		_:
			return load("res://ASSETS/WEAPON ASSETS/Asset 10 — Dungeon Edge sword.png") as Texture2D


func set_class_loadout(player_class: String, equipped: Array[String], skill_levels: Dictionary) -> void:
	_player_class = ClassSkillCatalog.normalize_class(player_class)
	_equipped_skills = ["", "", ""]
	for i in range(mini(3, equipped.size())):
		_equipped_skills[i] = str(equipped[i])
	_skill_unlock_levels = skill_levels.duplicate(true)
	var cdef := ClassSkillCatalog.get_class_def(_player_class)
	_active_weapon_id = cdef["weapon_id"] as StringName
	if _weapon_label != null:
		_weapon_label.text = str(cdef["weapon_name"])
		_weapon_label.add_theme_color_override("font_color", (cdef["secondary"] as Color))
	if _weapon_swap_hint != null:
		_weapon_swap_hint.text = str(cdef["name"])
		_weapon_swap_hint.add_theme_color_override("font_color", (cdef["accent"] as Color))
	if _weapon_icon != null:
		var wtex := _get_class_weapon_texture(_player_class)
		if wtex != null:
			_weapon_icon.texture = wtex
	if _touch_controls != null:
		_touch_controls.set_weapon(_active_weapon_id)
	_slot_cooldowns = [0.0, 0.0, 0.0]
	for i in range(3):
		var sid := _equipped_skills[i]
		if not sid.is_empty():
			var sdef := ClassSkillCatalog.get_skill_def(sid)
			var lv := maxi(1, int(_skill_unlock_levels.get(sid, 1)))
			var base_cd := maxf(0.8, float(sdef.get("cooldown", 4.5)))
			_slot_max_cooldowns[i] = maxf(1.0, base_cd * (1.0 - float(lv - 1) * 0.05))
		else:
			_slot_max_cooldowns[i] = 1.0
	_update_skill_bar_theme()
	var rdef := ClassSkillCatalog.get_class_resource_def(_player_class)
	_resource_name = str(rdef["name"])
	_resource_max = maxf(1.0, float(rdef["max"]))
	_resource_current = clampf(_resource_current, 0.0, _resource_max)
	_resource_color = rdef["color"] as Color
	_refresh_resource_bar_visuals()
	_update_skill_slots()
	_refresh_guard_bar_visuals()
	_apply_responsive_layout()


func set_weapon(display_name: String, weapon_id: StringName) -> void:
	_active_weapon_id = weapon_id
	var cdef := ClassSkillCatalog.get_class_def(_player_class)
	if _weapon_label != null:
		_weapon_label.text = display_name.to_upper()
		_weapon_label.add_theme_color_override("font_color", (cdef["secondary"] as Color))
	if _weapon_swap_hint != null:
		_weapon_swap_hint.text = str(cdef["name"])
	if _weapon_icon != null:
		var wtex := _get_class_weapon_texture(_player_class)
		if wtex != null:
			_weapon_icon.texture = wtex
	if _touch_controls != null:
		_touch_controls.set_weapon(weapon_id)
	_update_skill_bar_theme()
	var rdef := ClassSkillCatalog.get_class_resource_def(_player_class)
	_resource_name = str(rdef["name"])
	_resource_max = maxf(1.0, float(rdef["max"]))
	_resource_current = clampf(_resource_current, 0.0, _resource_max)
	_resource_color = rdef["color"] as Color
	_refresh_resource_bar_visuals()
	_update_skill_slots()
	_refresh_guard_bar_visuals()
	_apply_responsive_layout()


func set_skill_unlocks(skill_levels: Dictionary) -> void:
	_skill_unlock_levels = skill_levels.duplicate(true)
	_update_skill_slots()


func set_skill_state(weapon_id: StringName, cooldowns: Array[float]) -> void:
	_skill_cooldowns_by_weapon[weapon_id] = cooldowns.duplicate()
	for i in range(mini(3, cooldowns.size())):
		var cd := float(cooldowns[i])
		_slot_cooldowns[i] = cd
		if cd > _slot_max_cooldowns[i]:
			_slot_max_cooldowns[i] = cd
	_update_skill_cooldown_visuals()


func get_touch_controls() -> TouchControls:
	return _touch_controls


func _apply_responsive_layout() -> void:
	if _screen == null:
		return
	_apply_responsive_layout_for_size(get_viewport().get_visible_rect().size)


func _apply_responsive_layout_for_size(viewport_size: Vector2) -> void:
	if _screen == null:
		return
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var s := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	_hud_root.size = viewport_size

	# Screen-edge vignette bars
	var edge_thickness := maxf(10.0, 22.0 * s)
	if _vignette_edges.size() == 4:
		_vignette_edges[0].position = Vector2.ZERO
		_vignette_edges[0].size = Vector2(viewport_size.x, edge_thickness)
		_vignette_edges[1].position = Vector2(0.0, viewport_size.y - edge_thickness)
		_vignette_edges[1].size = Vector2(viewport_size.x, edge_thickness)
		_vignette_edges[2].position = Vector2(0.0, edge_thickness)
		_vignette_edges[2].size = Vector2(edge_thickness, maxf(0.0, viewport_size.y - edge_thickness * 2.0))
		_vignette_edges[3].position = Vector2(viewport_size.x - edge_thickness, edge_thickness)
		_vignette_edges[3].size = Vector2(edge_thickness, maxf(0.0, viewport_size.y - edge_thickness * 2.0))

	# Top-left floating character vitals & equipped weapon overlay (no top header bar)
	_health_frame.position = Vector2(48.0, 26.0) * s
	_health_frame.size = Vector2(246.0, 26.0) * s

	var pad_x := 14.0 * s
	var pad_y := 5.0 * s
	var track_left := _health_frame.position.x + pad_x
	var track_right := _health_frame.position.x + _health_frame.size.x - pad_x
	var track_top := _health_frame.position.y + pad_y
	var track_bottom := _health_frame.position.y + _health_frame.size.y - pad_y
	var track_mid_y := (track_top + track_bottom) * 0.5
	var chamfer := 4.0 * s
	_health_track.polygon = PackedVector2Array([
		Vector2(track_left - chamfer, track_mid_y),
		Vector2(track_left, track_top),
		Vector2(track_right, track_top),
		Vector2(track_right + chamfer, track_mid_y),
		Vector2(track_right, track_bottom),
		Vector2(track_left, track_bottom),
	])
	var segment_gap := 2.0 * s
	var inner_width := maxf(20.0, track_right - track_left)
	_health_segment_width = (inner_width - segment_gap * 9.0) / 10.0
	var segment_height := maxf(4.0, track_bottom - track_top)
	for index in range(_health_segments.size()):
		var seg_pos := Vector2(
			track_left + float(index) * (_health_segment_width + segment_gap),
			track_top
		)
		var seg_size := Vector2(_health_segment_width, segment_height)
		_health_segments[index].position = seg_pos
		_health_segments[index].size = seg_size
		if index < _health_chip_segments.size():
			_health_chip_segments[index].position = seg_pos
			_health_chip_segments[index].size = seg_size
	_update_health_segments()

	_vitals_medallion.position = Vector2(12.0, 12.0) * s
	_vitals_medallion.size = Vector2(50.0, 50.0) * s

	_health_label.position = Vector2(66.0, 4.0) * s
	_health_label.size = Vector2(190.0, 20.0) * s
	_health_label.add_theme_font_size_override("font_size", maxi(11, roundi(14.0 * s)))
	if _resource_panel != null:
		_resource_panel.position = Vector2(54.0, 56.0) * s
		_resource_panel.size = Vector2(240.0, 22.0) * s
		_resource_track.position = Vector2(6.0, 4.0) * s
		_resource_track.size = Vector2(228.0, 14.0) * s
		_resource_fill.position = _resource_track.position
		_resource_fill.size = Vector2(_resource_track.size.x * clampf(_resource_current / maxf(_resource_max, 1.0), 0.0, 1.0), _resource_track.size.y)
		_resource_sheen.position = _resource_track.position
		_resource_sheen.size = Vector2(_resource_fill.size.x, maxf(2.0, 4.0 * s))
		_resource_name_label.position = Vector2(10.0, 2.0) * s
		_resource_name_label.size = Vector2(132.0, 18.0) * s
		_resource_name_label.add_theme_font_size_override("font_size", maxi(8, roundi(9.5 * s)))
		_resource_value_label.position = Vector2(142.0, 2.0) * s
		_resource_value_label.size = Vector2(88.0, 18.0) * s
		_resource_value_label.add_theme_font_size_override("font_size", maxi(8, roundi(9.5 * s)))
	var show_guard := _player_class == "tank" or _active_weapon_id == &"tank_bulwark"
	if _guard_panel != null:
		_guard_panel.visible = show_guard
		_guard_panel.position = Vector2(20.0, 122.0) * s
		_guard_panel.size = Vector2(292.0, 22.0) * s
		_guard_icon.position = Vector2(8.0, 2.0) * s
		_guard_icon.size = Vector2(18.0, 18.0) * s
		_guard_track.position = Vector2(30.0, 7.0) * s
		_guard_track.size = Vector2(158.0, 8.0) * s
		_guard_fill.position = _guard_track.position
		_guard_fill.size = Vector2(_guard_track.size.x * _guard_ratio, _guard_track.size.y)
		_guard_label.position = Vector2(192.0, 2.0) * s
		_guard_label.size = Vector2(92.0, 18.0) * s
		_guard_label.add_theme_font_size_override("font_size", maxi(8, roundi(9.5 * s)))
	if _combat_status_label != null:
		var status_y := 148.0 if show_guard else 120.0
		_combat_status_label.position = Vector2(20.0, status_y) * s
		_combat_status_label.size = Vector2(292.0, 18.0) * s
		_combat_status_label.add_theme_font_size_override("font_size", maxi(9, roundi(10.5 * s)))

	_weapon_pill.position = Vector2(20.0, 84.0) * s
	_weapon_pill.size = Vector2(292.0, 34.0) * s
	_weapon_icon.position = Vector2(10.0, 5.0) * s
	_weapon_icon.size = Vector2(24.0, 24.0) * s
	_weapon_label.position = Vector2(38.0, 5.0) * s
	_weapon_label.size = Vector2(174.0, 24.0) * s
	_weapon_label.add_theme_font_size_override("font_size", maxi(9, roundi(11.0 * s)))
	_weapon_swap_hint.position = Vector2(214.0, 6.0) * s
	_weapon_swap_hint.size = Vector2(68.0, 22.0) * s
	_weapon_swap_hint.add_theme_font_size_override("font_size", maxi(8, roundi(10.0 * s)))
	if _difficulty_pill != null:
		_difficulty_pill.position = Vector2(302.0, 22.0) * s
		_difficulty_pill.size = Vector2(116.0, 32.0) * s
		_difficulty_crest.position = Vector2(6.0, 4.0) * s
		_difficulty_crest.size = Vector2(24.0, 24.0) * s
		_difficulty_label.position = Vector2(34.0, 4.0) * s
		_difficulty_label.size = Vector2(76.0, 24.0) * s
		_difficulty_label.add_theme_font_size_override("font_size", maxi(9, roundi(11.0 * s)))

	# Top-right floating floor/room pill, scrap counter pill, and pause medallion
	_pause_button.position = Vector2(viewport_size.x - 58.0 * s, 13.0 * s)
	_pause_button.size = Vector2(44.0, 44.0) * s

	_scrap_pill.position = Vector2(viewport_size.x - 178.0 * s, 14.0 * s)
	_scrap_pill.size = Vector2(114.0, 42.0) * s
	_scrap_emblem.position = Vector2(10.0, 8.0) * s
	_scrap_emblem.size = Vector2(26.0, 26.0) * s
	_points_label.position = Vector2(38.0, 4.0) * s
	_points_label.size = Vector2(64.0, 34.0) * s
	_update_points_font_size()

	_soul_pill.position = Vector2(viewport_size.x - 178.0 * s, 62.0 * s)
	_soul_pill.size = Vector2(114.0, 34.0) * s
	_soul_emblem.position = Vector2(11.0, 5.0) * s
	_soul_emblem.size = Vector2(24.0, 24.0) * s
	_souls_label.position = Vector2(38.0, 3.0) * s
	_souls_label.size = Vector2(64.0, 28.0) * s
	_souls_label.add_theme_font_size_override("font_size", maxi(11, roundi(16.0 * s)))

	_zone_pill.position = Vector2(viewport_size.x - 420.0 * s, 14.0 * s)
	_zone_pill.size = Vector2(236.0, 42.0) * s
	_floor_number_label.position = Vector2(12.0, 8.0) * s
	_floor_number_label.size = Vector2(40.0, 26.0) * s
	_floor_number_label.add_theme_font_size_override("font_size", maxi(11, roundi(15.0 * s)))
	_floor_name_label.position = Vector2(54.0, 8.0) * s
	_floor_name_label.size = Vector2(126.0, 26.0) * s
	_floor_name_label.add_theme_font_size_override("font_size", maxi(10, roundi(12.0 * s)))
	_room_number_label.position = Vector2(180.0, 8.0) * s
	_room_number_label.size = Vector2(44.0, 26.0) * s
	_room_number_label.add_theme_font_size_override("font_size", maxi(10, roundi(12.0 * s)))
	if _enemy_counter_pill != null:
		_enemy_counter_pill.position = Vector2(viewport_size.x - 420.0 * s, 62.0 * s)
		_enemy_counter_pill.size = Vector2(236.0, 28.0) * s
		_enemy_counter_label.position = Vector2(6.0, 2.0) * s
		_enemy_counter_label.size = Vector2(224.0, 24.0) * s
		_enemy_counter_label.add_theme_font_size_override("font_size", maxi(9, roundi(11.0 * s)))

	# Top-center floating boss health bar (anchored directly near top edge with no header gap)
	var boss_width := 420.0 * s
	var boss_height := 58.0 * s
	_boss_panel.position = Vector2((viewport_size.x - boss_width) * 0.5, 14.0 * s)
	_boss_panel.size = Vector2(boss_width, boss_height)
	var boss_pad := 14.0 * s
	_boss_accent_rule.position = Vector2(12.0 * s, 2.0 * s)
	_boss_accent_rule.size = Vector2(boss_width - 24.0 * s, maxf(2.0, 2.5 * s))
	_boss_track.position = Vector2(boss_pad, 32.0 * s)
	_boss_track.size = Vector2(boss_width - boss_pad * 2.0, 14.0 * s)
	_boss_chip_fill.position = _boss_track.position
	_boss_chip_fill.size = Vector2(_boss_track.size.x * _boss_chip_ratio, _boss_track.size.y)
	_boss_fill.position = _boss_track.position
	_boss_fill.size = Vector2(_boss_track.size.x * _boss_health_ratio, _boss_track.size.y)
	for tick_index in range(_boss_ticks.size()):
		var frac := float(tick_index + 1) / float(_boss_ticks.size() + 1)
		_boss_ticks[tick_index].position = Vector2(_boss_track.position.x + _boss_track.size.x * frac, _boss_track.position.y)
		_boss_ticks[tick_index].size = Vector2(maxf(1.0, 2.0 * s), _boss_track.size.y)
	_boss_label.position = Vector2(boss_pad, 6.0 * s)
	_boss_label.size = Vector2(boss_width - boss_pad * 2.0, 22.0 * s)
	_boss_label.add_theme_font_size_override("font_size", maxi(10, roundi(13.0 * s)))

	_layout_toast_banner(viewport_size)
	_touch_controls.queue_redraw()
	_layout_skill_bar(viewport_size, s)
	_layout_floor_transition(viewport_size)


func _layout_toast_banner(viewport_size: Vector2) -> void:
	if _toast_panel == null:
		return
	var s := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	var toast_width := clampf(400.0 * s, 260.0, viewport_size.x - 80.0)
	var toast_height := 36.0 * s
	var boss_offset := 68.0 * s if (_boss_panel != null and _boss_panel.visible) else 0.0
	_toast_panel.position = Vector2((viewport_size.x - toast_width) * 0.5, 16.0 * s + boss_offset)
	_toast_panel.size = Vector2(toast_width, toast_height)
	if _zone_status_label != null:
		_zone_status_label.add_theme_font_size_override("font_size", maxi(10, roundi(13.0 * s)))


func _update_skill_slots() -> void:
	if _skill_icons.is_empty():
		return
	var cdef := ClassSkillCatalog.get_class_def(_player_class)
	var class_accent: Color = cdef.get("accent", Color("ff4c64"))
	for skill_index in range(_skill_icons.size()):
		var sid := _equipped_skills[skill_index] if skill_index < _equipped_skills.size() else ""
		var sdef := ClassSkillCatalog.get_skill_def(sid) if not sid.is_empty() else {}
		var slot := _skill_slots[skill_index]
		if sdef.is_empty():
			_skill_icons[skill_index].texture = null
			slot.tooltip_text = (
				"Skill Slot %d Locked — Die on your first run to unlock Skills & Soul Gacha" % (skill_index + 1)
				if not _forge_unlocked
				else "Empty Skill Slot %d — Summon & equip skills in the Forge" % (skill_index + 1)
			)
			if skill_index < _skill_buttons.size():
				_skill_buttons[skill_index].tooltip_text = slot.tooltip_text
			if skill_index < _skill_name_labels.size():
				_skill_name_labels[skill_index].text = "LOCKED" if not _forge_unlocked else "EMPTY"
		else:
			var icon_tex := load(ClassSkillCatalog.get_skill_icon_path(sid)) as Texture2D
			_skill_icons[skill_index].texture = icon_tex
			var skill_name := str(sdef["name"])
			var lv := maxi(1, int(_skill_unlock_levels.get(sid, 1)))
			var cost := roundi(ClassSkillCatalog.get_skill_resource_cost(sid))
			var fore := ClassSkillCatalog.get_skill_foreswing(sid)
			var back := ClassSkillCatalog.get_skill_backswing(sid)
			slot.tooltip_text = "%s (LV.%d · Key %d · %d %s · %.2fs/%.2fs) — %s" % [
				skill_name,
				lv,
				skill_index + 1,
				cost,
				_resource_name,
				fore,
				back,
				str(sdef.get("description", "")),
			]
			if skill_index < _skill_buttons.size():
				_skill_buttons[skill_index].tooltip_text = slot.tooltip_text
			if skill_index < _skill_name_labels.size():
				_skill_name_labels[skill_index].text = skill_name
		if skill_index < _skill_key_badges.size():
			var badge_style := _skill_key_badges[skill_index].get_theme_stylebox("panel") as StyleBoxFlat
			if badge_style != null:
				badge_style.border_color = class_accent
	_update_skill_cooldown_visuals()


func _update_skill_cooldown_visuals() -> void:
	if _skill_icons.is_empty():
		return
	var cdef := ClassSkillCatalog.get_class_def(_player_class)
	var accent: Color = cdef.get("accent", Color("ff4c64"))
	var vp := get_viewport().get_visible_rect().size
	var s := minf(vp.x / 1280.0, vp.y / 720.0)
	for skill_index in range(_skill_icons.size()):
		var sid := _equipped_skills[skill_index] if skill_index < _equipped_skills.size() else ""
		var unlocked := not sid.is_empty() and int(_skill_unlock_levels.get(sid, 0)) > 0
		var remaining := float(_slot_cooldowns[skill_index]) if skill_index < _slot_cooldowns.size() else 0.0
		var max_cd := maxf(0.1, float(_slot_max_cooldowns[skill_index]) if skill_index < _slot_max_cooldowns.size() else 1.0)
		var on_cooldown := remaining > 0.02
		var overlay := _skill_cooldown_overlays[skill_index]
		var icon := _skill_icons[skill_index]
		var outline := _skill_outline_indicators[skill_index] if skill_index < _skill_outline_indicators.size() else null
		if not unlocked:
			overlay.visible = true
			overlay.position = icon.position
			overlay.size = icon.size
			overlay.color = Color(0.02, 0.018, 0.036, 0.78)
			icon.modulate = Color(0.32, 0.30, 0.38, 0.82)
			_skill_slots[skill_index].color = Color("120c16")
			if skill_index < _skill_lock_icons.size():
				_skill_lock_icons[skill_index].visible = not _forge_unlocked
			_skill_cooldown_labels[skill_index].visible = false
			_skill_cooldown_labels[skill_index].text = ""
			if skill_index < _skill_cost_labels.size():
				_skill_cost_labels[skill_index].visible = false
				_skill_cost_labels[skill_index].text = ""
			if outline != null:
				outline.unlocked = false
				outline.on_cooldown = false
				outline.ready_progress = 0.0
				outline.outline_color = Color("462d3c")
				outline.queue_redraw()
			continue
		if skill_index < _skill_lock_icons.size():
			_skill_lock_icons[skill_index].visible = false
		var sdef := ClassSkillCatalog.get_skill_def(sid)
		var rar_color: Color = ClassSkillCatalog.RARITY_COLORS.get(str(sdef.get("rarity", "common")), accent)
		var cost := ClassSkillCatalog.get_skill_resource_cost(sid)
		var can_afford := _resource_current + 0.001 >= cost
		overlay.position = icon.position
		overlay.size = icon.size
		overlay.color = Color(0.02, 0.015, 0.035, 0.56 if on_cooldown else 0.34)
		overlay.visible = on_cooldown or not can_afford
		icon.modulate = Color(0.56, 0.54, 0.60, 1.0) if on_cooldown else (Color(0.68, 0.56, 0.62, 1.0) if not can_afford else Color.WHITE)
		_skill_slots[skill_index].color = Color("140d16")
		if skill_index < _skill_cost_labels.size():
			_skill_cost_labels[skill_index].visible = cost > 0.0
			_skill_cost_labels[skill_index].text = "%d" % roundi(cost)
			_skill_cost_labels[skill_index].add_theme_color_override(
				"font_color",
				_resource_color.lightened(0.28) if can_afford else Color("ff6274")
			)
		if outline != null:
			var frac := clampf(remaining / max_cd, 0.0, 1.0) if on_cooldown else 0.0
			outline.unlocked = true
			outline.on_cooldown = on_cooldown
			outline.ready_progress = 1.0 - frac if on_cooldown else 1.0
			outline.outline_color = rar_color if can_afford else Color("783644")
			outline.queue_redraw()
		if on_cooldown:
			_skill_cooldown_labels[skill_index].visible = true
			_skill_cooldown_labels[skill_index].add_theme_font_size_override("font_size", maxi(12, roundi(17.0 * s)))
			_skill_cooldown_labels[skill_index].add_theme_color_override("font_color", Color("fff3db"))
			_skill_cooldown_labels[skill_index].text = (
				"%.1f" % maxf(0.1, remaining) if remaining < 1.0 else str(ceili(remaining))
			)
		else:
			_skill_cooldown_labels[skill_index].visible = false
			_skill_cooldown_labels[skill_index].text = ""


func _layout_skill_bar(viewport_size: Vector2, scale_factor: float) -> void:
	if _skill_bar == null:
		return
	var slot_size := 62.0 * scale_factor
	var gap := 16.0 * scale_factor
	var pad_x := 18.0 * scale_factor
	var pad_top := 14.0 * scale_factor
	var name_height := 16.0 * scale_factor
	var pad_bottom := 10.0 * scale_factor
	var inner_width := slot_size * 3.0 + gap * 2.0
	var total_width := inner_width + pad_x * 2.0
	var total_height := pad_top + slot_size + name_height + pad_bottom
	_skill_bar.position = Vector2((viewport_size.x - total_width) * 0.5, viewport_size.y - total_height - 14.0 * scale_factor)
	_skill_bar.size = Vector2(total_width, total_height)
	if _skill_bar_frame != null:
		_skill_bar_frame.position = Vector2.ZERO
		_skill_bar_frame.size = _skill_bar.size
	if _cast_panel != null:
		var cast_w := total_width * 0.88
		var cast_h := 20.0 * scale_factor
		_cast_panel.position = Vector2((total_width - cast_w) * 0.5, -cast_h - 6.0 * scale_factor)
		_cast_panel.size = Vector2(cast_w, cast_h)
		_cast_track.position = Vector2(4.0, 4.0) * scale_factor
		_cast_track.size = Vector2(cast_w - 8.0 * scale_factor, cast_h - 8.0 * scale_factor)
		_cast_fill.position = _cast_track.position
		_cast_fill.size = Vector2(0.0, _cast_track.size.y)
		_cast_label.position = Vector2(4.0 * scale_factor, 1.0 * scale_factor)
		_cast_label.size = Vector2(cast_w - 8.0 * scale_factor, cast_h - 2.0 * scale_factor)
		_cast_label.add_theme_font_size_override("font_size", maxi(8, roundi(9.5 * scale_factor)))
		_refresh_skill_cast_bar()
	for skill_index in range(_skill_icons.size()):
		var slot := _skill_slots[skill_index]
		var slot_x := pad_x + float(skill_index) * (slot_size + gap)
		slot.position = Vector2(slot_x, pad_top)
		slot.size = Vector2(slot_size, slot_size)
		var inset := 3.0 * scale_factor
		_skill_icons[skill_index].position = Vector2.ONE * inset
		_skill_icons[skill_index].size = Vector2.ONE * (slot_size - inset * 2.0)
		_skill_cooldown_overlays[skill_index].position = _skill_icons[skill_index].position
		_skill_cooldown_overlays[skill_index].size = _skill_icons[skill_index].size
		if skill_index < _skill_outline_indicators.size():
			_skill_outline_indicators[skill_index].position = Vector2.ZERO
			_skill_outline_indicators[skill_index].size = Vector2(slot_size, slot_size)
			_skill_outline_indicators[skill_index].border_width = maxf(2.0, 2.8 * scale_factor)
			_skill_outline_indicators[skill_index].queue_redraw()
		if skill_index < _skill_lock_icons.size():
			var l_size := slot_size * 0.46
			_skill_lock_icons[skill_index].position = Vector2((slot_size - l_size) * 0.5, (slot_size - l_size) * 0.52)
			_skill_lock_icons[skill_index].size = Vector2(l_size, l_size)
		if skill_index < _skill_ready_flashes.size():
			_skill_ready_flashes[skill_index].position = _skill_icons[skill_index].position
			_skill_ready_flashes[skill_index].size = _skill_icons[skill_index].size
		var badge_size := Vector2(18.0 * scale_factor, 18.0 * scale_factor)
		var badge_pos := Vector2(-4.0 * scale_factor, -5.0 * scale_factor)
		if skill_index < _skill_key_badges.size():
			_skill_key_badges[skill_index].position = badge_pos
			_skill_key_badges[skill_index].size = badge_size
		_skill_key_labels[skill_index].position = badge_pos
		_skill_key_labels[skill_index].size = badge_size
		_skill_key_labels[skill_index].add_theme_font_size_override("font_size", maxi(9, roundi(10.5 * scale_factor)))
		_skill_cooldown_labels[skill_index].position = Vector2.ZERO
		_skill_cooldown_labels[skill_index].size = Vector2(slot_size, slot_size)
		_skill_cooldown_labels[skill_index].add_theme_font_size_override("font_size", maxi(12, roundi(17.0 * scale_factor)))
		if skill_index < _skill_cost_labels.size():
			_skill_cost_labels[skill_index].position = Vector2(2.0 * scale_factor, slot_size - 15.0 * scale_factor)
			_skill_cost_labels[skill_index].size = Vector2(slot_size - 5.0 * scale_factor, 14.0 * scale_factor)
			_skill_cost_labels[skill_index].add_theme_font_size_override("font_size", maxi(8, roundi(9.5 * scale_factor)))
		if skill_index < _skill_name_labels.size():
			_skill_name_labels[skill_index].position = Vector2(slot_x - 5.0 * scale_factor, pad_top + slot_size + 3.0 * scale_factor)
			_skill_name_labels[skill_index].size = Vector2(slot_size + 10.0 * scale_factor, name_height)
			_skill_name_labels[skill_index].add_theme_font_size_override("font_size", maxi(7, roundi(8.5 * scale_factor)))
		if skill_index < _skill_buttons.size():
			_skill_buttons[skill_index].position = Vector2.ZERO
			_skill_buttons[skill_index].size = Vector2(slot_size, slot_size)
	_update_skill_cooldown_visuals()


func _layout_floor_transition(viewport_size: Vector2) -> void:
	if _floor_transition != null:
		_floor_transition.apply_layout(viewport_size)


func _create_nine_patch(
	node_name: String,
	texture: Texture2D,
	margin_left: int,
	margin_top: int,
	margin_right: int,
	margin_bottom: int
) -> NinePatchRect:
	var patch := NinePatchRect.new()
	patch.name = node_name
	patch.texture = texture
	patch.patch_margin_left = margin_left
	patch.patch_margin_top = margin_top
	patch.patch_margin_right = margin_right
	patch.patch_margin_bottom = margin_bottom
	patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return patch


func _make_pill_stylebox(modulate_color: Color, pad_x: float, pad_y: float) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = HUD_INFO_PILL
	style.texture_margin_left = 18.0
	style.texture_margin_top = 14.0
	style.texture_margin_right = 18.0
	style.texture_margin_bottom = 14.0
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	style.modulate_color = modulate_color
	return style


func _apply_label_shadow(label: Label, shadow_color: Color, offset: int) -> void:
	label.add_theme_color_override("font_shadow_color", shadow_color)
	label.add_theme_constant_override("shadow_offset_x", offset)
	label.add_theme_constant_override("shadow_offset_y", offset)


func _create_hud_value(
	node_name: String,
	text: String,
	font_size: int,
	color: Color
) -> Label:
	var value := _label(text, Vector2.ZERO, Vector2.ZERO, font_size, color)
	value.name = node_name
	return value


func _label(text: String, position: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = position
	label.size = dimensions
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


class SkillOutlineIndicator extends Control:
	var unlocked: bool = false
	var on_cooldown: bool = false
	var ready_progress: float = 1.0
	var outline_color: Color = Color("ff4c64")
	var flash_alpha: float = 0.0
	var border_width: float = 2.6

	func _draw() -> void:
		if size.x <= 4.0 or size.y <= 4.0:
			return
		var half_w := border_width * 0.5
		var rect := Rect2(
			Vector2(half_w, half_w),
			Vector2(maxf(2.0, size.x - border_width), maxf(2.0, size.y - border_width))
		)

		if not unlocked:
			draw_rect(rect, outline_color, false, maxf(1.5, border_width * 0.72), true)
			return

		if on_cooldown:
			# Recessed dark iron track around the full skill outline
			draw_rect(rect, Color(0.08, 0.05, 0.08, 0.94), false, border_width, true)
			# Cooldown recharge sweep directly along the perimeter outline
			_draw_perimeter_progress(rect, clampf(ready_progress, 0.0, 1.0))
		else:
			# Crisp glowing outline when skill is ready (no cooldown timer/overlay)
			var glow_col := Color(outline_color.r, outline_color.g, outline_color.b, 0.34)
			draw_rect(rect, glow_col, false, border_width + 2.2, true)
			draw_rect(rect, outline_color, false, border_width, true)
			_draw_corner_accents(rect, outline_color.lightened(0.32))

		if flash_alpha > 0.01:
			var flash_col := Color(1.0, 0.92, 0.68, flash_alpha)
			draw_rect(rect, flash_col, false, border_width + 2.6, true)

	func _draw_perimeter_progress(rect: Rect2, progress: float) -> void:
		if progress <= 0.001:
			return
		var top_mid := Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y)
		var top_right := Vector2(rect.end.x, rect.position.y)
		var bot_right := Vector2(rect.end.x, rect.end.y)
		var bot_left := Vector2(rect.position.x, rect.end.y)
		var top_left := Vector2(rect.position.x, rect.position.y)
		var segments: Array = [
			[top_mid, top_right],
			[top_right, bot_right],
			[bot_right, bot_left],
			[bot_left, top_left],
			[top_left, top_mid],
		]
		var perimeter := 2.0 * (rect.size.x + rect.size.y)
		var remaining_dist := perimeter * progress
		var bloom_col := Color(outline_color.r, outline_color.g, outline_color.b, 0.36)
		var core_col := outline_color.lightened(0.22)
		var tip := top_mid
		for seg in segments:
			if remaining_dist <= 0.0:
				break
			var a: Vector2 = seg[0]
			var b: Vector2 = seg[1]
			var seg_len := a.distance_to(b)
			if seg_len <= 0.001:
				continue
			var end_pt := b if remaining_dist >= seg_len else a.lerp(b, remaining_dist / seg_len)
			draw_line(a, end_pt, bloom_col, border_width + 2.4, true)
			draw_line(a, end_pt, core_col, border_width, true)
			tip = end_pt
			remaining_dist -= seg_len
		draw_circle(tip, maxf(2.0, border_width * 0.85), Color("fff4dc"))

	func _draw_corner_accents(rect: Rect2, accent_col: Color) -> void:
		var tick := minf(7.0, rect.size.x * 0.14)
		var w := maxf(1.4, border_width * 0.72)
		# Top-right
		draw_line(Vector2(rect.end.x - tick, rect.position.y), Vector2(rect.end.x, rect.position.y), accent_col, w, true)
		draw_line(Vector2(rect.end.x, rect.position.y), Vector2(rect.end.x, rect.position.y + tick), accent_col, w, true)
		# Bottom-right
		draw_line(Vector2(rect.end.x, rect.end.y - tick), Vector2(rect.end.x, rect.end.y), accent_col, w, true)
		draw_line(Vector2(rect.end.x - tick, rect.end.y), Vector2(rect.end.x, rect.end.y), accent_col, w, true)
		# Bottom-left
		draw_line(Vector2(rect.position.x, rect.end.y - tick), Vector2(rect.position.x, rect.end.y), accent_col, w, true)
		draw_line(Vector2(rect.position.x, rect.end.y), Vector2(rect.position.x + tick, rect.end.y), accent_col, w, true)
