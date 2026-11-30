extends CanvasLayer

const TOP_HUD_ART := preload("res://ASSETS/UI ASSETS/Top HUD@2x.png")
const WEAPON_ICON_ATLAS := preload("res://ASSETS/WEAPON ASSETS/Asset 16 — Weapon inventory icons.png")
const SKILL_ICON_ATLAS := preload("res://ASSETS/SKILL ASSETS/SKILL ICONS.jpg")
const TOP_HUD_REGION := Rect2(0.0, 0.0, 2548.0, 246.0)
const TOP_HUD_LOW_HEALTH_REGION := Rect2(0.0, 366.0, 2548.0, 246.0)
const WEAPON_ICON_REGIONS := {
	&"dungeon_edge": Rect2(0.0, 0.0, 887.0, 887.0),
	&"warden_crossbow": Rect2(887.0, 0.0, 887.0, 887.0),
}
const HUD_BACKGROUND_COLOR := Color("080508")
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
var _floor_number_label: Label
var _floor_name_label: Label
var _room_number_label: Label
var _floor_number_backdrop: ColorRect
var _floor_name_backdrop: ColorRect
var _room_number_backdrop: ColorRect
var _zone_status_label: Label
var _zone_status_backdrop: ColorRect
var _weapon_label: Label
var _weapon_name_backdrop: ColorRect
var _weapon_icon: TextureRect
var _weapon_icon_backdrop: ColorRect
var _skill_bar: Control
var _skill_bar_frame: Panel
var _skill_slots: Array[ColorRect] = []
var _skill_icons: Array[TextureRect] = []
var _skill_cooldown_overlays: Array[ColorRect] = []
var _skill_cooldown_labels: Array[Label] = []
var _skill_key_labels: Array[Label] = []
var _skill_key_badges: Array[Panel] = []
var _skill_name_labels: Array[Label] = []
var _skill_ready_flashes: Array[ColorRect] = []
var _skill_buttons: Array[Button] = []
var _active_weapon_id: StringName = &"dungeon_edge"
var _skill_cooldowns_by_weapon: Dictionary = {
	&"dungeon_edge": [0.0, 0.0, 0.0],
	&"warden_crossbow": [0.0, 0.0, 0.0],
}
var _skill_max_cooldowns_by_weapon: Dictionary = {
	&"dungeon_edge": [1.4, 7.0, 10.0],
	&"warden_crossbow": [2.4, 7.0, 12.0],
}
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
var _top_hud_art: TextureRect
var _top_hud_atlas: AtlasTexture
var _health_track: Polygon2D
var _health_chip_segments: Array[ColorRect] = []
var _health_segments: Array[ColorRect] = []
var _health_segment_width := 0.0
var _health_value_backdrop: ColorRect
var _points_value_backdrop: ColorRect
var _boss_track: ColorRect
var _health_ratio := 1.0
var _health_chip_ratio := 1.0
var _previous_health := -1
var _previous_points := -1
var _boss_health_ratio := 1.0
var _boss_chip_ratio := 1.0
var _zone_status_seconds_remaining := 0.0
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _vignette_edges: Array[ColorRect] = []
var _damage_flash_alpha := 0.0
var _heal_flash_alpha := 0.0
var _low_health_pulse_time := 0.0
var _low_health_active := false

@onready var _floor_transition := $UI/Screen/FloorTransition as FloorCutsceneController


func _ready() -> void:
	layer = 2
	_screen = $UI/Screen as Control
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floor_transition.visible = false

	_build_screen_vignette()

	_hud_root = Control.new()
	_hud_root.position = Vector2.ZERO
	_hud_root.size = Vector2(1280, 112)
	_hud_root.name = "HudRoot"
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_hud_root)
	_top_hud_art = _create_top_hud_art()
	_top_hud_art.name = "TopHudArtwork"
	_hud_root.add_child(_top_hud_art)

	_floor_number_backdrop = _create_hud_backdrop("FloorNumberBackdrop")
	_hud_root.add_child(_floor_number_backdrop)
	_floor_name_backdrop = _create_hud_backdrop("FloorNameBackdrop")
	_hud_root.add_child(_floor_name_backdrop)
	_room_number_backdrop = _create_hud_backdrop("RoomNumberBackdrop")
	_hud_root.add_child(_room_number_backdrop)
	_weapon_name_backdrop = _create_hud_backdrop("WeaponNameBackdrop")
	_hud_root.add_child(_weapon_name_backdrop)
	_health_value_backdrop = _create_hud_backdrop("HealthValueBackdrop")
	_hud_root.add_child(_health_value_backdrop)
	_points_value_backdrop = _create_hud_backdrop("ScrapValueBackdrop")
	_hud_root.add_child(_points_value_backdrop)

	_floor_number_label = _create_hud_value("FloorNumber", "01", 20, Color("f2edf0"))
	_hud_root.add_child(_floor_number_label)
	_floor_name_label = _create_hud_value("FloorName", "UPPER\nDUNGEON", 14, Color("f2edf0"))
	_floor_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_root.add_child(_floor_name_label)
	_room_number_label = _create_hud_value("RoomNumber", "01/02", 12, Color("d1c9cf"))
	_room_number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hud_root.add_child(_room_number_label)

	_zone_status_backdrop = ColorRect.new()
	_zone_status_backdrop.name = "ZoneStatusBackdrop"
	_zone_status_backdrop.color = HUD_BACKGROUND_COLOR
	_zone_status_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zone_status_backdrop.visible = false
	_hud_root.add_child(_zone_status_backdrop)
	_zone_status_label = _create_hud_value("ZoneStatus", "", 13, Color("f1e9ed"))
	_zone_status_label.visible = false
	_hud_root.add_child(_zone_status_label)

	_weapon_icon_backdrop = _create_hud_backdrop("WeaponIconBackdrop")
	_hud_root.add_child(_weapon_icon_backdrop)

	_pause_button = Button.new()
	_pause_button.name = "PauseButton"
	_pause_button.text = ""
	_pause_button.tooltip_text = "Pause the run (ESC / P)"
	var pause_normal := StyleBoxEmpty.new()
	var pause_hover := StyleBoxFlat.new()
	pause_hover.bg_color = Color(1.0, 0.32, 0.42, 0.14)
	pause_hover.border_color = Color("ff5366")
	pause_hover.set_border_width_all(1)
	pause_hover.set_corner_radius_all(3)
	var pause_pressed_style := StyleBoxFlat.new()
	pause_pressed_style.bg_color = Color(1.0, 0.32, 0.42, 0.28)
	pause_pressed_style.border_color = Color("ff7888")
	pause_pressed_style.set_border_width_all(1)
	pause_pressed_style.set_corner_radius_all(3)
	_pause_button.add_theme_stylebox_override("normal", pause_normal)
	_pause_button.add_theme_stylebox_override("hover", pause_hover)
	_pause_button.add_theme_stylebox_override("pressed", pause_pressed_style)
	_pause_button.add_theme_stylebox_override("focus", pause_normal)
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	_hud_root.add_child(_pause_button)

	_health_track = Polygon2D.new()
	_health_track.name = "HealthTrack"
	_health_track.color = Color("260d13")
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

	_health_label = _create_hud_value("HealthValue", "100 / 100", 18, Color("eee9ec"))
	_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_root.add_child(_health_label)
	_points_label = _create_hud_value("ScrapValue", "0", 28, Color("ffd28d"))
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_root.add_child(_points_label)

	_weapon_label = _create_hud_value("WeaponName", "DUNGEON EDGE", 12, Color("e8dfe4"))
	_hud_root.add_child(_weapon_label)
	_weapon_icon = TextureRect.new()
	_weapon_icon.name = "WeaponIcon"
	_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weapon_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_weapon_icon)

	_build_toast_banner()
	_build_boss_health_panel()

	_touch_controls = TouchControls.new()
	_touch_controls.name = "TouchControls"
	_screen.add_child(_touch_controls)
	_touch_controls.attack_pressed.connect(func() -> void: attack_pressed.emit())
	_touch_controls.weapon_switch_pressed.connect(func() -> void: weapon_switch_pressed.emit())
	_touch_controls.dodge_pressed.connect(func() -> void: dodge_pressed.emit())
	_touch_controls.interact_pressed.connect(func() -> void: interact_pressed.emit())

	_build_skill_bar()

	get_viewport().size_changed.connect(_apply_responsive_layout)
	_apply_responsive_layout()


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
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.018, 0.028, 0.92)
	style.border_color = Color("b63d52")
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_width_left = 3
	style.border_width_right = 3
	style.set_corner_radius_all(2)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	style.shadow_size = 8
	_toast_panel.add_theme_stylebox_override("panel", style)
	_screen.add_child(_toast_panel)
	_toast_label = _label("", Vector2.ZERO, Vector2(420, 26), 13, Color("fff0de"))
	_toast_label.name = "ToastText"
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)


func _build_boss_health_panel() -> void:
	_boss_panel = PanelContainer.new()
	_boss_panel.name = "BossHealth"
	_boss_panel.position = Vector2(390, 104)
	_boss_panel.size = Vector2(500, 62)
	_boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_panel.visible = false
	var boss_style := StyleBoxFlat.new()
	boss_style.bg_color = Color(0.032, 0.014, 0.024, 0.96)
	boss_style.border_color = Color("99384d")
	boss_style.set_border_width_all(2)
	boss_style.set_corner_radius_all(3)
	boss_style.shadow_color = Color(0.0, 0.0, 0.0, 0.78)
	boss_style.shadow_size = 12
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
	_boss_track.position = Vector2(12, 34)
	_boss_track.size = Vector2(476, 16)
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
	_boss_label = _label("", Vector2(12, 5), Vector2(476, 24), 14, Color("fbe3ec"))
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_boss_label.add_theme_constant_override("shadow_offset_x", 1)
	_boss_label.add_theme_constant_override("shadow_offset_y", 1)
	boss_content.add_child(_boss_label)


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

		var ready_flash := ColorRect.new()
		ready_flash.name = "ReadyFlash"
		ready_flash.color = Color(1.0, 0.85, 0.55, 0.0)
		ready_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(ready_flash)
		_skill_ready_flashes.append(ready_flash)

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
		key_label.add_theme_color_override("font_shadow_color", Color("160f19"))
		key_label.add_theme_constant_override("shadow_offset_x", 1)
		key_label.add_theme_constant_override("shadow_offset_y", 1)
		slot.add_child(key_label)
		_skill_key_labels.append(key_label)

		var cooldown_label := _label("", Vector2.ZERO, Vector2.ZERO, 16, Color("fff3db"))
		cooldown_label.name = "CooldownLabel"
		cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cooldown_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
		cooldown_label.add_theme_constant_override("shadow_offset_x", 1)
		cooldown_label.add_theme_constant_override("shadow_offset_y", 1)
		cooldown_label.visible = false
		slot.add_child(cooldown_label)
		_skill_cooldown_labels.append(cooldown_label)

		var name_label := _label("", Vector2.ZERO, Vector2.ZERO, 9, Color("d8c6ce"))
		name_label.name = "SkillName"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
		name_label.add_theme_constant_override("shadow_offset_x", 1)
		name_label.add_theme_constant_override("shadow_offset_y", 1)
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
	var accent: Color = SKILL_SLOT_ACCENTS.get(_active_weapon_id, Color("ff4c64"))
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.032, 0.018, 0.030, 0.88)
	frame_style.border_color = accent.darkened(0.35)
	frame_style.border_width_top = 2
	frame_style.border_width_bottom = 1
	frame_style.border_width_left = 1
	frame_style.border_width_right = 1
	frame_style.set_corner_radius_all(4)
	frame_style.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	frame_style.shadow_size = 10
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
	if _top_hud_atlas != null:
		_top_hud_atlas.region = TOP_HUD_LOW_HEALTH_REGION if low_health else TOP_HUD_REGION
	_health_track.color = Color("4b1721") if low_health else Color("260d13")
	for segment in _health_segments:
		segment.color = Color("ff687b") if low_health else Color("ed3e53")
	_health_label.add_theme_color_override(
		"font_color",
		Color("ff7588") if low_health else Color("eee9ec")
	)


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
			_floor_number_label.text = floor_parts[0].trim_prefix("FLOOR ")
			_floor_name_label.text = parts[1].to_upper()
			_room_number_label.text = "%s/%s" % [
				room_parts[0].trim_prefix("ROOM "),
				room_parts[1],
			]
			_zone_status_backdrop.visible = false
			_zone_status_label.visible = false
			return
	_zone_status_backdrop.visible = true
	_zone_status_label.visible = true
	_zone_status_label.text = title.to_upper()
	_show_combat_toast(title.to_upper(), 2.4)


func show_zone_message(title: String) -> void:
	set_zone(title)
	_zone_status_seconds_remaining = 2.0


func _show_combat_toast(message: String, duration: float) -> void:
	if _toast_panel == null or _toast_label == null:
		return
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_toast_label.text = message
	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0
	_layout_toast_banner(get_viewport().get_visible_rect().size)
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)
	_toast_tween.tween_interval(maxf(0.4, duration - 0.4))
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.24)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _process(delta: float) -> void:
	if _zone_status_seconds_remaining > 0.0:
		_zone_status_seconds_remaining = maxf(0.0, _zone_status_seconds_remaining - delta)
		if _zone_status_seconds_remaining == 0.0:
			_zone_status_backdrop.visible = false
			_zone_status_label.visible = false

	# Smoothly drain player & boss damage-chip bars
	if _health_chip_ratio > _health_ratio:
		_health_chip_ratio = maxf(_health_ratio, _health_chip_ratio - delta * 0.55)
		_update_health_segments()
	if _boss_panel != null and _boss_panel.visible and _boss_chip_ratio > _boss_health_ratio:
		_boss_chip_ratio = maxf(_boss_health_ratio, _boss_chip_ratio - delta * 0.45)
		_boss_chip_fill.size.x = _boss_track.size.x * _boss_chip_ratio

	# Smooth real-time skill cooldown sweeps on the active weapon bar
	var active_cooldowns: Array = _skill_cooldowns_by_weapon.get(_active_weapon_id, [0.0, 0.0, 0.0])
	var needs_skill_refresh := false
	for skill_index in range(mini(active_cooldowns.size(), _skill_icons.size())):
		var current_cd := float(active_cooldowns[skill_index])
		if current_cd > 0.0:
			var next_cd := maxf(0.0, current_cd - delta)
			active_cooldowns[skill_index] = next_cd
			needs_skill_refresh = true
			if next_cd == 0.0:
				_trigger_skill_ready_flash(skill_index)
	if needs_skill_refresh:
		_skill_cooldowns_by_weapon[_active_weapon_id] = active_cooldowns
		_update_skill_cooldown_visuals()

	# Fade damage/heal vignette flashes and low-health heartbeat edge pulse
	if _damage_flash_alpha > 0.0:
		_damage_flash_alpha = maxf(0.0, _damage_flash_alpha - delta * 1.45)
	if _heal_flash_alpha > 0.0:
		_heal_flash_alpha = maxf(0.0, _heal_flash_alpha - delta * 0.95)
	var vignette_color := Color(0.85, 0.10, 0.20, 0.0)
	if _low_health_active:
		_low_health_pulse_time += delta * 4.2
		var pulse := 0.10 + (sin(_low_health_pulse_time) * 0.5 + 0.5) * 0.16
		vignette_color = Color(0.88, 0.08, 0.18, maxf(pulse, _damage_flash_alpha))
	elif _damage_flash_alpha > 0.0:
		vignette_color = Color(0.92, 0.12, 0.22, _damage_flash_alpha)
	elif _heal_flash_alpha > 0.0:
		vignette_color = Color(0.22, 0.85, 0.62, _heal_flash_alpha)
	for edge in _vignette_edges:
		edge.color = vignette_color


func _trigger_skill_ready_flash(skill_index: int) -> void:
	if skill_index < 0 or skill_index >= _skill_ready_flashes.size():
		return
	var flash := _skill_ready_flashes[skill_index]
	flash.color = Color(1.0, 0.86, 0.56, 0.55)
	var tween := create_tween()
	tween.tween_property(flash, "color:a", 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _update_points_font_size() -> void:
	var scale_factor := get_viewport().get_visible_rect().size.x / 1280.0
	var point_count_length := maxf(float(_points_label.text.length()), 2.0)
	var font_size := minf(28.0, 74.0 / point_count_length) * scale_factor
	_points_label.add_theme_font_size_override("font_size", maxi(14, roundi(font_size)))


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


func set_weapon(display_name: String, weapon_id: StringName) -> void:
	_active_weapon_id = weapon_id
	if _weapon_label != null:
		_weapon_label.text = display_name.to_upper()
		_weapon_label.add_theme_color_override(
			"font_color",
			Color("a7f4de") if weapon_id == &"warden_crossbow" else Color("f3dde2")
		)
	if _weapon_icon != null:
		var icon_texture := AtlasTexture.new()
		icon_texture.atlas = WEAPON_ICON_ATLAS
		icon_texture.region = WEAPON_ICON_REGIONS.get(weapon_id, WEAPON_ICON_REGIONS[&"dungeon_edge"])
		_weapon_icon.texture = icon_texture
	if _touch_controls != null:
		_touch_controls.set_weapon(weapon_id)
	_update_skill_bar_theme()
	_update_skill_slots()


func set_skill_state(weapon_id: StringName, cooldowns: Array[float]) -> void:
	_skill_cooldowns_by_weapon[weapon_id] = cooldowns.duplicate()
	var definitions := RunnerController.get_skill_definitions(weapon_id)
	var max_cds: Array[float] = []
	for definition in definitions:
		max_cds.append(maxf(0.1, float(definition.get("cooldown", 1.0))))
	if not max_cds.is_empty():
		_skill_max_cooldowns_by_weapon[weapon_id] = max_cds
	if weapon_id == _active_weapon_id:
		_update_skill_slots()


func get_touch_controls() -> TouchControls:
	return _touch_controls


func _apply_responsive_layout() -> void:
	if _screen == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var scale_factor := viewport_size.x / 1280.0
	var top_height := viewport_size.x * TOP_HUD_REGION.size.y / TOP_HUD_REGION.size.x
	_hud_root.size = viewport_size
	_top_hud_art.size = Vector2(viewport_size.x, top_height)

	# Layout screen-edge vignette bars
	var edge_thickness := maxf(10.0, 22.0 * scale_factor)
	if _vignette_edges.size() == 4:
		_vignette_edges[0].position = Vector2.ZERO
		_vignette_edges[0].size = Vector2(viewport_size.x, edge_thickness)
		_vignette_edges[1].position = Vector2(0.0, viewport_size.y - edge_thickness)
		_vignette_edges[1].size = Vector2(viewport_size.x, edge_thickness)
		_vignette_edges[2].position = Vector2(0.0, edge_thickness)
		_vignette_edges[2].size = Vector2(edge_thickness, maxf(0.0, viewport_size.y - edge_thickness * 2.0))
		_vignette_edges[3].position = Vector2(viewport_size.x - edge_thickness, edge_thickness)
		_vignette_edges[3].size = Vector2(edge_thickness, maxf(0.0, viewport_size.y - edge_thickness * 2.0))

	_floor_number_backdrop.position = Vector2(76.0, 17.0) * scale_factor
	_floor_number_backdrop.size = Vector2(28.0, 28.0) * scale_factor
	_floor_number_label.position = Vector2(77.0, 17.0) * scale_factor
	_floor_number_label.size = Vector2(26.0, 28.0) * scale_factor
	_floor_number_label.add_theme_font_size_override("font_size", roundi(20.0 * scale_factor))
	_floor_name_backdrop.position = Vector2(151.0, 8.0) * scale_factor
	_floor_name_backdrop.size = Vector2(87.0, 46.0) * scale_factor
	_floor_name_label.position = Vector2(153.0, 9.0) * scale_factor
	_floor_name_label.size = Vector2(83.0, 44.0) * scale_factor
	_floor_name_label.add_theme_font_size_override("font_size", maxi(10, roundi(14.0 * scale_factor)))
	_room_number_backdrop.position = Vector2(386.0, 22.0) * scale_factor
	_room_number_backdrop.size = Vector2(39.0, 23.0) * scale_factor
	_room_number_label.position = Vector2(387.0, 22.0) * scale_factor
	_room_number_label.size = Vector2(38.0, 23.0) * scale_factor
	_room_number_label.add_theme_font_size_override("font_size", maxi(9, roundi(12.0 * scale_factor)))
	_zone_status_backdrop.position = Vector2(25.0, 12.0) * scale_factor
	_zone_status_backdrop.size = Vector2(411.0, 44.0) * scale_factor
	_zone_status_label.position = Vector2(30.0, 13.0) * scale_factor
	_zone_status_label.size = Vector2(401.0, 42.0) * scale_factor
	_zone_status_label.add_theme_font_size_override("font_size", maxi(10, roundi(13.0 * scale_factor)))
	_weapon_icon_backdrop.position = Vector2(27.0, 58.0) * scale_factor
	_weapon_icon_backdrop.size = Vector2(33.0, 32.0) * scale_factor
	_weapon_icon.position = Vector2(29.0, 60.0) * scale_factor
	_weapon_icon.size = Vector2(29.0, 28.0) * scale_factor
	_weapon_name_backdrop.position = Vector2(64.0, 58.0) * scale_factor
	_weapon_name_backdrop.size = Vector2(360.0, 32.0) * scale_factor
	_weapon_label.position = Vector2(136.0, 64.0) * scale_factor
	_weapon_label.size = Vector2(270.0, 23.0) * scale_factor
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_weapon_label.add_theme_font_size_override("font_size", maxi(1, roundi(12.0 * scale_factor)))
	_health_value_backdrop.position = Vector2(807.0, 20.0) * scale_factor
	_health_value_backdrop.size = Vector2(105.0, 34.0) * scale_factor
	_health_label.position = Vector2(808.0, 20.0) * scale_factor
	_health_label.size = Vector2(103.0, 34.0) * scale_factor
	_health_label.add_theme_font_size_override("font_size", maxi(12, roundi(18.0 * scale_factor)))
	_points_value_backdrop.position = Vector2(1117.0, 53.0) * scale_factor
	_points_value_backdrop.size = Vector2(47.0, 43.0) * scale_factor
	_points_label.position = Vector2(1117.0, 53.0) * scale_factor
	_points_label.size = Vector2(47.0, 43.0) * scale_factor
	_update_points_font_size()

	var bar_scale := scale_factor
	_health_track.polygon = PackedVector2Array([
		Vector2(510.0, 80.0) * bar_scale,
		Vector2(519.0, 64.0) * bar_scale,
		Vector2(917.0, 64.0) * bar_scale,
		Vector2(927.0, 80.0) * bar_scale,
		Vector2(917.0, 96.0) * bar_scale,
		Vector2(519.0, 96.0) * bar_scale,
	])
	var segment_gap := 2.0 * bar_scale
	_health_segment_width = (402.0 * bar_scale - segment_gap * 9.0) / 10.0
	for index in range(_health_segments.size()):
		var seg_pos := Vector2(
			516.0 * bar_scale + float(index) * (_health_segment_width + segment_gap),
			66.0 * bar_scale
		)
		var seg_size := Vector2(_health_segment_width, 28.0 * bar_scale)
		_health_segments[index].position = seg_pos
		_health_segments[index].size = seg_size
		if index < _health_chip_segments.size():
			_health_chip_segments[index].position = seg_pos
			_health_chip_segments[index].size = seg_size
	_update_health_segments()

	_pause_button.position = Vector2(1194.0, 25.0) * scale_factor
	_pause_button.size = Vector2(62.0, 70.0) * scale_factor

	_boss_panel.position = Vector2((viewport_size.x - 520.0 * scale_factor) * 0.5, top_height + 10.0 * scale_factor)
	_boss_panel.size = Vector2(520.0 * scale_factor, 62.0 * scale_factor)
	var boss_pad := 12.0 * scale_factor
	_boss_accent_rule.position = Vector2.ZERO
	_boss_accent_rule.size = Vector2(_boss_panel.size.x, maxf(2.0, 3.0 * scale_factor))
	_boss_track.position = Vector2(boss_pad, 34.0 * scale_factor)
	_boss_track.size = Vector2(_boss_panel.size.x - boss_pad * 2.0, 16.0 * scale_factor)
	_boss_chip_fill.position = _boss_track.position
	_boss_chip_fill.size = Vector2(_boss_track.size.x * _boss_chip_ratio, _boss_track.size.y)
	_boss_fill.position = _boss_track.position
	_boss_fill.size = Vector2(_boss_track.size.x * _boss_health_ratio, _boss_track.size.y)
	for tick_index in range(_boss_ticks.size()):
		var frac := float(tick_index + 1) / float(_boss_ticks.size() + 1)
		_boss_ticks[tick_index].position = Vector2(_boss_track.position.x + _boss_track.size.x * frac, _boss_track.position.y)
		_boss_ticks[tick_index].size = Vector2(maxf(1.0, 2.0 * scale_factor), _boss_track.size.y)
	_boss_label.position = Vector2(boss_pad, 6.0 * scale_factor)
	_boss_label.size = Vector2(_boss_panel.size.x - boss_pad * 2.0, 24.0 * scale_factor)
	_boss_label.add_theme_font_size_override("font_size", maxi(11, roundi(14.0 * scale_factor)))

	_layout_toast_banner(viewport_size)
	_touch_controls.queue_redraw()
	_layout_skill_bar(viewport_size, scale_factor)
	_layout_floor_transition(viewport_size)


func _layout_toast_banner(viewport_size: Vector2) -> void:
	if _toast_panel == null:
		return
	var scale_factor := viewport_size.x / 1280.0
	var top_height := viewport_size.x * TOP_HUD_REGION.size.y / TOP_HUD_REGION.size.x
	var toast_width := clampf(440.0 * scale_factor, 280.0, viewport_size.x - 80.0)
	var toast_height := 38.0 * scale_factor
	var boss_offset := 74.0 * scale_factor if (_boss_panel != null and _boss_panel.visible) else 0.0
	_toast_panel.position = Vector2((viewport_size.x - toast_width) * 0.5, top_height + 10.0 * scale_factor + boss_offset)
	_toast_panel.size = Vector2(toast_width, toast_height)
	_toast_label.add_theme_font_size_override("font_size", maxi(10, roundi(13.0 * scale_factor)))


func _update_skill_slots() -> void:
	if _skill_icons.is_empty():
		return
	var definitions := RunnerController.get_skill_definitions(_active_weapon_id)
	var accent: Color = SKILL_SLOT_ACCENTS.get(_active_weapon_id, Color("ff4c64"))
	for skill_index in range(_skill_icons.size()):
		if skill_index >= definitions.size():
			continue
		var definition: Dictionary = definitions[skill_index]
		var icon_texture := AtlasTexture.new()
		icon_texture.atlas = SKILL_ICON_ATLAS
		icon_texture.region = definition["icon"]
		_skill_icons[skill_index].texture = icon_texture
		var slot := _skill_slots[skill_index]
		var skill_name := str(definition["name"])
		slot.tooltip_text = "%s (Key %d)" % [skill_name, skill_index + 1]
		if skill_index < _skill_buttons.size():
			_skill_buttons[skill_index].tooltip_text = slot.tooltip_text
		if skill_index < _skill_name_labels.size():
			_skill_name_labels[skill_index].text = skill_name
		if skill_index < _skill_key_badges.size():
			var badge_style := _skill_key_badges[skill_index].get_theme_stylebox("panel") as StyleBoxFlat
			if badge_style != null:
				badge_style.border_color = accent
	_update_skill_cooldown_visuals()


func _update_skill_cooldown_visuals() -> void:
	if _skill_icons.is_empty():
		return
	var cooldowns: Array = _skill_cooldowns_by_weapon.get(_active_weapon_id, [0.0, 0.0, 0.0])
	var max_cds: Array = _skill_max_cooldowns_by_weapon.get(_active_weapon_id, [1.0, 1.0, 1.0])
	var accent: Color = SKILL_SLOT_ACCENTS.get(_active_weapon_id, Color("ff4c64"))
	for skill_index in range(_skill_icons.size()):
		var remaining := float(cooldowns[skill_index]) if skill_index < cooldowns.size() else 0.0
		var max_cd := maxf(0.1, float(max_cds[skill_index]) if skill_index < max_cds.size() else 1.0)
		var on_cooldown := remaining > 0.0
		var overlay := _skill_cooldown_overlays[skill_index]
		var icon := _skill_icons[skill_index]
		overlay.visible = on_cooldown
		if on_cooldown:
			var frac := clampf(remaining / max_cd, 0.0, 1.0)
			var sweep_h := icon.size.y * frac
			overlay.position = Vector2(icon.position.x, icon.position.y + (icon.size.y - sweep_h))
			overlay.size = Vector2(icon.size.x, sweep_h)
		icon.modulate = Color(0.58, 0.56, 0.62, 1.0) if on_cooldown else Color.WHITE
		_skill_slots[skill_index].color = Color("181018") if on_cooldown else accent.darkened(0.45)
		_skill_cooldown_labels[skill_index].visible = on_cooldown
		if on_cooldown:
			_skill_cooldown_labels[skill_index].text = (
				"%.1f" % remaining if remaining < 1.0 else str(ceili(remaining))
			)
		else:
			_skill_cooldown_labels[skill_index].text = ""


func _layout_skill_bar(viewport_size: Vector2, scale_factor: float) -> void:
	if _skill_bar == null:
		return
	var slot_size := 62.0 * scale_factor
	var gap := 12.0 * scale_factor
	var pad_x := 14.0 * scale_factor
	var pad_top := 10.0 * scale_factor
	var name_height := 16.0 * scale_factor
	var pad_bottom := 8.0 * scale_factor
	var inner_width := slot_size * 3.0 + gap * 2.0
	var total_width := inner_width + pad_x * 2.0
	var total_height := pad_top + slot_size + name_height + pad_bottom
	_skill_bar.position = Vector2((viewport_size.x - total_width) * 0.5, viewport_size.y - total_height - 14.0 * scale_factor)
	_skill_bar.size = Vector2(total_width, total_height)
	if _skill_bar_frame != null:
		_skill_bar_frame.position = Vector2.ZERO
		_skill_bar_frame.size = _skill_bar.size
	for skill_index in range(_skill_icons.size()):
		var slot := _skill_slots[skill_index]
		var slot_x := pad_x + float(skill_index) * (slot_size + gap)
		slot.position = Vector2(slot_x, pad_top)
		slot.size = Vector2(slot_size, slot_size)
		var inset := 2.0 * scale_factor
		_skill_icons[skill_index].position = Vector2.ONE * inset
		_skill_icons[skill_index].size = Vector2.ONE * (slot_size - inset * 2.0)
		_skill_cooldown_overlays[skill_index].position = _skill_icons[skill_index].position
		_skill_cooldown_overlays[skill_index].size = _skill_icons[skill_index].size
		if skill_index < _skill_ready_flashes.size():
			_skill_ready_flashes[skill_index].position = _skill_icons[skill_index].position
			_skill_ready_flashes[skill_index].size = _skill_icons[skill_index].size
		var badge_size := Vector2(18.0 * scale_factor, 18.0 * scale_factor)
		if skill_index < _skill_key_badges.size():
			_skill_key_badges[skill_index].position = Vector2(3.0 * scale_factor, 3.0 * scale_factor)
			_skill_key_badges[skill_index].size = badge_size
		_skill_key_labels[skill_index].position = Vector2(3.0 * scale_factor, 2.0 * scale_factor)
		_skill_key_labels[skill_index].size = badge_size
		_skill_key_labels[skill_index].add_theme_font_size_override("font_size", maxi(9, roundi(11.0 * scale_factor)))
		_skill_cooldown_labels[skill_index].position = Vector2.ZERO
		_skill_cooldown_labels[skill_index].size = Vector2(slot_size, slot_size)
		_skill_cooldown_labels[skill_index].add_theme_font_size_override("font_size", maxi(12, roundi(17.0 * scale_factor)))
		if skill_index < _skill_name_labels.size():
			_skill_name_labels[skill_index].position = Vector2(slot_x - 4.0 * scale_factor, pad_top + slot_size + 2.0 * scale_factor)
			_skill_name_labels[skill_index].size = Vector2(slot_size + 8.0 * scale_factor, name_height)
			_skill_name_labels[skill_index].add_theme_font_size_override("font_size", maxi(7, roundi(8.5 * scale_factor)))
		if skill_index < _skill_buttons.size():
			_skill_buttons[skill_index].position = Vector2.ZERO
			_skill_buttons[skill_index].size = Vector2(slot_size, slot_size)
	_update_skill_cooldown_visuals()


func _layout_floor_transition(viewport_size: Vector2) -> void:
	if _floor_transition != null:
		_floor_transition.apply_layout(viewport_size)


func _create_top_hud_art() -> TextureRect:
	var artwork := TextureRect.new()
	_top_hud_atlas = AtlasTexture.new()
	_top_hud_atlas.atlas = TOP_HUD_ART
	_top_hud_atlas.region = TOP_HUD_REGION
	artwork.texture = _top_hud_atlas
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_SCALE
	artwork.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return artwork


func _create_hud_backdrop(node_name: String) -> ColorRect:
	var backdrop := ColorRect.new()
	backdrop.name = node_name
	backdrop.color = HUD_BACKGROUND_COLOR
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return backdrop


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
