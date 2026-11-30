extends Control
class_name TouchControls

signal attack_pressed
signal weapon_switch_pressed
signal dodge_pressed
signal interact_pressed
signal target_tapped(screen_position: Vector2)

const HEALING_POTION_ICON := preload("res://ASSETS/PICKUPS AND GAMEPLAY ASSETS/Asset 34 — Healing pickup.png")
const ACTION_KEY_HINTS := {
	"attack": "SPACE",
	"switch": "Q",
	"dodge": "SHIFT",
	"interact": "E",
}

var _potion_count := 0
var _dash_cooldown_remaining := 0.0
var _dash_cooldown_duration := 3.0
var _pressed_action := ""
var _hovered_action := ""
var _action_finger := -1
var _action_art: Texture2D
var _attack_label := "STRIKE"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_art = load("res://ASSETS/UI ASSETS/Asset 45 — Mobile action buttons.png") as Texture2D
	get_viewport().size_changed.connect(queue_redraw)
	if _action_art == null:
		push_error("Could not load the supplied mobile action-button artwork.")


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


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		var next_hover := _hit_test_action(motion.position)
		if next_hover != _hovered_action:
			_hovered_action = next_hover
			queue_redraw()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_handle_press(touch.position, touch.index)
		else:
			_handle_release(touch.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed:
			_handle_press(mouse_button.position, -2)
		else:
			_handle_release(-2)


func _hit_test_action(position: Vector2) -> String:
	var scale_factor := _layout_scale()
	if position.distance_to(_attack_center()) <= 56.0 * scale_factor:
		return "attack"
	if position.distance_to(_weapon_switch_center()) <= 42.0 * scale_factor:
		return "weapon_switch"
	if position.distance_to(_dodge_center()) <= 53.0 * scale_factor:
		return "dodge"
	if position.distance_to(_interact_center()) <= 43.0 * scale_factor:
		return "interact"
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
	var hit := _hit_test_action(position)
	if hit == "attack":
		_pressed_action = "attack"
		_action_finger = finger
		attack_pressed.emit()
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
	if finger == _action_finger:
		_pressed_action = ""
		_action_finger = -1
	queue_redraw()


func _attack_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 145.0 * scale_factor, viewport_size.y - 130.0 * scale_factor)


func _dodge_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 205.0 * scale_factor)


func _weapon_switch_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 315.0 * scale_factor)


func _interact_center() -> Vector2:
	var viewport_size := get_viewport_rect().size
	var scale_factor := _layout_scale_for_size(viewport_size)
	return Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 90.0 * scale_factor)


func _layout_scale() -> float:
	return _layout_scale_for_size(get_viewport_rect().size)


func _layout_scale_for_size(viewport_size: Vector2) -> float:
	return clampf(minf(viewport_size.x / 1280.0, viewport_size.y / 720.0), 0.72, 1.35)


func get_action_centers() -> Dictionary:
	return get_action_centers_for_size(get_viewport_rect().size)


func get_action_centers_for_size(viewport_size: Vector2) -> Dictionary:
	var scale_factor := _layout_scale_for_size(viewport_size)
	return {
		"attack": Vector2(viewport_size.x - 145.0 * scale_factor, viewport_size.y - 130.0 * scale_factor),
		"switch": Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 315.0 * scale_factor),
		"dodge": Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 205.0 * scale_factor),
		"interact": Vector2(viewport_size.x - 72.0 * scale_factor, viewport_size.y - 90.0 * scale_factor),
	}


func set_weapon(weapon_id: StringName) -> void:
	_attack_label = "BOLT" if weapon_id == &"warden_crossbow" else "STRIKE"
	queue_redraw()


func _draw() -> void:
	var scale_factor := _layout_scale()
	_draw_action(_attack_center(), 62.0 * scale_factor, _attack_label, "attack", _pressed_action == "attack", _hovered_action == "attack")
	_draw_action(_weapon_switch_center(), 48.0 * scale_factor, "SWAP", "switch", _pressed_action == "weapon_switch", _hovered_action == "weapon_switch")
	_draw_action(_dodge_center(), 48.0 * scale_factor, "DASH", "dodge", _pressed_action == "dodge", _hovered_action == "dodge")
	var interact_label := str(_potion_count) if _potion_count > 0 else ""
	_draw_action(_interact_center(), 43.0 * scale_factor, interact_label, "interact", _pressed_action == "interact", _hovered_action == "interact")


func _draw_action(center: Vector2, radius: float, title: String, action: String, pressed: bool, hovered: bool) -> void:
	var font := ThemeDB.fallback_font
	var draw_radius := radius * (0.94 if pressed else (1.03 if hovered else 1.0))
	if hovered and not pressed:
		draw_arc(center, draw_radius * 0.96, 0.0, TAU, 36, Color(1.0, 0.45, 0.54, 0.42), 3.0, true)

	if action == "interact":
		var potion_icon := get_interact_icon()
		var has_potion := potion_icon != null
		draw_circle(center, draw_radius, Color("36212a") if pressed else (Color("24131c") if has_potion else Color(0.08, 0.05, 0.07, 0.82)))
		draw_arc(
			center,
			draw_radius,
			0.0,
			TAU,
			32,
			Color("ff6578") if has_potion else Color("5c323c"),
			2.2 if has_potion else 1.6,
			true
		)
		if has_potion:
			var icon_size := draw_radius * 1.32
			draw_texture_rect(
				potion_icon,
				Rect2(center - Vector2.ONE * icon_size * 0.5, Vector2.ONE * icon_size),
				false,
				Color("ffc06e") if pressed else Color.WHITE
			)
			var badge_radius := draw_radius * 0.31
			var badge_center := center + Vector2(draw_radius * 0.6, -draw_radius * 0.6)
			draw_circle(badge_center, badge_radius, Color("100b10"))
			draw_arc(badge_center, badge_radius, 0.0, TAU, 24, Color("ff5366"), 1.5, true)
			var badge_width := badge_radius * 2.0
			draw_string(
				font,
				Vector2(badge_center.x - badge_width * 0.5, badge_center.y + badge_radius * 0.38),
				title,
				HORIZONTAL_ALIGNMENT_CENTER,
				badge_width,
				maxi(8, roundi(draw_radius * 0.24)),
				Color("fff3db")
			)
		else:
			draw_string(
				font,
				Vector2(center.x - draw_radius * 0.85, center.y + 4.0),
				"USE",
				HORIZONTAL_ALIGNMENT_CENTER,
				draw_radius * 1.7,
				maxi(8, roundi(draw_radius * 0.22)),
				Color(0.62, 0.50, 0.54, 0.72)
			)
		_draw_key_pill(center + Vector2(-draw_radius * 0.52, -draw_radius * 0.64), ACTION_KEY_HINTS[action], draw_radius, font)
		return

	if _action_art != null and action != "interact":
		var source := Rect2(220.0, 0.0, 550.0, 500.0)
		if action == "switch":
			source = Rect2(220.0, 520.0, 550.0, 490.0)
		elif action == "dodge":
			source = Rect2(800.0, 520.0, 520.0, 490.0)
		elif title == "BOLT":
			source = Rect2(800.0, 0.0, 520.0, 500.0)
		var icon_size := Vector2.ONE * draw_radius * 1.48
		var tint := Color("ffc06e") if pressed else (Color("ffffff") if hovered else Color("f5f5e9"))
		draw_texture_rect_region(
			_action_art,
			Rect2(center - Vector2(icon_size.x * 0.5, icon_size.y * 0.5 + 6.0), icon_size),
			source,
			tint
		)
		_draw_action_label(center, draw_radius, title, font)
	else:
		draw_circle(center, draw_radius, Color("190f14"))
		draw_arc(center, draw_radius, 0.0, TAU, 32, Color("ff5366"), 2.0, true)
		_draw_action_label(center, draw_radius, title, font)
	if action == "dodge" and _dash_cooldown_remaining > 0.0:
		_draw_dash_cooldown(center, draw_radius, font)
	if ACTION_KEY_HINTS.has(action):
		_draw_key_pill(center + Vector2(-draw_radius * 0.50, -draw_radius * 0.64), ACTION_KEY_HINTS[action], draw_radius, font)


func _draw_key_pill(pill_center: Vector2, key_text: String, radius: float, font: Font) -> void:
	var font_size := maxi(7, roundi(radius * 0.17))
	var pill_w := maxf(20.0, float(key_text.length()) * float(font_size) * 0.72 + 10.0)
	var pill_h := maxf(14.0, float(font_size) + 6.0)
	var rect := Rect2(pill_center - Vector2(pill_w * 0.5, pill_h * 0.5), Vector2(pill_w, pill_h))
	draw_rect(rect, Color(0.05, 0.03, 0.045, 0.90), true)
	draw_rect(rect, Color("8e3f4e"), false, 1.0)
	draw_string(
		font,
		Vector2(rect.position.x, rect.position.y + pill_h * 0.74),
		key_text,
		HORIZONTAL_ALIGNMENT_CENTER,
		pill_w,
		font_size,
		Color("f4e6d2")
	)


func _draw_action_label(center: Vector2, radius: float, title: String, font: Font) -> void:
	var label_width := radius * 1.8
	draw_string(
		font,
		Vector2(center.x - label_width * 0.5, center.y + radius * 0.72),
		title,
		HORIZONTAL_ALIGNMENT_CENTER,
		label_width,
		maxi(8, roundi(radius * 0.2)),
		Color("f5f5e9")
	)


func _draw_dash_cooldown(center: Vector2, radius: float, font: Font) -> void:
	var cooldown_ratio := clampf(
		_dash_cooldown_remaining / _dash_cooldown_duration,
		0.0,
		1.0
	)
	draw_circle(center, radius * 0.55, Color(0.025, 0.035, 0.035, 0.80))
	draw_arc(
		center,
		radius * 0.88,
		0.0,
		TAU,
		32,
		Color(0.05, 0.07, 0.07, 0.9),
		maxf(2.0, radius * 0.07),
		true
	)
	draw_arc(
		center,
		radius * 0.88,
		-PI * 0.5,
		-PI * 0.5 + TAU * cooldown_ratio,
		32,
		Color("ffc06e"),
		maxf(2.0, radius * 0.07),
		true
	)
	draw_string(
		font,
		center + Vector2(-radius * 0.5, 5.0),
		"%.1f" % _dash_cooldown_remaining,
		HORIZONTAL_ALIGNMENT_CENTER,
		radius,
		12,
		Color("fff3db")
	)
