extends Control
class_name TouchControls

signal attack_pressed
signal attack_held_changed(is_held: bool)
signal block_held_changed(is_held: bool)
signal weapon_switch_pressed
signal dodge_pressed
signal interact_pressed
signal target_tapped(screen_position: Vector2)

const JOYSTICK_OUTER_RADIUS := 68.0
const JOYSTICK_TRAVEL_RADIUS := 38.0
const JOYSTICK_HIT_RADIUS := 92.0
const JOYSTICK_RING_REGION := Rect2(32.0, 6.0, 873.0, 841.0)
const JOYSTICK_KNOB_REGION := Rect2(1098.0, 222.0, 491.0, 447.0)

const ACTION_SWORD_REGION := Rect2(250.0, 0.0, 485.0, 499.0)
const ACTION_CROSSBOW_REGION := Rect2(798.0, 0.0, 487.0, 499.0)
const ACTION_DUAL_REGION := Rect2(250.0, 520.0, 485.0, 503.0)
const ACTION_DASH_REGION := Rect2(798.0, 522.0, 489.0, 501.0)

const HEALING_POTION_ICON := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 34 — Healing pickup.png")
const BLOCK_BUTTON_ICON := preload("res://ASSETS/UI ASSETS/HUD/Hud Block Button.png")
const ACTION_KEY_HINTS := {
	"attack": "SPACE",
	"dodge": "SHIFT",
	"interact": "E",
	"block": "RMB",
}

var _movement_finger := -1
var _movement_position := Vector2.ZERO
var _mouse_movement_held := false
var _keyboard_movement := Vector2.ZERO

var _potion_count := 0
var _dash_cooldown_remaining := 0.0
var _dash_cooldown_duration := 3.0
var _attack_cooldown_remaining := 0.0
var _attack_cooldown_duration := 0.54

var _is_tank_class := false
var _is_blocking := false
var _block_stamina := 100.0
var _block_max_stamina := 100.0
var _block_guard_broken := false
var _block_guard_break_remaining := 0.0
var _block_guard_break_duration := 2.4

var _pressed_action := ""
var _hovered_action := ""
var _action_finger := -1
var _joystick_art: Texture2D
var _action_art: Texture2D
var _attack_label := "STRIKE"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joystick_art = load("res://ASSETS/UI ASSETS/Asset 44 — Mobile joystick.png") as Texture2D
	_action_art = load("res://ASSETS/UI ASSETS/Asset 45 — Mobile action buttons.png") as Texture2D
	get_viewport().size_changed.connect(queue_redraw)
	if _joystick_art == null or _action_art == null:
		push_error("Could not load the supplied mobile-control artwork.")


func get_movement_vector() -> Vector2:
	if _movement_finger == -1 and not _mouse_movement_held:
		return Vector2.ZERO
	var center := _joystick_center()
	var travel := maxf(1.0, JOYSTICK_TRAVEL_RADIUS * _layout_scale())
	var delta := _movement_position - center
	if delta.length() < 4.0 * _layout_scale():
		return Vector2.ZERO
	return (delta / travel).limit_length(1.0)


func set_keyboard_movement(movement: Vector2) -> void:
	var normalized_movement := movement.limit_length(1.0)
	if _keyboard_movement.is_equal_approx(normalized_movement):
		return
	_keyboard_movement = normalized_movement
	queue_redraw()


func reset_input() -> void:
	var changed := (
		_movement_finger != -1
		or _mouse_movement_held
		or not _pressed_action.is_empty()
		or not _keyboard_movement.is_zero_approx()
	)
	if _pressed_action == "attack":
		attack_held_changed.emit(false)
	elif _pressed_action == "block":
		block_held_changed.emit(false)
	_movement_finger = -1
	_mouse_movement_held = false
	_movement_position = Vector2.ZERO
	_keyboard_movement = Vector2.ZERO
	_pressed_action = ""
	_action_finger = -1
	if changed:
		queue_redraw()


func set_potion_count(count: int) -> void:
	_potion_count = maxi(0, count)
	queue_redraw()


func get_interact_icon() -> Texture2D:
	return HEALING_POTION_ICON if _potion_count > 0 else null


func set_dash_cooldown(remaining: float, duration: float) -> void:
	var safe_duration := maxf(duration, 0.01)
	var safe_remaining := clampf(remaining, 0.0, safe_duration)
	if (
		is_equal_approx(_dash_cooldown_remaining, safe_remaining)
		and is_equal_approx(_dash_cooldown_duration, safe_duration)
	):
		return
	_dash_cooldown_remaining = safe_remaining
	_dash_cooldown_duration = safe_duration
	queue_redraw()


func set_attack_cooldown(remaining: float, duration: float) -> void:
	var safe_duration := maxf(duration, 0.01)
	var safe_remaining := clampf(remaining, 0.0, safe_duration)
	if (
		is_equal_approx(_attack_cooldown_remaining, safe_remaining)
		and is_equal_approx(_attack_cooldown_duration, safe_duration)
	):
		return
	_attack_cooldown_remaining = safe_remaining
	_attack_cooldown_duration = safe_duration
	queue_redraw()


func set_block_state(
	is_blocking: bool,
	stamina: float,
	max_stamina: float,
	guard_broken: bool,
	guard_break_remaining: float = 0.0,
	guard_break_duration: float = 2.4
) -> void:
	var safe_max := maxf(1.0, max_stamina)
	var safe_stam := clampf(stamina, 0.0, safe_max)
	var safe_gb_dur := maxf(0.01, guard_break_duration)
	var safe_gb_rem := clampf(guard_break_remaining, 0.0, safe_gb_dur)
	if (
		_is_blocking == is_blocking
		and is_equal_approx(_block_stamina, safe_stam)
		and is_equal_approx(_block_max_stamina, safe_max)
		and _block_guard_broken == guard_broken
		and is_equal_approx(_block_guard_break_remaining, safe_gb_rem)
		and is_equal_approx(_block_guard_break_duration, safe_gb_dur)
	):
		return
	_is_blocking = is_blocking
	_block_stamina = safe_stam
	_block_max_stamina = safe_max
	_block_guard_broken = guard_broken
	_block_guard_break_remaining = safe_gb_rem
	_block_guard_break_duration = safe_gb_dur
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if get_tree() != null and get_tree().paused:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_handle_press(touch.position, touch.index)
		else:
			_handle_release(touch.index)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _movement_finger:
			_movement_position = drag.position
			queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed:
			_handle_press(mouse_button.position, -2)
		else:
			_handle_release(-2)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _mouse_movement_held:
			_movement_position = motion.position
			queue_redraw()
		else:
			var next_hover := _hit_test_action(motion.position)
			if next_hover != _hovered_action:
				_hovered_action = next_hover
				queue_redraw()


func _hit_test_action(position: Vector2) -> String:
	var scale_factor := _layout_scale()
	if position.distance_to(_attack_center()) <= 56.0 * scale_factor:
		return "attack"
	if position.distance_to(_dodge_center()) <= 46.0 * scale_factor:
		return "dodge"
	if position.distance_to(_interact_center()) <= 44.0 * scale_factor:
		return "interact"
	if _is_tank_class and position.distance_to(_block_center()) <= 44.0 * scale_factor:
		return "block"
	return ""


func _is_point_on_other_hud_control(position: Vector2) -> bool:
	var parent_screen := get_parent() as Control
	if parent_screen == null:
		return false
	var skill_bar := parent_screen.get_node_or_null("SkillBar") as Control
	if skill_bar != null and skill_bar.visible and skill_bar.get_global_rect().has_point(position):
		return true
	var pause_btn := parent_screen.find_child("PauseButton", true, false) as Control
	if pause_btn != null and pause_btn.visible and pause_btn.get_global_rect().has_point(position):
		return true
	return false


func _handle_press(position: Vector2, finger: int) -> void:
	var scale_factor := _layout_scale()
	if (
		_movement_finger == -1
		and not _is_point_on_other_hud_control(position)
		and position.distance_to(_joystick_center()) <= JOYSTICK_HIT_RADIUS * scale_factor
	):
		_movement_finger = finger
		_movement_position = position
		_mouse_movement_held = finger == -2
		queue_redraw()
		return

	var hit := _hit_test_action(position)
	if hit == "attack":
		_pressed_action = "attack"
		_action_finger = finger
		attack_held_changed.emit(true)
		attack_pressed.emit()
	elif hit == "block":
		_pressed_action = "block"
		_action_finger = finger
		block_held_changed.emit(true)
	elif hit == "weapon_switch":
		_pressed_action = "weapon_switch"
		_action_finger = finger
		weapon_switch_pressed.emit()
	elif hit == "dodge":
		_pressed_action = "dodge"
		_action_finger = finger
		dodge_pressed.emit()
	elif hit == "interact":
		_pressed_action = "interact"
		_action_finger = finger
		interact_pressed.emit()
	elif not _is_point_on_other_hud_control(position):
		target_tapped.emit(position)
	queue_redraw()


func _handle_release(finger: int) -> void:
	if finger == _movement_finger:
		_movement_finger = -1
		_mouse_movement_held = false
		_movement_position = Vector2.ZERO
	if finger == _action_finger:
		if _pressed_action == "attack":
			attack_held_changed.emit(false)
		elif _pressed_action == "block":
			block_held_changed.emit(false)
		_pressed_action = ""
		_action_finger = -1
	queue_redraw()


func _joystick_center() -> Vector2:
	return _joystick_center_for_size(get_viewport_rect().size)


func _joystick_center_for_size(viewport_size: Vector2) -> Vector2:
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(
		maxf(118.0 * scale_factor, viewport_size.x * 0.10),
		viewport_size.y - 120.0 * scale_factor
	)


func _attack_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 108.0 * scale_factor, viewport_size.y - 112.0 * scale_factor)


func _dodge_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 88.0 * scale_factor, viewport_size.y - 236.0 * scale_factor)


func _weapon_switch_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 88.0 * scale_factor, viewport_size.y - 340.0 * scale_factor)


func _interact_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 232.0 * scale_factor, viewport_size.y - 104.0 * scale_factor)


func _block_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 210.0 * scale_factor, viewport_size.y - 214.0 * scale_factor)


func _layout_scale() -> float:
	return _layout_scale_for_size(get_viewport_rect().size)


func _layout_scale_for_size(viewport_size: Vector2) -> float:
	return clampf(minf(viewport_size.x / 1280.0, viewport_size.y / 720.0), 0.72, 1.35)


func get_action_centers() -> Dictionary:
	return get_action_centers_for_size(get_viewport_rect().size)


func get_action_centers_for_size(viewport_size: Vector2) -> Dictionary:
	var scale_factor := _layout_scale_for_size(viewport_size)
	var centers := {
		"joystick": _joystick_center_for_size(viewport_size),
		"attack": Vector2(viewport_size.x - 108.0 * scale_factor, viewport_size.y - 112.0 * scale_factor),
		"switch": Vector2(viewport_size.x - 88.0 * scale_factor, viewport_size.y - 340.0 * scale_factor),
		"dodge": Vector2(viewport_size.x - 88.0 * scale_factor, viewport_size.y - 236.0 * scale_factor),
		"interact": Vector2(viewport_size.x - 232.0 * scale_factor, viewport_size.y - 104.0 * scale_factor),
	}
	if _is_tank_class:
		centers["block"] = Vector2(viewport_size.x - 210.0 * scale_factor, viewport_size.y - 214.0 * scale_factor)
	return centers


func set_weapon(weapon_id: StringName) -> void:
	_is_tank_class = weapon_id == &"tank_bulwark"
	match weapon_id:
		&"marksman_bow", &"warden_crossbow":
			_attack_label = "BOLT"
		&"tank_bulwark":
			_attack_label = "SMASH"
		&"mage_focus":
			_attack_label = "CAST"
		_:
			_attack_label = "STRIKE"
	queue_redraw()


func _get_joystick_knob_position() -> Vector2:
	var center := _joystick_center()
	var travel_radius := JOYSTICK_TRAVEL_RADIUS * _layout_scale()
	if _movement_finger != -1 or _mouse_movement_held:
		return center + (_movement_position - center).limit_length(travel_radius)
	return center + _keyboard_movement * travel_radius


func _draw() -> void:
	var scale_factor := _layout_scale()
	_draw_joystick(scale_factor)
	_draw_action(
		_attack_center(),
		54.0 * scale_factor,
		_attack_label,
		"attack",
		_pressed_action == "attack",
		_hovered_action == "attack"
	)
	_draw_action(
		_dodge_center(),
		42.0 * scale_factor,
		"DASH",
		"dodge",
		_pressed_action == "dodge",
		_hovered_action == "dodge"
	)
	var interact_label := str(_potion_count) if _potion_count > 0 else ""
	_draw_action(
		_interact_center(),
		40.0 * scale_factor,
		interact_label,
		"interact",
		_pressed_action == "interact",
		_hovered_action == "interact"
	)
	if _is_tank_class:
		_draw_action(
			_block_center(),
			40.0 * scale_factor,
			"BLOCK",
			"block",
			_pressed_action == "block" or _is_blocking,
			_hovered_action == "block"
		)


func _draw_joystick(scale_factor: float) -> void:
	var font := ThemeDB.fallback_font
	var center := _joystick_center()
	var outer_radius := JOYSTICK_OUTER_RADIUS * scale_factor
	var knob_pos := _get_joystick_knob_position()
	var active_vec := get_movement_vector()
	if active_vec.is_zero_approx():
		active_vec = _keyboard_movement
	var is_active := _movement_finger != -1 or _mouse_movement_held or active_vec.length_squared() > 0.01

	# Dark gothic recessed pad inside the outer iron ring
	draw_circle(center, outer_radius * 0.80, Color(0.055, 0.026, 0.044, 0.64 if is_active else 0.50))
	draw_arc(
		center,
		outer_radius * 0.56,
		0.0,
		TAU,
		32,
		Color(0.58, 0.22, 0.30, 0.36 if is_active else 0.20),
		maxf(1.2, 1.5 * scale_factor),
		true
	)

	# Directional crimson energy arc along the inner rim when tilted
	if active_vec.length_squared() > 0.02:
		var aim_angle := active_vec.angle()
		var strength := clampf(active_vec.length(), 0.2, 1.0)
		draw_arc(
			center,
			outer_radius * 0.72,
			aim_angle - 0.68,
			aim_angle + 0.68,
			20,
			Color(1.0, 0.28, 0.40, 0.72 * strength),
			maxf(2.5, 3.8 * scale_factor),
			true
		)

	# Outer gothic forged-iron & ruby ring from Asset 44 (preserving aspect ratio)
	if _joystick_art != null:
		var ring_h := outer_radius * 2.0
		var ring_w := ring_h * (JOYSTICK_RING_REGION.size.x / JOYSTICK_RING_REGION.size.y)
		var ring_tint := Color(1.08, 1.02, 1.02, 0.98) if is_active else Color(0.95, 0.92, 0.94, 0.90)
		draw_texture_rect_region(
			_joystick_art,
			Rect2(center - Vector2(ring_w * 0.5, ring_h * 0.5), Vector2(ring_w, ring_h)),
			JOYSTICK_RING_REGION,
			ring_tint
		)
		# Inner gothic thumb knob from Asset 44 (preserving aspect ratio)
		var knob_w := 56.0 * scale_factor * (1.05 if (_movement_finger != -1 or _mouse_movement_held) else 1.0)
		var knob_h := knob_w * (JOYSTICK_KNOB_REGION.size.y / JOYSTICK_KNOB_REGION.size.x)
		var knob_tint := Color("ffd4b0") if (_movement_finger != -1 or _mouse_movement_held) else (
			Color.WHITE if is_active else Color(0.92, 0.88, 0.90, 0.94)
		)
		draw_texture_rect_region(
			_joystick_art,
			Rect2(knob_pos - Vector2(knob_w * 0.5, knob_h * 0.5), Vector2(knob_w, knob_h)),
			JOYSTICK_KNOB_REGION,
			knob_tint
		)
	else:
		draw_arc(center, outer_radius * 0.84, 0.0, TAU, 36, Color("8e3f4e"), 3.0, true)
		draw_circle(knob_pos, 24.0 * scale_factor, Color("2a1622"))
		draw_arc(knob_pos, 24.0 * scale_factor, 0.0, TAU, 28, Color("ff5366"), 2.0, true)

	_draw_action_label(center, outer_radius, "MOVE", font)


func _draw_action(center: Vector2, radius: float, title: String, action: String, pressed: bool, hovered: bool) -> void:
	var font := ThemeDB.fallback_font
	var draw_radius := radius * (0.94 if pressed else (1.04 if hovered else 1.0))

	# Soft gothic hover/press halo tightly aligned around the medallion outline
	if hovered and not pressed:
		draw_arc(center, draw_radius * 0.86, 0.0, TAU, 36, Color(1.0, 0.45, 0.56, 0.52), maxf(2.0, draw_radius * 0.07), true)
	elif pressed:
		draw_arc(center, draw_radius * 0.86, 0.0, TAU, 36, Color(1.0, 0.78, 0.45, 0.65), maxf(2.2, draw_radius * 0.08), true)

	if action == "interact":
		_draw_interact_medallion(center, radius, draw_radius, title, pressed, hovered, font)
		return

	if action == "block":
		_draw_block_medallion(center, radius, draw_radius, title, pressed, hovered, font)
		return

	if _action_art != null:
		var source := ACTION_SWORD_REGION
		if action == "switch":
			source = ACTION_DUAL_REGION
		elif action == "dodge":
			source = ACTION_DASH_REGION
		elif title == "BOLT" or title == "CAST":
			source = ACTION_CROSSBOW_REGION
		var art_h := draw_radius * 2.0
		var art_w := art_h * (source.size.x / source.size.y)
		var is_dash_cd := action == "dodge" and _dash_cooldown_remaining > 0.02
		var tint := Color("ffc478") if pressed else (
			Color(0.55, 0.50, 0.56, 0.92) if is_dash_cd else (
				Color.WHITE if hovered else Color(0.96, 0.94, 0.94, 0.96)
			)
		)
		draw_texture_rect_region(
			_action_art,
			Rect2(center - Vector2(art_w * 0.5, art_h * 0.5), Vector2(art_w, art_h)),
			source,
			tint
		)
	else:
		draw_circle(center, draw_radius * 0.86, Color("190f14"))
		draw_arc(center, draw_radius * 0.86, 0.0, TAU, 32, Color("ff5366"), 2.0, true)

	if action == "dodge" and _dash_cooldown_remaining > 0.02:
		_draw_dash_cooldown(center, draw_radius, font)
	elif action == "attack" and _attack_cooldown_remaining > 0.02:
		var atk_ratio := clampf(_attack_cooldown_remaining / _attack_cooldown_duration, 0.0, 1.0)
		var ring_r := draw_radius * 0.85
		draw_arc(center, ring_r, 0.0, TAU, 36, Color(0.05, 0.03, 0.045, 0.65), maxf(2.0, draw_radius * 0.065), true)
		draw_arc(center, ring_r, -PI * 0.5, -PI * 0.5 + TAU * atk_ratio, 36, Color("ffe098"), maxf(2.0, draw_radius * 0.065), true)
	_draw_action_label(center, radius, title, font)
	if ACTION_KEY_HINTS.has(action):
		_draw_key_pill(center + Vector2(-radius * 0.62, -radius * 0.72), ACTION_KEY_HINTS[action], radius, font)


func _draw_interact_medallion(center: Vector2, radius: float, draw_radius: float, count_text: String, pressed: bool, hovered: bool, font: Font) -> void:
	var potion_icon := get_interact_icon()
	var has_potion := potion_icon != null

	# Recessed dark gothic iron disc backing
	draw_circle(
		center,
		draw_radius * 0.78,
		Color("301824") if pressed else (Color("1a0e16") if has_potion else Color(0.08, 0.05, 0.075, 0.84))
	)
	# Matching forged-iron & crimson-ruby medallion frame from Asset 44
	if _joystick_art != null:
		var ring_h := draw_radius * 2.0
		var ring_w := ring_h * (JOYSTICK_RING_REGION.size.x / JOYSTICK_RING_REGION.size.y)
		var ring_tint := Color("ffc478") if pressed else (
			Color.WHITE if (has_potion and hovered) else (
				Color(0.96, 0.92, 0.94, 0.98) if has_potion else Color(0.56, 0.48, 0.54, 0.78)
			)
		)
		draw_texture_rect_region(
			_joystick_art,
			Rect2(center - Vector2(ring_w * 0.5, ring_h * 0.5), Vector2(ring_w, ring_h)),
			JOYSTICK_RING_REGION,
			ring_tint
		)
	else:
		draw_arc(
			center,
			draw_radius * 0.82,
			0.0,
			TAU,
			32,
			Color("ff6578") if has_potion else Color("5c323c"),
			2.2 if has_potion else 1.6,
			true
		)

	if has_potion:
		var icon_size := draw_radius * 1.06
		draw_texture_rect(
			potion_icon,
			Rect2(center - Vector2.ONE * icon_size * 0.5, Vector2.ONE * icon_size),
			false,
			Color("ffc878") if pressed else Color.WHITE
		)
		var badge_radius := maxf(9.0, draw_radius * 0.28)
		var badge_center := center + Vector2(draw_radius * 0.62, -draw_radius * 0.58)
		draw_circle(badge_center, badge_radius, Color("120a10"))
		draw_arc(badge_center, badge_radius, 0.0, TAU, 24, Color("ff5366"), 1.6, true)
		var badge_width := badge_radius * 2.0
		draw_string(
			font,
			Vector2(badge_center.x - badge_width * 0.5, badge_center.y + badge_radius * 0.36),
			count_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			badge_width,
			maxi(9, roundi(draw_radius * 0.26)),
			Color("fff3db")
		)
	else:
		var dim_size := draw_radius * 0.92
		draw_texture_rect(
			HEALING_POTION_ICON,
			Rect2(center - Vector2.ONE * dim_size * 0.5, Vector2.ONE * dim_size),
			false,
			Color(0.45, 0.36, 0.42, 0.38)
		)

	_draw_action_label(center, radius, "USE", font)
	_draw_key_pill(center + Vector2(-radius * 0.62, -radius * 0.72), ACTION_KEY_HINTS["interact"], radius, font)


func _draw_block_medallion(center: Vector2, radius: float, draw_radius: float, title: String, pressed: bool, hovered: bool, font: Font) -> void:
	var art_size := Vector2.ONE * draw_radius * 2.0
	var tint := Color(0.50, 0.42, 0.46, 0.90) if _block_guard_broken else (
		Color("ffd680") if pressed else (Color.WHITE if hovered else Color(0.96, 0.94, 0.94, 0.96))
	)
	if BLOCK_BUTTON_ICON != null:
		draw_texture_rect(
			BLOCK_BUTTON_ICON,
			Rect2(center - art_size * 0.5, art_size),
			false,
			tint
		)
	else:
		draw_circle(center, draw_radius * 0.82, Color("190f14"))
		draw_arc(center, draw_radius * 0.82, 0.0, TAU, 32, Color("f0b844"), 2.0, true)

	# Stamina / guard-break outline arc around the block medallion
	var ring_radius := draw_radius * 0.84
	var stroke_w := maxf(2.2, draw_radius * 0.075)
	if _block_guard_broken and _block_guard_break_remaining > 0.02:
		var break_ratio := clampf(_block_guard_break_remaining / _block_guard_break_duration, 0.0, 1.0)
		draw_circle(center, draw_radius * 0.64, Color(0.05, 0.015, 0.025, 0.72))
		draw_arc(center, ring_radius, 0.0, TAU, 36, Color(0.06, 0.025, 0.04, 0.90), stroke_w, true)
		draw_arc(center, ring_radius, -PI * 0.5, -PI * 0.5 + TAU * break_ratio, 36, Color("ff4c64"), stroke_w, true)
		var cd_text := "%.1f" % maxf(0.1, _block_guard_break_remaining)
		draw_string(
			font,
			center + Vector2(-draw_radius * 0.6, 5.0),
			cd_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			draw_radius * 1.2,
			maxi(11, roundi(draw_radius * 0.30)),
			Color("ffd8dc")
		)
	elif _block_stamina < _block_max_stamina - 0.5:
		var stam_ratio := clampf(_block_stamina / _block_max_stamina, 0.0, 1.0)
		draw_arc(center, ring_radius, 0.0, TAU, 36, Color(0.06, 0.04, 0.05, 0.72), stroke_w, true)
		draw_arc(center, ring_radius, -PI * 0.5, -PI * 0.5 + TAU * stam_ratio, 36, Color("ffd466"), stroke_w, true)

	_draw_action_label(center, radius, title, font)
	_draw_key_pill(center + Vector2(-radius * 0.62, -radius * 0.72), ACTION_KEY_HINTS["block"], radius, font)


func _draw_key_pill(pill_center: Vector2, key_text: String, radius: float, font: Font) -> void:
	var font_size := maxi(8, roundi(radius * 0.19))
	var pill_w := maxf(20.0, float(key_text.length()) * float(font_size) * 0.68 + 10.0)
	var pill_h := maxf(15.0, float(font_size) + 6.0)
	var rect := Rect2(pill_center - Vector2(pill_w * 0.5, pill_h * 0.5), Vector2(pill_w, pill_h))
	draw_rect(rect, Color(0.055, 0.028, 0.046, 0.94), true)
	draw_rect(rect, Color("a84356"), false, 1.2)
	draw_string(
		font,
		Vector2(rect.position.x, rect.position.y + pill_h * 0.76),
		key_text,
		HORIZONTAL_ALIGNMENT_CENTER,
		pill_w,
		font_size,
		Color("f8ecda")
	)


func _draw_action_label(center: Vector2, radius: float, title: String, font: Font) -> void:
	if title.is_empty():
		return
	var font_size := maxi(9, roundi(radius * 0.22))
	var label_width := maxf(64.0, radius * 2.1)
	var baseline := center.y + radius + float(font_size) * 0.92
	var label_pos := Vector2(center.x - label_width * 0.5, baseline)
	draw_string(
		font,
		label_pos + Vector2(1.0, 1.0),
		title,
		HORIZONTAL_ALIGNMENT_CENTER,
		label_width,
		font_size,
		Color(0.0, 0.0, 0.0, 0.92)
	)
	draw_string(
		font,
		label_pos,
		title,
		HORIZONTAL_ALIGNMENT_CENTER,
		label_width,
		font_size,
		Color("f5eee4")
	)


func _draw_dash_cooldown(center: Vector2, radius: float, font: Font) -> void:
	var cooldown_ratio := clampf(
		_dash_cooldown_remaining / _dash_cooldown_duration,
		0.0,
		1.0
	)
	# Subtle dim inside the medallion + progress arc aligned directly on the medallion outline
	draw_circle(center, radius * 0.66, Color(0.03, 0.02, 0.035, 0.72))
	var outline_radius := radius * 0.84
	var stroke_w := maxf(2.4, radius * 0.08)
	draw_arc(
		center,
		outline_radius,
		0.0,
		TAU,
		36,
		Color(0.05, 0.03, 0.045, 0.90),
		stroke_w,
		true
	)
	draw_arc(
		center,
		outline_radius,
		-PI * 0.5,
		-PI * 0.5 + TAU * cooldown_ratio,
		36,
		Color("ffc06e"),
		stroke_w,
		true
	)
	var cd_text := "%.1f" % maxf(0.1, _dash_cooldown_remaining)
	var font_size := maxi(11, roundi(radius * 0.31))
	draw_string(
		font,
		center + Vector2(-radius * 0.6, font_size * 0.36) + Vector2(1.0, 1.0),
		cd_text,
		HORIZONTAL_ALIGNMENT_CENTER,
		radius * 1.2,
		font_size,
		Color(0.0, 0.0, 0.0, 0.92)
	)
	draw_string(
		font,
		center + Vector2(-radius * 0.6, font_size * 0.36),
		cd_text,
		HORIZONTAL_ALIGNMENT_CENTER,
		radius * 1.2,
		font_size,
		Color("fff3db")
	)
