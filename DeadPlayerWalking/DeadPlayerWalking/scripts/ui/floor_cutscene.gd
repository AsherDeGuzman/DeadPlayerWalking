extends Control
class_name FloorCutsceneController

const EMBERS_OVERLAY_ART := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Cutscene Embers and Mist Overlay.png")
const CREST_EMBLEM_ART := preload("res://ASSETS/UI ASSETS/Cutscene Floor Crest.png")

const FLOOR_SCENE_TEXTURES := {
	2: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 02 — Watchmans Crypt.png"),
	3: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 03 — Ossuary Bridge.png"),
	4: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 04 — Iron Gatehouse.png"),
	5: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 05 — Threshold of the Deep.png"),
	6: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 06 — Sunken Catacombs.png"),
	7: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 07 — The Crimson Rift.png"),
	8: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 08 — Hall of Echoing Graves.png"),
	9: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 09 — The Chained Abyss.png"),
	10: preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Floor 10 — Sanctum of the Hollow Warden.png"),
}

const VICTORY_FINALE_TEXTURES := [
	preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 01 — Warden Shattered.png"),
	preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 02 — Echoes Freed.png"),
	preload("res://ASSETS/FLOOR CUTSCENE ASSETS/Finale 03 — Dawn Beyond the Abyss.png"),
]

const VICTORY_FINALE_BEATS := [
	{
		"act": "FINALE  ·  FLOOR 10 CONQUERED",
		"title": "THE HOLLOW WARDEN SHATTERS",
		"chapter": "THE SANCTUM SEAL BREAKS",
		"lore": "Blinding light tears through the obsidian throne as the Warden's ancient curse fractures apart.",
		"accent": Color("ff5c6e"),
		"tint": Color(0.28, 0.06, 0.08, 0.14),
		"flash": Color(1.0, 0.88, 0.65, 0.72),
		"ember_primary": Color("ff6254"),
		"ember_secondary": Color("ffe08c"),
		"start_scale": 1.14,
		"end_scale": 1.03,
		"start_offset": Vector2(0.0, 10.0),
		"end_offset": Vector2(0.0, -8.0),
		"hold": 2.1,
		"sfx": "boss_descent",
	},
	{
		"act": "FINALE  ·  THE PAST RELEASED",
		"title": "THE ECHOES REST",
		"chapter": "EVERY FALLEN RUN LIFTED INTO LIGHT",
		"lore": "Every previous self you left in the dark dissolves into radiant gold and cyan, rising free at last.",
		"accent": Color("82e0ff"),
		"tint": Color(0.06, 0.14, 0.22, 0.12),
		"flash": Color(0.75, 0.94, 1.0, 0.56),
		"ember_primary": Color("86e4ff"),
		"ember_secondary": Color("ffd884"),
		"start_scale": 1.02,
		"end_scale": 1.13,
		"start_offset": Vector2(0.0, 14.0),
		"end_offset": Vector2(0.0, -14.0),
		"hold": 2.2,
		"sfx": "echo",
	},
	{
		"act": "VICTORY  ·  THE CYCLE IS BROKEN",
		"title": "DAWN BEYOND THE ABYSS",
		"chapter": "TEN FLOORS CONQUERED",
		"lore": "You surpassed every echo of who you were — and walked out of the dungeon into morning light.",
		"accent": Color("ffd46c"),
		"tint": Color(0.22, 0.12, 0.04, 0.10),
		"flash": Color(1.0, 0.94, 0.76, 0.62),
		"ember_primary": Color("ffd46c"),
		"ember_secondary": Color("ff9e64"),
		"start_scale": 1.02,
		"end_scale": 1.12,
		"start_offset": Vector2(0.0, 8.0),
		"end_offset": Vector2(0.0, -6.0),
		"hold": 2.5,
		"sfx": "victory",
	},
]

const FLOOR_CUTSCENES := {
	2: {
		"act": "ACT I  ·  UPPER DUNGEON  ·  DEPTH 02 / 10",
		"chapter": "WATCHMAN'S CRYPT",
		"lore": "The iron braziers still burn for those who never returned.",
		"accent": Color("ff5a6e"),
		"tint": Color(0.20, 0.04, 0.07, 0.14),
		"flash": Color(0.85, 0.16, 0.24, 0.24),
		"ember_primary": Color("ff6254"),
		"ember_secondary": Color("ffb28a"),
		"start_scale": 1.03,
		"end_scale": 1.13,
		"start_offset": Vector2(0.0, -14.0),
		"end_offset": Vector2(0.0, 14.0),
		"sfx": "floor_descent",
	},
	3: {
		"act": "ACT I  ·  UPPER DUNGEON  ·  DEPTH 03 / 10",
		"chapter": "OSSUARY BRIDGE",
		"lore": "Every flagstone beneath your boots was laid over forgotten bones.",
		"accent": Color("ff6270"),
		"tint": Color(0.22, 0.05, 0.08, 0.14),
		"flash": Color(0.85, 0.18, 0.24, 0.24),
		"ember_primary": Color("ff5c5c"),
		"ember_secondary": Color("ffd0a6"),
		"start_scale": 1.02,
		"end_scale": 1.14,
		"start_offset": Vector2(-12.0, 6.0),
		"end_offset": Vector2(12.0, -8.0),
		"sfx": "floor_descent",
	},
	4: {
		"act": "ACT I  ·  UPPER DUNGEON  ·  DEPTH 04 / 10",
		"chapter": "THE IRON GATEHOUSE",
		"lore": "Beyond the rusted portcullis, the upper wards surrender to the dark.",
		"accent": Color("ff4f64"),
		"tint": Color(0.26, 0.04, 0.07, 0.16),
		"flash": Color(0.95, 0.18, 0.28, 0.28),
		"ember_primary": Color("ff4558"),
		"ember_secondary": Color("ff9f84"),
		"start_scale": 1.02,
		"end_scale": 1.15,
		"start_offset": Vector2(0.0, 10.0),
		"end_offset": Vector2(0.0, -10.0),
		"sfx": "floor_descent",
	},
	5: {
		"act": "ACT II  ·  DEEP DUNGEON  ·  DEPTH 05 / 10",
		"chapter": "THRESHOLD OF THE DEEP",
		"lore": "Cold silver mist rises from the abyss — and your fallen echoes watch.",
		"accent": Color("7cd4ff"),
		"tint": Color(0.06, 0.14, 0.24, 0.18),
		"flash": Color(0.50, 0.82, 1.0, 0.34),
		"ember_primary": Color("82d8ff"),
		"ember_secondary": Color("ff6078"),
		"start_scale": 1.04,
		"end_scale": 1.15,
		"start_offset": Vector2(16.0, -10.0),
		"end_offset": Vector2(-14.0, 10.0),
		"sfx": "floor_descent",
	},
	6: {
		"act": "ACT II  ·  DEEP DUNGEON  ·  DEPTH 06 / 10",
		"chapter": "SUNKEN CATACOMBS",
		"lore": "Still black waters mirror every stride of the dead who walked before you.",
		"accent": Color("82ccf5"),
		"tint": Color(0.05, 0.12, 0.22, 0.16),
		"flash": Color(0.45, 0.78, 0.96, 0.26),
		"ember_primary": Color("7ccdf7"),
		"ember_secondary": Color("ff6e7e"),
		"start_scale": 1.02,
		"end_scale": 1.14,
		"start_offset": Vector2(0.0, 12.0),
		"end_offset": Vector2(0.0, -10.0),
		"sfx": "floor_descent",
	},
	7: {
		"act": "ACT III  ·  CORRUPTED DEPTHS  ·  DEPTH 07 / 10",
		"chapter": "THE CRIMSON RIFT",
		"lore": "The stone itself bleeds crimson fire where the dungeon's seal tore open.",
		"accent": Color("ff3352"),
		"tint": Color(0.32, 0.03, 0.08, 0.18),
		"flash": Color(1.0, 0.18, 0.32, 0.40),
		"ember_primary": Color("ff2e4c"),
		"ember_secondary": Color("ff9e7c"),
		"start_scale": 1.03,
		"end_scale": 1.16,
		"start_offset": Vector2(0.0, 14.0),
		"end_offset": Vector2(0.0, -12.0),
		"sfx": "floor_descent",
	},
	8: {
		"act": "ACT III  ·  CORRUPTED DEPTHS  ·  DEPTH 08 / 10",
		"chapter": "HALL OF ECHOING GRAVES",
		"lore": "Every blade planted in this colonnade remembers the hand that fell.",
		"accent": Color("ff4466"),
		"tint": Color(0.24, 0.04, 0.10, 0.16),
		"flash": Color(0.82, 0.28, 0.50, 0.28),
		"ember_primary": Color("8ad8ff"),
		"ember_secondary": Color("ff4262"),
		"start_scale": 1.02,
		"end_scale": 1.14,
		"start_offset": Vector2(0.0, 10.0),
		"end_offset": Vector2(0.0, -12.0),
		"sfx": "floor_descent",
	},
	9: {
		"act": "ACT III  ·  CORRUPTED DEPTHS  ·  DEPTH 09 / 10",
		"chapter": "THE CHAINED ABYSS",
		"lore": "Colossal iron links bind the spire ahead — one final threshold remains.",
		"accent": Color("ff5248"),
		"tint": Color(0.30, 0.05, 0.05, 0.16),
		"flash": Color(1.0, 0.24, 0.20, 0.32),
		"ember_primary": Color("ff5238"),
		"ember_secondary": Color("ffba70"),
		"start_scale": 1.03,
		"end_scale": 1.15,
		"start_offset": Vector2(-14.0, 8.0),
		"end_offset": Vector2(14.0, -10.0),
		"sfx": "floor_descent",
	},
	10: {
		"act": "FINAL ACT  ·  THE FINAL DESCENT  ·  DEPTH 10 / 10",
		"chapter": "SANCTUM OF THE HOLLOW WARDEN",
		"lore": "The Hollow Warden rises from the ritual seal. End the cycle, or join it.",
		"accent": Color("ff2b4a"),
		"tint": Color(0.34, 0.03, 0.09, 0.16),
		"flash": Color(1.0, 0.15, 0.28, 0.48),
		"ember_primary": Color("ff2a48"),
		"ember_secondary": Color("8ce0ff"),
		"start_scale": 1.04,
		"end_scale": 1.17,
		"start_offset": Vector2(0.0, 14.0),
		"end_offset": Vector2(0.0, -10.0),
		"sfx": "boss_descent",
	},
}

const HOLD_DURATION := 1.05
const SKIP_UNLOCK_DELAY := 0.32
const EMBER_PARTICLE_COUNT := 28

@onready var _backdrop := $Backdrop as ColorRect
@onready var _artwork_clip := $ArtworkClip as Control
@onready var _scene_art := $ArtworkClip/SceneArt as TextureRect
@onready var _biome_tint := $ArtworkClip/BiomeTint as ColorRect
@onready var _atmosphere_overlay := $ArtworkClip/AtmosphereOverlay as TextureRect
@onready var _bottom_scrim := $ArtworkClip/BottomScrim as TextureRect
@onready var _top_scrim := $ArtworkClip/TopScrim as TextureRect
@onready var _ember_layer := $ArtworkClip/EmberLayer as Control
@onready var _flash_veil := $FlashVeil as ColorRect
@onready var _top_curtain := $TopCurtain as ColorRect
@onready var _top_trim := $TopCurtain/TopTrim as ColorRect
@onready var _bottom_curtain := $BottomCurtain as ColorRect
@onready var _bottom_trim := $BottomCurtain/BottomTrim as ColorRect
@onready var _depth_track := $BottomCurtain/DepthTrack as Control
@onready var _skip_button := $BottomCurtain/SkipButton as Button
@onready var _crest_emblem := $CrestEmblem as TextureRect
@onready var _rule_left := $RuleLeft as ColorRect
@onready var _rule_right := $RuleRight as ColorRect
@onready var _act_label := $ActLabel as Label
@onready var _floor_title := $FloorTitle as Label
@onready var _chapter_title := $ChapterTitle as Label
@onready var _floor_subtitle := $FloorSubtitle as Label

var _active_tweens: Array[Tween] = []
var _is_playing_cutscene := false
var _skip_requested := false
var _skip_unlocked := false
var _cutscene_elapsed := 0.0
var _active_floor_number := 2
var _active_accent := Color("ff5a6e")
var _ember_primary := Color("ff6254")
var _ember_secondary := Color("ffb28a")
var _embers: Array[Dictionary] = []
var _viewport_size := Vector2(1280.0, 720.0)


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

	_artwork_clip.clip_contents = true
	_scene_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scene_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_scene_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_scene_art.texture = FLOOR_SCENE_TEXTURES[2]

	_atmosphere_overlay.texture = EMBERS_OVERLAY_ART
	_atmosphere_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_atmosphere_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_atmosphere_overlay.material = add_mat

	_crest_emblem.texture = CREST_EMBLEM_ART
	_crest_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crest_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	_configure_gradient_scrim(_bottom_scrim, Color(0.025, 0.012, 0.024, 0.0), Color(0.020, 0.008, 0.018, 0.94))
	_configure_gradient_scrim(_top_scrim, Color(0.020, 0.008, 0.018, 0.72), Color(0.020, 0.008, 0.018, 0.0))

	_style_typography()
	_style_skip_button()
	_skip_button.pressed.connect(request_skip)
	_ember_layer.draw.connect(_draw_embers)
	_depth_track.draw.connect(_draw_depth_track)
	_seed_embers()
	apply_layout(get_viewport().get_visible_rect().size)


func _exit_tree() -> void:
	_kill_active_tweens()
	set_process(false)


func _configure_gradient_scrim(target: TextureRect, top_color: Color, bottom_color: Color) -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
	grad.colors = PackedColorArray([
		top_color,
		top_color.lerp(bottom_color, 0.58),
		bottom_color,
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 16
	grad_tex.height = 128
	grad_tex.fill = GradientTexture2D.FILL_LINEAR
	grad_tex.fill_from = Vector2(0.5, 0.0)
	grad_tex.fill_to = Vector2(0.5, 1.0)
	target.texture = grad_tex
	target.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	target.stretch_mode = TextureRect.STRETCH_SCALE
	target.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _style_typography() -> void:
	for label in [_act_label, _floor_title, _chapter_title, _floor_subtitle]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
	_floor_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_floor_title.add_theme_color_override("font_color", Color("f7ece3"))
	_chapter_title.add_theme_color_override("font_color", Color("ffdfe5"))
	_floor_subtitle.add_theme_color_override("font_color", Color("d5c6cd"))


func _style_skip_button() -> void:
	_skip_button.text = "SKIP  [SPACE]"
	_skip_button.focus_mode = Control.FOCUS_NONE
	_skip_button.add_theme_color_override("font_color", Color("cbb8c2"))
	_skip_button.add_theme_color_override("font_hover_color", Color("fff1e8"))
	_skip_button.add_theme_color_override("font_pressed_color", Color("ff6878"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.03, 0.05, 0.65)
	normal.border_color = Color(0.45, 0.22, 0.28, 0.72)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.16, 0.05, 0.08, 0.88)
	hover.border_color = Color("ff5a6e")
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(3)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(0.28, 0.08, 0.12, 0.95)
	pressed.border_color = Color("ff8292")
	pressed.set_border_width_all(1)
	pressed.set_corner_radius_all(3)
	_skip_button.add_theme_stylebox_override("normal", normal)
	_skip_button.add_theme_stylebox_override("hover", hover)
	_skip_button.add_theme_stylebox_override("pressed", pressed)
	_skip_button.add_theme_stylebox_override("focus", normal)


func _seed_embers() -> void:
	_embers.clear()
	for i in range(EMBER_PARTICLE_COUNT):
		var seed_f := float(i + 1)
		_embers.append({
			"nx": fmod(seed_f * 0.3717 + 0.09, 1.0),
			"ny": fmod(seed_f * 0.6180 + 0.13, 1.0),
			"speed_y": 0.055 + fmod(seed_f * 0.031, 0.115),
			"drift_x": (fmod(seed_f * 0.193, 1.0) - 0.5) * 0.04,
			"radius": 1.3 + fmod(seed_f * 0.73, 2.4),
			"phase": seed_f * 1.47,
			"use_secondary": (i % 3 == 0),
		})


func _process(delta: float) -> void:
	if not visible or not _is_playing_cutscene:
		return
	_cutscene_elapsed += delta
	if not _skip_unlocked and _cutscene_elapsed >= SKIP_UNLOCK_DELAY:
		_skip_unlocked = true
		_skip_button.disabled = false
	for ember in _embers:
		ember["ny"] = float(ember["ny"]) - float(ember["speed_y"]) * delta
		ember["nx"] = float(ember["nx"]) + (float(ember["drift_x"]) + sin(_cutscene_elapsed * 1.8 + float(ember["phase"])) * 0.012) * delta
		if float(ember["ny"]) < -0.04:
			ember["ny"] = 1.04
		if float(ember["nx"]) < -0.04:
			ember["nx"] = 1.04
		elif float(ember["nx"]) > 1.04:
			ember["nx"] = -0.04
	_ember_layer.queue_redraw()
	_depth_track.queue_redraw()


func _input(event: InputEvent) -> void:
	if not _is_playing_cutscene or not _skip_unlocked or _skip_requested:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		if key_event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E, KEY_ESCAPE]:
			request_skip()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		request_skip()


func request_skip() -> void:
	if _is_playing_cutscene and _skip_unlocked:
		_skip_requested = true


func get_cutscene_config(floor_number: int) -> Dictionary:
	var key := clampi(floor_number, 2, 10)
	return FLOOR_CUTSCENES.get(key, FLOOR_CUTSCENES[2]) as Dictionary


func get_scene_texture_for_floor(floor_number: int) -> Texture2D:
	var key := clampi(floor_number, 2, 10)
	return FLOOR_SCENE_TEXTURES.get(key, FLOOR_SCENE_TEXTURES[2]) as Texture2D


func show_room_fade() -> void:
	_kill_active_tweens()
	_is_playing_cutscene = false
	set_process(false)
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_set_cutscene_layers_visible(false)
	_backdrop.color = Color(0.012, 0.008, 0.018, 0.0)
	var tween := _track_tween()
	tween.tween_property(_backdrop, "color:a", 0.94, 0.16)
	await tween.finished


func hide_room_fade() -> void:
	_kill_active_tweens()
	var tween := _track_tween()
	tween.tween_property(_backdrop, "color:a", 0.0, 0.16)
	await tween.finished
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_floor_cutscene(floor_number: int, floor_name: String) -> void:
	_kill_active_tweens()
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x > 0.0 and viewport_size.y > 0.0:
		_viewport_size = viewport_size
	apply_layout(_viewport_size)

	var config := get_cutscene_config(floor_number)
	var scene_texture := get_scene_texture_for_floor(floor_number)
	_active_floor_number = clampi(floor_number, 1, 10)
	_active_accent = config["accent"] as Color
	_ember_primary = config["ember_primary"] as Color
	_ember_secondary = config["ember_secondary"] as Color
	_skip_requested = false
	_skip_unlocked = false
	_cutscene_elapsed = 0.0
	_is_playing_cutscene = true
	set_process(true)

	# Configure visuals & copy for this exact floor
	_scene_art.texture = scene_texture
	_biome_tint.color = config["tint"] as Color
	_top_trim.color = _active_accent
	_bottom_trim.color = _active_accent
	_rule_left.color = _active_accent
	_rule_right.color = _active_accent
	_act_label.add_theme_color_override("font_color", _active_accent)

	_act_label.text = str(config["act"])
	_floor_title.text = "FLOOR %02d  /  %s" % [floor_number, floor_name.to_upper()]
	_chapter_title.text = str(config["chapter"])
	_floor_subtitle.text = "\"%s\"" % str(config["lore"])

	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	if audio_manager != null:
		audio_manager.play_sfx(str(config.get("sfx", "floor_descent")))

	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_set_cutscene_layers_visible(true)
	_skip_button.disabled = true
	_skip_button.modulate.a = 0.0

	# Initial animated poses
	var scale_factor := _viewport_size.x / 1280.0
	var start_scale := float(config["start_scale"])
	var end_scale := float(config["end_scale"])
	var start_offset := (config["start_offset"] as Vector2) * scale_factor
	var end_offset := (config["end_offset"] as Vector2) * scale_factor
	var flash_color := config["flash"] as Color

	_backdrop.color = Color(0.016, 0.009, 0.022, 0.0)
	_scene_art.modulate.a = 0.0
	_scene_art.scale = Vector2.ONE * start_scale
	_scene_art.position = start_offset
	_biome_tint.modulate.a = 0.0
	_atmosphere_overlay.modulate.a = 0.0
	_atmosphere_overlay.scale = Vector2.ONE * 1.08
	_atmosphere_overlay.position = Vector2(0.0, 22.0 * scale_factor)
	_bottom_scrim.modulate.a = 0.0
	_top_scrim.modulate.a = 0.0
	_ember_layer.modulate.a = 0.0
	_flash_veil.color = Color(flash_color.r, flash_color.g, flash_color.b, 0.0)

	_top_curtain.position.y = -_top_curtain.size.y
	_bottom_curtain.position.y = _viewport_size.y

	_crest_emblem.modulate.a = 0.0
	_crest_emblem.scale = Vector2.ONE * 0.78
	_rule_left.modulate.a = 0.0
	_rule_right.modulate.a = 0.0
	_rule_left.scale.x = 0.0
	_rule_right.scale.x = 0.0

	var act_target_y := _act_label.position.y
	var title_target_y := _floor_title.position.y
	var chapter_target_y := _chapter_title.position.y
	var sub_target_y := _floor_subtitle.position.y
	_act_label.position.y = act_target_y + 10.0 * scale_factor
	_floor_title.position.y = title_target_y + 12.0 * scale_factor
	_chapter_title.position.y = chapter_target_y + 10.0 * scale_factor
	_floor_subtitle.position.y = sub_target_y + 8.0 * scale_factor
	_act_label.modulate.a = 0.0
	_floor_title.modulate.a = 0.0
	_chapter_title.modulate.a = 0.0
	_floor_subtitle.modulate.a = 0.0
	_depth_track.modulate.a = 0.0

	# Continuous Ken Burns camera motion & drifting embers across the entire cutscene
	var camera_tween := _track_tween().set_parallel(true)
	camera_tween.tween_property(_scene_art, "scale", Vector2.ONE * end_scale, 2.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	camera_tween.tween_property(_scene_art, "position", end_offset, 2.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	camera_tween.tween_property(_atmosphere_overlay, "position", Vector2(-18.0 * scale_factor, -26.0 * scale_factor), 2.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(_atmosphere_overlay, "scale", Vector2.ONE * 1.15, 2.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Phase 1 + 2: Curtain sweep, artwork illuminate, dramatic flash, heraldry & narrative beat
	var reveal := _track_tween().set_parallel(true)
	reveal.tween_property(_backdrop, "color:a", 1.0, 0.24)
	reveal.tween_property(_top_curtain, "position:y", 0.0, 0.42).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_bottom_curtain, "position:y", _viewport_size.y - _bottom_curtain.size.y, 0.42).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_scene_art, "modulate:a", 1.0, 0.46).set_delay(0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_biome_tint, "modulate:a", 1.0, 0.44).set_delay(0.14)
	reveal.tween_property(_atmosphere_overlay, "modulate:a", 0.78, 0.56).set_delay(0.16)
	reveal.tween_property(_bottom_scrim, "modulate:a", 1.0, 0.42).set_delay(0.12)
	reveal.tween_property(_top_scrim, "modulate:a", 1.0, 0.42).set_delay(0.12)
	reveal.tween_property(_ember_layer, "modulate:a", 1.0, 0.50).set_delay(0.18)

	# Dramatic crimson / spectral flash pulse
	reveal.tween_property(_flash_veil, "color:a", flash_color.a, 0.10).set_delay(0.12)
	reveal.tween_property(_flash_veil, "color:a", 0.0, 0.44).set_delay(0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Heraldry & Typography stagger
	reveal.tween_property(_crest_emblem, "modulate:a", 1.0, 0.34).set_delay(0.24)
	reveal.tween_property(_crest_emblem, "scale", Vector2.ONE, 0.40).set_delay(0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_rule_left, "modulate:a", 0.88, 0.28).set_delay(0.30)
	reveal.tween_property(_rule_right, "modulate:a", 0.88, 0.28).set_delay(0.30)
	reveal.tween_property(_rule_left, "scale:x", 1.0, 0.38).set_delay(0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_rule_right, "scale:x", 1.0, 0.38).set_delay(0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	reveal.tween_property(_act_label, "modulate:a", 1.0, 0.26).set_delay(0.30)
	reveal.tween_property(_act_label, "position:y", act_target_y, 0.32).set_delay(0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_floor_title, "modulate:a", 1.0, 0.30).set_delay(0.36)
	reveal.tween_property(_floor_title, "position:y", title_target_y, 0.36).set_delay(0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_chapter_title, "modulate:a", 1.0, 0.28).set_delay(0.46)
	reveal.tween_property(_chapter_title, "position:y", chapter_target_y, 0.32).set_delay(0.46).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_floor_subtitle, "modulate:a", 1.0, 0.32).set_delay(0.56)
	reveal.tween_property(_floor_subtitle, "position:y", sub_target_y, 0.34).set_delay(0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_depth_track, "modulate:a", 1.0, 0.34).set_delay(0.36)
	reveal.tween_property(_skip_button, "modulate:a", 0.88, 0.28).set_delay(0.42)
	await reveal.finished

	# Phase 3: Hold on the dramatic vista (immediately skippable!)
	var hold_elapsed := 0.0
	while hold_elapsed < HOLD_DURATION and not _skip_requested and is_inside_tree():
		await get_tree().process_frame
		hold_elapsed += get_process_delta_time()

	if not is_inside_tree():
		return

	# Phase 4: Seal to deep obsidian before the next floor room instantiates behind the curtains
	var seal := _track_tween().set_parallel(true)
	seal.tween_property(_scene_art, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	seal.tween_property(_biome_tint, "modulate:a", 0.0, 0.24)
	seal.tween_property(_atmosphere_overlay, "modulate:a", 0.0, 0.26)
	seal.tween_property(_bottom_scrim, "modulate:a", 0.0, 0.24)
	seal.tween_property(_top_scrim, "modulate:a", 0.0, 0.24)
	seal.tween_property(_ember_layer, "modulate:a", 0.0, 0.22)
	seal.tween_property(_crest_emblem, "modulate:a", 0.0, 0.20)
	seal.tween_property(_rule_left, "modulate:a", 0.0, 0.18)
	seal.tween_property(_rule_right, "modulate:a", 0.0, 0.18)
	seal.tween_property(_act_label, "modulate:a", 0.0, 0.18)
	seal.tween_property(_floor_title, "modulate:a", 0.0, 0.20)
	seal.tween_property(_chapter_title, "modulate:a", 0.0, 0.18)
	seal.tween_property(_floor_subtitle, "modulate:a", 0.0, 0.18)
	seal.tween_property(_depth_track, "modulate:a", 0.0, 0.20)
	seal.tween_property(_skip_button, "modulate:a", 0.0, 0.16)
	await seal.finished


func hide_floor_cutscene() -> void:
	_kill_active_tweens()
	_is_playing_cutscene = false
	set_process(false)
	var open_tween := _track_tween().set_parallel(true)
	open_tween.tween_property(_top_curtain, "position:y", -_top_curtain.size.y, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	open_tween.tween_property(_bottom_curtain, "position:y", _viewport_size.y, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	open_tween.tween_property(_backdrop, "color:a", 0.0, 0.44).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await open_tween.finished
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func get_victory_finale_textures() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for tex in VICTORY_FINALE_TEXTURES:
		out.append(tex as Texture2D)
	return out


func show_victory_finale(player_class_name: String = "") -> void:
	_kill_active_tweens()
	_is_playing_cutscene = true
	_skip_requested = false
	_skip_unlocked = false
	_cutscene_elapsed = 0.0
	_active_floor_number = 10
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	apply_layout(get_viewport_rect().size)

	_backdrop.color = Color(0.012, 0.008, 0.018, 0.0)
	_top_curtain.position.y = -_top_curtain.size.y
	_bottom_curtain.position.y = _viewport_size.y
	_depth_track.visible = false
	_skip_button.visible = true
	_skip_button.modulate.a = 0.0
	_skip_button.text = "SKIP  [SPACE]"

	_scene_art.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_biome_tint.modulate.a = 0.0
	_atmosphere_overlay.modulate.a = 0.0
	_top_scrim.modulate.a = 0.0
	_bottom_scrim.modulate.a = 0.0
	_ember_layer.modulate.a = 0.0
	_crest_emblem.modulate.a = 0.0
	_rule_left.modulate.a = 0.0
	_rule_right.modulate.a = 0.0
	_act_label.modulate.a = 0.0
	_floor_title.modulate.a = 0.0
	_chapter_title.modulate.a = 0.0
	_floor_subtitle.modulate.a = 0.0
	_flash_veil.color = Color(1.0, 0.9, 0.7, 0.0)

	set_process(true)

	# Curtain close-in + backdrop seal
	var intro := _track_tween().set_parallel(true)
	intro.tween_property(_backdrop, "color:a", 1.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	intro.tween_property(_top_curtain, "position:y", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	intro.tween_property(_bottom_curtain, "position:y", _viewport_size.y - _bottom_curtain.size.y, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await intro.finished
	if not is_inside_tree():
		return

	_skip_unlocked = true
	var skip_in := _track_tween()
	skip_in.tween_property(_skip_button, "modulate:a", 0.92, 0.25)

	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	for beat_index in range(VICTORY_FINALE_BEATS.size()):
		if _skip_requested or not is_inside_tree():
			break
		var beat: Dictionary = VICTORY_FINALE_BEATS[beat_index] as Dictionary
		var accent: Color = beat["accent"] as Color
		var flash_col: Color = beat["flash"] as Color
		var start_scale := float(beat["start_scale"])
		var end_scale := float(beat["end_scale"])
		var start_offset: Vector2 = beat["start_offset"] as Vector2
		var end_offset: Vector2 = beat["end_offset"] as Vector2

		_ember_primary = beat["ember_primary"] as Color
		_ember_secondary = beat["ember_secondary"] as Color
		_top_trim.color = accent
		_bottom_trim.color = accent
		_rule_left.color = Color(accent.r, accent.g, accent.b, 0.90)
		_rule_right.color = Color(accent.r, accent.g, accent.b, 0.90)
		_act_label.add_theme_color_override("font_color", accent)
		_crest_emblem.modulate = Color(accent.lightened(0.28).r, accent.lightened(0.28).g, accent.lightened(0.28).b, 0.0)
		_biome_tint.color = beat["tint"] as Color

		_scene_art.texture = VICTORY_FINALE_TEXTURES[beat_index] as Texture2D
		_scene_art.scale = Vector2.ONE * start_scale
		_scene_art.position = start_offset
		_scene_art.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_atmosphere_overlay.scale = Vector2.ONE * 1.04
		_atmosphere_overlay.position = Vector2.ZERO

		_act_label.text = str(beat["act"])
		_floor_title.text = str(beat["title"])
		var chap_text := str(beat["chapter"])
		if beat_index == 2 and not player_class_name.is_empty():
			chap_text = "%s  ·  %s" % [player_class_name.to_upper(), chap_text]
		_chapter_title.text = chap_text
		_floor_subtitle.text = str(beat["lore"])

		_crest_emblem.scale = Vector2(0.74, 0.74)
		_rule_left.scale = Vector2(0.0, 1.0)
		_rule_right.scale = Vector2(0.0, 1.0)
		_act_label.modulate.a = 0.0
		_floor_title.modulate.a = 0.0
		_chapter_title.modulate.a = 0.0
		_floor_subtitle.modulate.a = 0.0
		_flash_veil.color = flash_col

		if audio_manager != null:
			audio_manager.play_sfx(str(beat.get("sfx", "victory")))

		var beat_hold := float(beat.get("hold", 2.2))
		var total_motion := beat_hold + 0.9

		# Ken Burns zoom/pan + blinding flash decay + typography reveal
		var motion := _track_tween().set_parallel(true)
		motion.tween_property(_scene_art, "modulate:a", 1.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		motion.tween_property(_scene_art, "scale", Vector2.ONE * end_scale, total_motion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		motion.tween_property(_scene_art, "position", end_offset, total_motion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		motion.tween_property(_biome_tint, "modulate:a", 1.0, 0.42)
		motion.tween_property(_atmosphere_overlay, "modulate:a", 0.56, 0.50)
		motion.tween_property(_top_scrim, "modulate:a", 0.90, 0.36)
		motion.tween_property(_bottom_scrim, "modulate:a", 0.94, 0.36)
		motion.tween_property(_ember_layer, "modulate:a", 1.0, 0.40)
		motion.tween_property(_flash_veil, "color:a", 0.0, 0.58).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		motion.tween_property(_crest_emblem, "modulate:a", 0.96, 0.36).set_delay(0.18)
		motion.tween_property(_crest_emblem, "scale", Vector2.ONE, 0.42).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		motion.tween_property(_rule_left, "modulate:a", 1.0, 0.24).set_delay(0.24)
		motion.tween_property(_rule_left, "scale:x", 1.0, 0.44).set_delay(0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		motion.tween_property(_rule_right, "modulate:a", 1.0, 0.24).set_delay(0.24)
		motion.tween_property(_rule_right, "scale:x", 1.0, 0.44).set_delay(0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		motion.tween_property(_act_label, "modulate:a", 1.0, 0.30).set_delay(0.28)
		motion.tween_property(_floor_title, "modulate:a", 1.0, 0.36).set_delay(0.36)
		motion.tween_property(_chapter_title, "modulate:a", 1.0, 0.32).set_delay(0.48)
		motion.tween_property(_floor_subtitle, "modulate:a", 1.0, 0.36).set_delay(0.58)

		var elapsed := 0.0
		while elapsed < beat_hold and not _skip_requested and is_inside_tree():
			await get_tree().process_frame
			elapsed += get_process_delta_time()

		if _skip_requested or not is_inside_tree():
			break

		# Soft radiant transition out of current beat
		var fade_out := _track_tween().set_parallel(true)
		fade_out.tween_property(_scene_art, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fade_out.tween_property(_crest_emblem, "modulate:a", 0.0, 0.22)
		fade_out.tween_property(_rule_left, "modulate:a", 0.0, 0.22)
		fade_out.tween_property(_rule_right, "modulate:a", 0.0, 0.22)
		fade_out.tween_property(_act_label, "modulate:a", 0.0, 0.22)
		fade_out.tween_property(_floor_title, "modulate:a", 0.0, 0.24)
		fade_out.tween_property(_chapter_title, "modulate:a", 0.0, 0.22)
		fade_out.tween_property(_floor_subtitle, "modulate:a", 0.0, 0.22)
		await fade_out.finished

	if not is_inside_tree():
		return

	# Clean exit to Victory Run Summary
	_kill_active_tweens()
	_is_playing_cutscene = false
	set_process(false)
	_depth_track.visible = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func apply_layout(viewport_size: Vector2) -> void:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	_viewport_size = viewport_size
	var s := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	var curtain_h := clampf(roundf(viewport_size.y * 0.115), 54.0, 108.0)

	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_artwork_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_scene_art.position = Vector2.ZERO
	_scene_art.size = viewport_size
	_scene_art.pivot_offset = viewport_size * 0.5

	_biome_tint.position = Vector2.ZERO
	_biome_tint.size = viewport_size

	_atmosphere_overlay.position = Vector2.ZERO
	_atmosphere_overlay.size = viewport_size
	_atmosphere_overlay.pivot_offset = viewport_size * 0.5

	_top_scrim.position = Vector2.ZERO
	_top_scrim.size = Vector2(viewport_size.x, viewport_size.y * 0.24)
	_bottom_scrim.position = Vector2(0.0, viewport_size.y * 0.46)
	_bottom_scrim.size = Vector2(viewport_size.x, viewport_size.y * 0.54)

	_ember_layer.position = Vector2.ZERO
	_ember_layer.size = viewport_size

	_top_curtain.size = Vector2(viewport_size.x, curtain_h)
	_top_trim.position = Vector2(0.0, curtain_h - maxf(2.0, 2.0 * s))
	_top_trim.size = Vector2(viewport_size.x, maxf(2.0, 2.0 * s))

	_bottom_curtain.size = Vector2(viewport_size.x, curtain_h)
	_bottom_trim.position = Vector2.ZERO
	_bottom_trim.size = Vector2(viewport_size.x, maxf(2.0, 2.0 * s))

	var track_w := minf(viewport_size.x * 0.46, 460.0 * s)
	_depth_track.size = Vector2(track_w, curtain_h - 8.0)
	_depth_track.position = Vector2((viewport_size.x - track_w) * 0.5, 4.0)

	var skip_w := clampf(144.0 * s, 112.0, 180.0)
	var skip_h := clampf(30.0 * s, 24.0, 38.0)
	_skip_button.size = Vector2(skip_w, skip_h)
	_skip_button.position = Vector2(viewport_size.x - skip_w - 22.0 * s, (curtain_h - skip_h) * 0.5)
	_skip_button.add_theme_font_size_override("font_size", maxi(10, roundi(12.0 * s)))

	# Lower-center cinematic typography block (leaves upper 54% of artwork completely unobstructed!)
	var base_y := viewport_size.y - curtain_h - 216.0 * s
	var crest_w := clampf(210.0 * s, 148.0, 260.0)
	var crest_h := crest_w * 0.36
	_crest_emblem.size = Vector2(crest_w, crest_h)
	_crest_emblem.position = Vector2((viewport_size.x - crest_w) * 0.5, base_y)
	_crest_emblem.pivot_offset = _crest_emblem.size * 0.5

	var rule_w := minf(viewport_size.x * 0.24, 240.0 * s)
	var rule_y := base_y + crest_h * 0.52
	var rule_h := maxf(1.5, 2.0 * s)
	_rule_left.size = Vector2(rule_w, rule_h)
	_rule_left.position = Vector2(_crest_emblem.position.x - rule_w - 14.0 * s, rule_y)
	_rule_left.pivot_offset = Vector2(rule_w, rule_h * 0.5)

	_rule_right.size = Vector2(rule_w, rule_h)
	_rule_right.position = Vector2(_crest_emblem.position.x + crest_w + 14.0 * s, rule_y)
	_rule_right.pivot_offset = Vector2(0.0, rule_h * 0.5)

	var text_w := minf(viewport_size.x - 64.0, 980.0 * s)
	var text_x := (viewport_size.x - text_w) * 0.5
	var cursor_y := base_y + crest_h + 6.0 * s

	_act_label.size = Vector2(text_w, 22.0 * s)
	_act_label.position = Vector2(text_x, cursor_y)
	_act_label.add_theme_font_size_override("font_size", maxi(10, roundi(12.0 * s)))
	cursor_y += 24.0 * s

	_floor_title.size = Vector2(text_w, 44.0 * s)
	_floor_title.position = Vector2(text_x, cursor_y)
	_floor_title.add_theme_font_size_override("font_size", maxi(20, roundi(32.0 * s)))
	cursor_y += 44.0 * s

	_chapter_title.size = Vector2(text_w, 26.0 * s)
	_chapter_title.position = Vector2(text_x, cursor_y)
	_chapter_title.add_theme_font_size_override("font_size", maxi(13, roundi(17.0 * s)))
	cursor_y += 28.0 * s

	var sub_w := minf(viewport_size.x - 96.0, 820.0 * s)
	_floor_subtitle.size = Vector2(sub_w, 42.0 * s)
	_floor_subtitle.position = Vector2((viewport_size.x - sub_w) * 0.5, cursor_y)
	_floor_subtitle.add_theme_font_size_override("font_size", maxi(11, roundi(14.0 * s)))


func _set_cutscene_layers_visible(shown: bool) -> void:
	_artwork_clip.visible = shown
	_flash_veil.visible = shown
	_top_curtain.visible = shown
	_bottom_curtain.visible = shown
	_crest_emblem.visible = shown
	_rule_left.visible = shown
	_rule_right.visible = shown
	_act_label.visible = shown
	_floor_title.visible = shown
	_chapter_title.visible = shown
	_floor_subtitle.visible = shown


func _draw_embers() -> void:
	if not _is_playing_cutscene:
		return
	var area := _ember_layer.size
	if area.x <= 0.0 or area.y <= 0.0:
		return
	var s := area.x / 1280.0
	for ember in _embers:
		var pos := Vector2(float(ember["nx"]) * area.x, float(ember["ny"]) * area.y)
		var pulse := 0.45 + 0.55 * sin(_cutscene_elapsed * 4.5 + float(ember["phase"]))
		var base_color := _ember_secondary if bool(ember["use_secondary"]) else _ember_primary
		var r := float(ember["radius"]) * s
		_ember_layer.draw_circle(pos, r * 2.1, Color(base_color.r, base_color.g, base_color.b, 0.18 * pulse))
		_ember_layer.draw_circle(pos, r, Color(base_color.r, base_color.g, base_color.b, 0.85 * pulse))


func _draw_depth_track() -> void:
	var track_size := _depth_track.size
	if track_size.x <= 0.0 or track_size.y <= 0.0:
		return
	var cy := track_size.y * 0.5
	var margin_x := 28.0
	var span_x := maxf(40.0, track_size.x - margin_x * 2.0)
	var step := span_x / 9.0

	# Connecting iron rail line
	_depth_track.draw_line(
		Vector2(margin_x, cy),
		Vector2(margin_x + span_x, cy),
		Color(0.28, 0.18, 0.24, 0.55),
		1.5
	)
	var progress_x := margin_x + step * float(clampi(_active_floor_number - 1, 0, 9))
	_depth_track.draw_line(
		Vector2(margin_x, cy),
		Vector2(progress_x, cy),
		Color(_active_accent.r, _active_accent.g, _active_accent.b, 0.85),
		2.0
	)

	var pulse := 0.5 + 0.5 * sin(_cutscene_elapsed * 6.0)
	for floor_idx in range(1, 11):
		var px := margin_x + step * float(floor_idx - 1)
		var center := Vector2(px, cy)
		var is_boss := floor_idx == 10
		var is_current := floor_idx == _active_floor_number
		var is_cleared := floor_idx < _active_floor_number
		var radius := (7.5 if is_boss else 5.0)
		if is_current:
			radius += 2.2
			var halo_r := radius + 4.0 + pulse * 3.0
			_depth_track.draw_polygon(
				_diamond_points(center, halo_r),
				PackedColorArray([Color(_active_accent.r, _active_accent.g, _active_accent.b, 0.25 + 0.20 * pulse)])
			)

		var fill := Color("241822")
		var outline := Color("553945")
		if is_current:
			fill = _active_accent
			outline = Color("fff2e6")
		elif is_cleared:
			fill = _active_accent.darkened(0.45)
			outline = _active_accent.darkened(0.15)
		elif is_boss:
			fill = Color("3a121e")
			outline = Color("b6384c")

		var pts := _diamond_points(center, radius)
		_depth_track.draw_polygon(pts, PackedColorArray([fill]))
		var closed := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
		_depth_track.draw_polyline(closed, outline, 1.4, true)


func _diamond_points(center: Vector2, radius: float) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0.0, -radius),
		center + Vector2(radius, 0.0),
		center + Vector2(0.0, radius),
		center + Vector2(-radius, 0.0),
	])


func _track_tween() -> Tween:
	var tween := create_tween()
	_active_tweens.append(tween)
	return tween


func _kill_active_tweens() -> void:
	for tween in _active_tweens:
		if is_instance_valid(tween) and tween.is_running():
			tween.kill()
	_active_tweens.clear()
