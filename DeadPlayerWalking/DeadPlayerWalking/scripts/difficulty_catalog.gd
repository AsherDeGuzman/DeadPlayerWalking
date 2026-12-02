extends RefCounted
class_name DifficultyCatalog

const DIFFICULTY_ORDER: Array[String] = ["easy", "medium", "hard", "insane"]
const DEFAULT_DIFFICULTY := "medium"

const LOCK_SEAL_ICON_PATH := "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Lock Seal.png"
const CLEARED_CROWN_ICON_PATH := "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Cleared Crown.png"
const ASCENSION_BANNER_PATH := "res://ASSETS/UI ASSETS/Difficulty/Banner — Difficulty Ascension.png"

const DIFFICULTY_DEFINITIONS := {
	"easy": {
		"id": "easy",
		"rank": 0,
		"name": "EASY",
		"title": "MERCIFUL DESCENT",
		"description": "Forgiving foe vitality and gentler strikes for learning the dungeon's depths.",
		"mob_health_mult": 0.70,
		"mob_damage_mult": 0.70,
		"mob_speed_mult": 0.88,
		"mob_cooldown_mult": 1.15,
		"reward_mult": 1.00,
		"accent": Color("46d896"),
		"secondary": Color("c8ffe4"),
		"icon_path": "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Easy.png",
	},
	"medium": {
		"id": "medium",
		"rank": 1,
		"name": "MEDIUM",
		"title": "INTENDED TRIAL",
		"description": "Standard dungeon balance across all ten floors, mini-bosses, and the Hollow Warden.",
		"mob_health_mult": 1.00,
		"mob_damage_mult": 1.00,
		"mob_speed_mult": 1.00,
		"mob_cooldown_mult": 1.00,
		"reward_mult": 1.00,
		"accent": Color("f0b844"),
		"secondary": Color("fff0ba"),
		"icon_path": "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Medium.png",
	},
	"hard": {
		"id": "hard",
		"rank": 2,
		"name": "HARD",
		"title": "BLOODIED GAUNTLET",
		"description": "Fortified foes with deadlier blows and faster pursuit. +25% Scrap earned.",
		"mob_health_mult": 1.45,
		"mob_damage_mult": 1.35,
		"mob_speed_mult": 1.10,
		"mob_cooldown_mult": 0.90,
		"reward_mult": 1.25,
		"accent": Color("ff465e"),
		"secondary": Color("ffd4dc"),
		"icon_path": "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Hard.png",
	},
	"insane": {
		"id": "insane",
		"rank": 3,
		"name": "INSANE",
		"title": "ABYSSAL NIGHTMARE",
		"description": "Maximum brutality. Double enemy HP, lethal strikes, and relentless tempo. +50% Scrap.",
		"mob_health_mult": 2.00,
		"mob_damage_mult": 1.75,
		"mob_speed_mult": 1.20,
		"mob_cooldown_mult": 0.80,
		"reward_mult": 1.50,
		"accent": Color("c852ff"),
		"secondary": Color("f2d6ff"),
		"icon_path": "res://ASSETS/UI ASSETS/Difficulty/Difficulty — Insane.png",
	},
}


static func is_valid_difficulty(difficulty_id: String) -> bool:
	return DIFFICULTY_DEFINITIONS.has(difficulty_id.strip_edges().to_lower())


static func normalize_difficulty(difficulty_id: String) -> String:
	var key := difficulty_id.strip_edges().to_lower()
	return key if DIFFICULTY_DEFINITIONS.has(key) else DEFAULT_DIFFICULTY


static func get_difficulty_def(difficulty_id: String) -> Dictionary:
	return DIFFICULTY_DEFINITIONS[normalize_difficulty(difficulty_id)] as Dictionary


static func get_difficulty_rank(difficulty_id: String) -> int:
	return int(get_difficulty_def(difficulty_id)["rank"])


static func can_ascend(current_id: String, target_id: String) -> bool:
	if not is_valid_difficulty(target_id):
		return false
	return get_difficulty_rank(target_id) > get_difficulty_rank(current_id)


static func get_higher_difficulties(current_id: String) -> Array[String]:
	var current_rank := get_difficulty_rank(current_id)
	var higher: Array[String] = []
	for diff_id in DIFFICULTY_ORDER:
		if get_difficulty_rank(diff_id) > current_rank:
			higher.append(diff_id)
	return higher


static func get_next_difficulty(current_id: String) -> String:
	var higher := get_higher_difficulties(current_id)
	return higher[0] if not higher.is_empty() else ""


static func format_multiplier_summary(difficulty_id: String) -> String:
	var ddef := get_difficulty_def(difficulty_id)
	return "HP %.2f× · DMG %.2f× · SPD %.2f×" % [
		float(ddef["mob_health_mult"]),
		float(ddef["mob_damage_mult"]),
		float(ddef["mob_speed_mult"]),
	]


static func format_compact_modifiers(difficulty_id: String) -> String:
	var ddef := get_difficulty_def(difficulty_id)
	var hp_pct := roundi((float(ddef["mob_health_mult"]) - 1.0) * 100.0)
	var dmg_pct := roundi((float(ddef["mob_damage_mult"]) - 1.0) * 100.0)
	var spd_pct := roundi((float(ddef["mob_speed_mult"]) - 1.0) * 100.0)
	if hp_pct == 0 and dmg_pct == 0 and spd_pct == 0:
		return "BASE MOB STATS (100%)"
	return "HP %+d%% · DMG %+d%% · SPD %+d%%" % [hp_pct, dmg_pct, spd_pct]
