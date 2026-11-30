extends RefCounted
class_name FloorMapProfiles

const MAP_TEXTURES := {
	1: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 01 — Outer Bastion Map.png"),
	2: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 02 — Watchmans Crypt Map.png"),
	3: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 03 — Ossuary Bridge Map.png"),
	4: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 04 — Iron Gatehouse Map.png"),
	5: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 05 — Threshold of the Deep Map.png"),
	6: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 06 — Sunken Catacombs Map.png"),
	7: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 07 — The Crimson Rift Map.png"),
	8: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 08 — Hall of Echoing Graves Map.png"),
	9: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 09 — The Chained Abyss Map.png"),
	10: preload("res://ASSETS/FLOOR MAP ASSETS/Floor 10 — Hollow Warden Sanctum Map.png"),
}

const OBSTACLE_TEXTURES := {
	1: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 01 — Ruined Bastion Pillar.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 01 — Bastion Barricade.png"),
	],
	2: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 02 — Crypt Brazier Pedestal.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 02 — Fallen Crypt Stone.png"),
	],
	3: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 03 — Ossuary Skull Mound.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 03 — Bridge Flame Pillar.png"),
	],
	4: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 04 — Iron Gate Barricade.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 04 — Fallen Knight Relics.png"),
	],
	5: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 05 — Abyssal Monolith.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 05 — Deep Mist Tombstone.png"),
	],
	6: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 06 — Sunken Sarcophagus.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 06 — Flooded Stone Pillar.png"),
	],
	7: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 07 — Crimson Rift Crystal.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 07 — Shattered Basalt Rocks.png"),
	],
	8: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 08 — Echoing Grave Monument.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 08 — Haunted Nave Pillar.png"),
	],
	9: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 09 — Abyssal Chain Anchor.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 09 — Volcanic Spire Rock.png"),
	],
	10: [
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 10 — Sanctum Ritual Brazier.png"),
		preload("res://ASSETS/FLOOR OBSTACLE ASSETS/Floor 10 — Obsidian Throne Pillar.png"),
	],
}

static var _profiles_cache: Dictionary = {}


static func get_profile(floor_number: int) -> Dictionary:
	var key := clampi(floor_number, 1, 10)
	if _profiles_cache.is_empty():
		_build_profiles()
	return _profiles_cache[key] as Dictionary


static func get_map_texture(floor_number: int) -> Texture2D:
	var key := clampi(floor_number, 1, 10)
	return MAP_TEXTURES[key] as Texture2D


static func get_obstacle_textures(floor_number: int) -> Array:
	var key := clampi(floor_number, 1, 10)
	return OBSTACLE_TEXTURES[key] as Array


static func is_exit_edge(a: Vector2, b: Vector2) -> bool:
	return a.y <= 64.0 and b.y <= 64.0 and minf(a.x, b.x) <= 560.0 and maxf(a.x, b.x) >= 720.0


static func is_point_inside_polygon(polygon: PackedVector2Array, point: Vector2, inset_margin: float = 0.0) -> bool:
	if polygon.size() < 3:
		return true
	if not Geometry2D.is_point_in_polygon(point, polygon):
		return false
	if inset_margin <= 0.0:
		return true
	for i in range(polygon.size()):
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		if is_exit_edge(a, b):
			continue
		var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
		if point.distance_to(closest) < inset_margin:
			return false
	return true


static func clamp_point_inside_polygon(
	polygon: PackedVector2Array,
	point: Vector2,
	inset_margin: float = 28.0,
	fallback_center: Vector2 = Vector2(640.0, 380.0)
) -> Vector2:
	if is_point_inside_polygon(polygon, point, inset_margin):
		return point
	var best := point
	if not Geometry2D.is_point_in_polygon(point, polygon):
		var best_dist := INF
		for i in range(polygon.size()):
			var a := polygon[i]
			var b := polygon[(i + 1) % polygon.size()]
			var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
			var d := point.distance_squared_to(closest)
			if d < best_dist:
				best_dist = d
				best = closest
	# Nudge inward toward safe center until strictly inside with margin
	var inward := (fallback_center - best)
	var dist_to_center := inward.length()
	if dist_to_center <= 1.0:
		return fallback_center
	var step_dir := inward / dist_to_center
	for step in range(1, 24):
		var candidate := best + step_dir * (float(step) * 14.0)
		if is_point_inside_polygon(polygon, candidate, inset_margin):
			return candidate
	return fallback_center


static func _build_profiles() -> void:
	_profiles_cache = {
		1: {
			"name": "Outer Bastion",
			"shape_kind": "chamfered_bastion",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(980, 56), Vector2(1180, 175), Vector2(1216, 290),
				Vector2(1152, 360), Vector2(1216, 440), Vector2(1170, 575), Vector2(960, 668),
				Vector2(320, 668), Vector2(110, 575), Vector2(64, 440), Vector2(128, 360),
				Vector2(64, 290), Vector2(100, 175), Vector2(300, 56), Vector2(548, 56),
			]),
			"layouts": [
				[],
				[
					{"rect": Rect2(260, 278, 92, 36), "variant": 1},
					{"rect": Rect2(928, 386, 92, 36), "variant": 0},
				],
				[
					{"rect": Rect2(226, 336, 90, 36), "variant": 0},
					{"rect": Rect2(964, 276, 90, 36), "variant": 1},
					{"rect": Rect2(594, 224, 92, 36), "variant": 0},
				],
				[
					{"rect": Rect2(414, 276, 96, 36), "variant": 1},
					{"rect": Rect2(770, 386, 96, 36), "variant": 1},
					{"rect": Rect2(264, 470, 88, 36), "variant": 0},
					{"rect": Rect2(928, 220, 88, 36), "variant": 0},
				],
			],
			"torch_positions": [Vector2(210, 165), Vector2(1070, 165)],
			"accent_color": Color("ff5a6e"),
		},
		2: {
			"name": "Watchman's Crypt",
			"shape_kind": "catacomb_cross",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(860, 56), Vector2(890, 178), Vector2(1188, 198),
				Vector2(1218, 355), Vector2(1188, 515), Vector2(900, 535), Vector2(860, 664),
				Vector2(420, 664), Vector2(380, 535), Vector2(92, 515), Vector2(62, 355),
				Vector2(92, 198), Vector2(390, 178), Vector2(420, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(240, 336, 86, 38), "variant": 0},
					{"rect": Rect2(954, 336, 86, 38), "variant": 0},
				],
				[
					{"rect": Rect2(380, 250, 90, 36), "variant": 0},
					{"rect": Rect2(810, 424, 90, 36), "variant": 1},
					{"rect": Rect2(198, 396, 84, 36), "variant": 1},
				],
				[
					{"rect": Rect2(390, 424, 90, 36), "variant": 1},
					{"rect": Rect2(800, 250, 90, 36), "variant": 0},
					{"rect": Rect2(986, 392, 84, 36), "variant": 0},
				],
				[
					{"rect": Rect2(215, 290, 84, 36), "variant": 0},
					{"rect": Rect2(980, 290, 84, 36), "variant": 0},
					{"rect": Rect2(442, 460, 88, 36), "variant": 1},
					{"rect": Rect2(750, 460, 88, 36), "variant": 1},
				],
			],
			"torch_positions": [Vector2(412, 172), Vector2(868, 172)],
			"accent_color": Color("ff5a6e"),
		},
		3: {
			"name": "Ossuary Bridge",
			"shape_kind": "ossuary_bridge",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(1035, 56), Vector2(1095, 165), Vector2(955, 245),
				Vector2(945, 315), Vector2(1020, 360), Vector2(945, 405), Vector2(955, 480),
				Vector2(1095, 558), Vector2(1035, 664), Vector2(245, 664), Vector2(185, 558),
				Vector2(325, 480), Vector2(335, 405), Vector2(260, 360), Vector2(335, 315),
				Vector2(325, 245), Vector2(185, 165), Vector2(245, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(396, 338, 84, 38), "variant": 1},
					{"rect": Rect2(800, 338, 84, 38), "variant": 1},
				],
				[
					{"rect": Rect2(330, 162, 88, 36), "variant": 0},
					{"rect": Rect2(862, 514, 88, 36), "variant": 0},
					{"rect": Rect2(442, 338, 82, 36), "variant": 1},
				],
				[
					{"rect": Rect2(862, 162, 88, 36), "variant": 0},
					{"rect": Rect2(330, 514, 88, 36), "variant": 0},
					{"rect": Rect2(756, 338, 82, 36), "variant": 1},
				],
				[
					{"rect": Rect2(404, 242, 84, 36), "variant": 1},
					{"rect": Rect2(792, 434, 84, 36), "variant": 1},
					{"rect": Rect2(354, 540, 88, 36), "variant": 0},
					{"rect": Rect2(838, 162, 88, 36), "variant": 0},
				],
			],
			"torch_positions": [Vector2(342, 355), Vector2(938, 355)],
			"accent_color": Color("ff6270"),
		},
		4: {
			"name": "The Iron Gatehouse",
			"shape_kind": "octagonal_gatehouse",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(925, 56), Vector2(1060, 138), Vector2(1212, 245),
				Vector2(1212, 475), Vector2(1060, 582), Vector2(915, 664), Vector2(365, 664),
				Vector2(220, 582), Vector2(68, 475), Vector2(68, 245), Vector2(220, 138),
				Vector2(355, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(340, 290, 96, 36), "variant": 0},
					{"rect": Rect2(844, 290, 96, 36), "variant": 0},
				],
				[
					{"rect": Rect2(240, 344, 96, 36), "variant": 0},
					{"rect": Rect2(944, 344, 96, 36), "variant": 0},
					{"rect": Rect2(594, 444, 92, 36), "variant": 1},
				],
				[
					{"rect": Rect2(404, 232, 92, 36), "variant": 1},
					{"rect": Rect2(784, 232, 92, 36), "variant": 1},
					{"rect": Rect2(316, 444, 96, 36), "variant": 0},
					{"rect": Rect2(868, 444, 96, 36), "variant": 0},
				],
				[
					{"rect": Rect2(244, 274, 92, 36), "variant": 0},
					{"rect": Rect2(944, 412, 92, 36), "variant": 0},
					{"rect": Rect2(772, 246, 90, 36), "variant": 1},
					{"rect": Rect2(418, 452, 90, 36), "variant": 1},
				],
			],
			"torch_positions": [Vector2(246, 178), Vector2(1034, 178)],
			"accent_color": Color("ff4f64"),
		},
		5: {
			"name": "Threshold of the Deep",
			"shape_kind": "cavern_overlook",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(940, 62), Vector2(1110, 128), Vector2(1218, 250),
				Vector2(1165, 372), Vector2(1222, 488), Vector2(1092, 608), Vector2(885, 664),
				Vector2(445, 664), Vector2(275, 618), Vector2(162, 512), Vector2(240, 415),
				Vector2(112, 318), Vector2(154, 198), Vector2(338, 102), Vector2(465, 56),
				Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(332, 254, 90, 38), "variant": 0},
					{"rect": Rect2(882, 412, 90, 38), "variant": 1},
				],
				[
					{"rect": Rect2(354, 448, 88, 38), "variant": 1},
					{"rect": Rect2(854, 236, 92, 38), "variant": 0},
					{"rect": Rect2(982, 466, 86, 38), "variant": 1},
				],
				[
					{"rect": Rect2(268, 266, 90, 38), "variant": 0},
					{"rect": Rect2(936, 266, 90, 38), "variant": 0},
					{"rect": Rect2(468, 468, 86, 38), "variant": 1},
					{"rect": Rect2(786, 468, 86, 38), "variant": 1},
				],
				[
					{"rect": Rect2(446, 234, 92, 38), "variant": 0},
					{"rect": Rect2(822, 336, 92, 38), "variant": 0},
					{"rect": Rect2(340, 464, 86, 38), "variant": 1},
				],
			],
			"torch_positions": [Vector2(348, 150), Vector2(1042, 168)],
			"accent_color": Color("7cd4ff"),
		},
		6: {
			"name": "Sunken Catacombs",
			"shape_kind": "sunken_causeway",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(890, 56), Vector2(945, 155), Vector2(1145, 190),
				Vector2(1195, 300), Vector2(1040, 375), Vector2(1185, 472), Vector2(1120, 602),
				Vector2(880, 664), Vector2(390, 664), Vector2(210, 585), Vector2(185, 458),
				Vector2(288, 385), Vector2(96, 305), Vector2(132, 178), Vector2(345, 128),
				Vector2(415, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(238, 240, 96, 38), "variant": 0},
					{"rect": Rect2(920, 462, 96, 38), "variant": 0},
				],
				[
					{"rect": Rect2(358, 462, 88, 38), "variant": 1},
					{"rect": Rect2(892, 244, 96, 38), "variant": 0},
					{"rect": Rect2(452, 224, 86, 38), "variant": 1},
				],
				[
					{"rect": Rect2(246, 250, 92, 38), "variant": 0},
					{"rect": Rect2(932, 250, 88, 38), "variant": 1},
					{"rect": Rect2(332, 474, 92, 38), "variant": 0},
					{"rect": Rect2(882, 474, 88, 38), "variant": 1},
				],
				[
					{"rect": Rect2(416, 286, 92, 38), "variant": 0},
					{"rect": Rect2(776, 408, 92, 38), "variant": 0},
					{"rect": Rect2(954, 242, 86, 38), "variant": 1},
				],
			],
			"torch_positions": [Vector2(362, 152), Vector2(928, 174)],
			"accent_color": Color("82ccf5"),
		},
		7: {
			"name": "The Crimson Rift",
			"shape_kind": "crimson_rift_canyon",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(965, 64), Vector2(1148, 154), Vector2(1065, 258),
				Vector2(1220, 355), Vector2(1118, 468), Vector2(1182, 578), Vector2(945, 664),
				Vector2(342, 664), Vector2(132, 572), Vector2(218, 456), Vector2(72, 358),
				Vector2(195, 248), Vector2(118, 146), Vector2(328, 66), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(354, 272, 88, 38), "variant": 0},
					{"rect": Rect2(838, 406, 88, 38), "variant": 0},
				],
				[
					{"rect": Rect2(292, 344, 92, 38), "variant": 1},
					{"rect": Rect2(896, 344, 92, 38), "variant": 1},
					{"rect": Rect2(596, 224, 88, 38), "variant": 0},
				],
				[
					{"rect": Rect2(370, 214, 88, 38), "variant": 0},
					{"rect": Rect2(822, 214, 88, 38), "variant": 0},
					{"rect": Rect2(340, 474, 92, 38), "variant": 1},
					{"rect": Rect2(848, 474, 92, 38), "variant": 1},
				],
				[
					{"rect": Rect2(430, 310, 88, 38), "variant": 0},
					{"rect": Rect2(762, 310, 88, 38), "variant": 0},
					{"rect": Rect2(292, 488, 92, 38), "variant": 1},
					{"rect": Rect2(896, 488, 92, 38), "variant": 1},
				],
			],
			"torch_positions": [Vector2(296, 134), Vector2(984, 134)],
			"accent_color": Color("ff3352"),
		},
		8: {
			"name": "Hall of Echoing Graves",
			"shape_kind": "colonnade_transept",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(885, 56), Vector2(910, 156), Vector2(1195, 178),
				Vector2(1215, 295), Vector2(1070, 358), Vector2(1215, 422), Vector2(1195, 542),
				Vector2(910, 562), Vector2(885, 664), Vector2(395, 664), Vector2(370, 562),
				Vector2(85, 542), Vector2(65, 422), Vector2(210, 358), Vector2(65, 295),
				Vector2(85, 178), Vector2(370, 156), Vector2(395, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(378, 250, 86, 38), "variant": 1},
					{"rect": Rect2(816, 250, 86, 38), "variant": 1},
					{"rect": Rect2(378, 452, 86, 38), "variant": 0},
					{"rect": Rect2(816, 452, 86, 38), "variant": 0},
				],
				[
					{"rect": Rect2(198, 232, 86, 38), "variant": 0},
					{"rect": Rect2(996, 466, 86, 38), "variant": 0},
					{"rect": Rect2(446, 342, 84, 38), "variant": 1},
					{"rect": Rect2(750, 342, 84, 38), "variant": 1},
				],
				[
					{"rect": Rect2(996, 232, 86, 38), "variant": 0},
					{"rect": Rect2(198, 466, 86, 38), "variant": 0},
					{"rect": Rect2(390, 290, 84, 38), "variant": 1},
					{"rect": Rect2(806, 412, 84, 38), "variant": 1},
				],
				[
					{"rect": Rect2(204, 240, 84, 38), "variant": 0},
					{"rect": Rect2(992, 240, 84, 38), "variant": 0},
					{"rect": Rect2(204, 468, 84, 38), "variant": 0},
					{"rect": Rect2(992, 468, 84, 38), "variant": 0},
				],
			],
			"torch_positions": [Vector2(390, 166), Vector2(890, 166)],
			"accent_color": Color("ff4466"),
		},
		9: {
			"name": "The Chained Abyss",
			"shape_kind": "chained_abyss_span",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(1045, 56), Vector2(1178, 162), Vector2(1120, 295),
				Vector2(1192, 398), Vector2(1040, 520), Vector2(965, 664), Vector2(335, 664),
				Vector2(182, 578), Vector2(96, 442), Vector2(196, 336), Vector2(118, 224),
				Vector2(252, 118), Vector2(415, 56), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(316, 424, 94, 38), "variant": 0},
					{"rect": Rect2(870, 242, 94, 38), "variant": 0},
				],
				[
					{"rect": Rect2(280, 232, 90, 38), "variant": 1},
					{"rect": Rect2(884, 444, 90, 38), "variant": 1},
					{"rect": Rect2(594, 232, 92, 38), "variant": 0},
				],
				[
					{"rect": Rect2(396, 280, 92, 38), "variant": 0},
					{"rect": Rect2(792, 396, 92, 38), "variant": 0},
					{"rect": Rect2(264, 468, 88, 38), "variant": 1},
					{"rect": Rect2(932, 186, 88, 38), "variant": 1},
				],
				[
					{"rect": Rect2(328, 224, 92, 38), "variant": 0},
					{"rect": Rect2(860, 224, 92, 38), "variant": 1},
					{"rect": Rect2(364, 466, 92, 38), "variant": 1},
					{"rect": Rect2(820, 466, 92, 38), "variant": 0},
				],
			],
			"torch_positions": [Vector2(304, 146), Vector2(1018, 146)],
			"accent_color": Color("ff5248"),
		},
		10: {
			"name": "Sanctum of the Hollow Warden",
			"shape_kind": "ritual_sanctum",
			"polygon": PackedVector2Array([
				Vector2(732, 56), Vector2(915, 74), Vector2(1086, 154), Vector2(1192, 286),
				Vector2(1206, 434), Vector2(1112, 566), Vector2(945, 650), Vector2(745, 672),
				Vector2(535, 672), Vector2(335, 650), Vector2(168, 566), Vector2(74, 434),
				Vector2(88, 286), Vector2(194, 154), Vector2(365, 74), Vector2(548, 56),
			]),
			"layouts": [
				[
					{"rect": Rect2(342, 336, 90, 38), "variant": 0},
					{"rect": Rect2(848, 336, 90, 38), "variant": 0},
				],
				[
					{"rect": Rect2(354, 240, 90, 38), "variant": 1},
					{"rect": Rect2(836, 436, 90, 38), "variant": 1},
					{"rect": Rect2(262, 436, 86, 38), "variant": 0},
				],
				[
					{"rect": Rect2(836, 240, 90, 38), "variant": 1},
					{"rect": Rect2(354, 436, 90, 38), "variant": 1},
					{"rect": Rect2(932, 436, 86, 38), "variant": 0},
				],
				[
					{"rect": Rect2(348, 242, 88, 38), "variant": 0},
					{"rect": Rect2(844, 242, 88, 38), "variant": 0},
					{"rect": Rect2(348, 444, 88, 38), "variant": 1},
					{"rect": Rect2(844, 444, 88, 38), "variant": 1},
				],
			],
			"torch_positions": [Vector2(288, 166), Vector2(992, 166)],
			"accent_color": Color("ff2b4a"),
		},
	}
