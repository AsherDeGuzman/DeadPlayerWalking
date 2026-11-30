extends Node
class_name PersistentRunManager

signal run_finished(completed: bool, reward: int, total_points: int, recorded_echo: bool)
signal progression_changed

const SAVE_PATH := "user://dead_player_walking.cfg"
const MAX_PROFILE_NAME_LENGTH := 20
const LEGACY_PROFILE_NAME := "Survivor"
const FLOOR_CLEAR_REWARD := 35
const DEATH_REWARD := 15
const FLOOR_BOSS_BONUSES := {5: 65, 10: 200}
const FLOOR_COUNT := 10
const MAX_ROOMS_PER_FLOOR := 8

# Peasant / commoner starting stats — weak at Level 0 so the player must die, gather Scrap & Souls, and forge strength
const BASE_MAX_HEALTH := 60
const HEALTH_PER_LEVEL := 20
const BASE_ATTACK_DAMAGE := 5
const DAMAGE_PER_LEVEL := 3
const BASE_MOVE_SPEED := 185.0
const SPEED_PER_LEVEL := 10.0
const WEAPON_DAMAGE_STEP := 0.16

# Progressive Scrap costs: cost(lv) = round_to_5(base * growth^lv)
const UPGRADE_COSTS := {
	"health": 30,
	"damage": 40,
	"speed": 35,
	"dungeon_edge": 50,
	"warden_crossbow": 50,
}
const UPGRADE_COST_GROWTH := {
	"health": 1.42,
	"damage": 1.45,
	"speed": 1.45,
	"dungeon_edge": 1.48,
	"warden_crossbow": 1.48,
}
const UPGRADE_MAX_LEVELS := {
	"health": 12,
	"damage": 12,
	"speed": 8,
	"dungeon_edge": 8,
	"warden_crossbow": 8,
}
const UPGRADE_DEFINITIONS := {
	"health": {"name": "VITALS", "description": "+20 maximum health", "stat": "max_health"},
	"damage": {"name": "EDGE", "description": "+3 base attack damage", "stat": "attack_damage"},
	"speed": {"name": "MOBILITY", "description": "+10 movement speed", "stat": "move_speed"},
	"dungeon_edge": {"name": "DUNGEON EDGE", "description": "+16% sword damage", "stat": "sword_damage_multiplier"},
	"warden_crossbow": {"name": "WARDEN CROSSBOW", "description": "+16% bolt damage", "stat": "crossbow_damage_multiplier"},
}

# Skill Mastery Upgrades — funded by rare Soul currency dropped by mobs (10% chance) with progressive Soul cost
const SKILL_UPGRADE_MAX_LEVEL := 5
const SKILL_UPGRADE_COST_TABLE: Array[int] = [1, 2, 4, 7, 11]
const SKILL_UPGRADE_ORDER: Array[String] = [
	"rending_dash",
	"spinning_blade",
	"ground_impact",
	"phantom_vault",
	"volley",
	"shadow_shot",
]
const SKILL_UPGRADE_DEFINITIONS := {
	"rending_dash": {
		"name": "RENDING DASH",
		"weapon": "SWORD SKILL 1",
		"description": "+20% mutilation dmg, -6% cooldown",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Rending Dash.png",
	},
	"spinning_blade": {
		"name": "SPINNING BLADE",
		"weapon": "SWORD SKILL 2",
		"description": "+20% spin dmg, +12px radius",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Spinning Blade.png",
	},
	"ground_impact": {
		"name": "GROUND IMPACT",
		"weapon": "SWORD SKILL 3",
		"description": "+22% slam dmg, +0.15s stun",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Ground Impact.png",
	},
	"phantom_vault": {
		"name": "PHANTOM VAULT",
		"weapon": "CROSSBOW SKILL 1",
		"description": "+20% bolt dmg, -6% cooldown",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Phantom Vault.png",
	},
	"volley": {
		"name": "VOLLEY",
		"weapon": "CROSSBOW SKILL 2",
		"description": "+18% dmg, +1 bolt every 2 ranks",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Volley.png",
	},
	"shadow_shot": {
		"name": "SHADOW SHOT",
		"weapon": "CROSSBOW SKILL 3",
		"description": "+22% dmg, +1 pierce every 2 ranks",
		"icon_path": "res://ASSETS/SKILL ASSETS/Skill Upgrade Icons/Upgrade Icon — Shadow Shot.png",
	},
}

var points: int = 0
var souls: int = 0
var attempts: int = 0
var upgrade_levels: Dictionary = {
	"health": 0,
	"damage": 0,
	"speed": 0,
	"dungeon_edge": 0,
	"warden_crossbow": 0,
}
var skill_upgrade_levels: Dictionary = {
	"rending_dash": 0,
	"spinning_blade": 0,
	"ground_impact": 0,
	"phantom_vault": 0,
	"volley": 0,
	"shadow_shot": 0,
}
var echo_records: Array[Dictionary] = []
var run_active: bool = false
var music_volume := 1.0
var sfx_volume := 1.0
var active_profile_name := ""
var entry_tutorial_completed := false
var _run_reward := 0
var _run_souls_earned := 0
var _cleared_floors: Dictionary = {}
var _profiles: Dictionary = {}


func _ready() -> void:
	_load_progress()


func get_player_stats() -> Dictionary:
	return {
		"max_health": BASE_MAX_HEALTH + int(upgrade_levels["health"]) * HEALTH_PER_LEVEL,
		"attack_damage": BASE_ATTACK_DAMAGE + int(upgrade_levels["damage"]) * DAMAGE_PER_LEVEL,
		"move_speed": BASE_MOVE_SPEED + float(int(upgrade_levels["speed"])) * SPEED_PER_LEVEL,
		"sword_damage_multiplier": 1.0 + float(int(upgrade_levels["dungeon_edge"])) * WEAPON_DAMAGE_STEP,
		"crossbow_damage_multiplier": 1.0 + float(int(upgrade_levels["warden_crossbow"])) * WEAPON_DAMAGE_STEP,
		"skill_upgrades": skill_upgrade_levels.duplicate(true),
	}


func get_progress_snapshot() -> Dictionary:
	return {
		"profile": active_profile_name,
		"points": points,
		"souls": souls,
		"attempts": attempts,
		"upgrades": upgrade_levels.duplicate(true),
		"skill_upgrades": skill_upgrade_levels.duplicate(true),
		"echo_count": echo_records.size(),
		"entry_tutorial_completed": entry_tutorial_completed,
	}


func get_profiles() -> Array[String]:
	var names: Array[String] = []
	for profile in _profiles.values():
		if typeof(profile) == TYPE_DICTIONARY:
			var username := str(profile.get("username", ""))
			if not username.is_empty():
				names.append(username)
	names.sort()
	return names


func get_profile_summary(username: String) -> Dictionary:
	var profile_key := _profile_key(username)
	if not _profiles.has(profile_key):
		return {}
	var profile: Dictionary = _profiles[profile_key] as Dictionary
	var echoes: Variant = profile.get("echoes", [])
	var echo_count: int = (echoes as Array).size() if typeof(echoes) == TYPE_ARRAY else 0
	return {
		"username": str(profile.get("username", username)),
		"attempts": int(profile.get("attempts", 0)),
		"points": int(profile.get("points", 0)),
		"souls": int(profile.get("souls", 0)),
		"echo_count": echo_count,
	}


func mark_entry_tutorial_completed() -> bool:
	if entry_tutorial_completed:
		return true
	if active_profile_name.is_empty():
		push_warning("The entry tutorial cannot be recorded without an active profile.")
		return false

	entry_tutorial_completed = true
	if _save_progress():
		return true

	entry_tutorial_completed = false
	var profile_key := _profile_key(active_profile_name)
	if _profiles.has(profile_key):
		var profile: Dictionary = (_profiles[profile_key] as Dictionary).duplicate(true)
		profile["entry_tutorial_completed"] = false
		_profiles[profile_key] = profile
	return false


func validate_profile_name(username: String) -> String:
	var normalized_name := username.strip_edges()
	if normalized_name.is_empty():
		return "Enter a username."
	if normalized_name.length() > MAX_PROFILE_NAME_LENGTH:
		return "Use %d characters or fewer." % MAX_PROFILE_NAME_LENGTH
	if normalized_name.contains("\n") or normalized_name.contains("\r"):
		return "Usernames must fit on one line."
	if _profiles.has(_profile_key(normalized_name)):
		return "That username already exists. Select it from saved profiles."
	return ""


func create_profile(username: String) -> bool:
	var validation_error := validate_profile_name(username)
	if not validation_error.is_empty():
		return false
	var previous_profile_name := active_profile_name
	if not previous_profile_name.is_empty() and not _save_progress():
		return false

	var normalized_name := username.strip_edges()
	var profile_key := _profile_key(normalized_name)
	_profiles[profile_key] = _empty_profile_data(normalized_name)
	active_profile_name = normalized_name
	_apply_profile(_profiles[profile_key] as Dictionary)
	if _save_progress():
		return true

	_profiles.erase(profile_key)
	active_profile_name = previous_profile_name
	if previous_profile_name.is_empty():
		_reset_progress()
	else:
		_apply_profile(_profiles[_profile_key(previous_profile_name)] as Dictionary)
	return false


func select_profile(username: String) -> bool:
	var profile_key := _profile_key(username)
	if not _profiles.has(profile_key):
		return false
	if not active_profile_name.is_empty() and not _save_progress():
		return false
	active_profile_name = str((_profiles[profile_key] as Dictionary).get("username", username))
	_apply_profile(_profiles[profile_key] as Dictionary)
	return true


func delete_profile(username: String) -> bool:
	if run_active:
		push_warning("A profile cannot be deleted while a run is active.")
		return false
	var profile_key := _profile_key(username)
	if not _profiles.has(profile_key):
		return false
	if not active_profile_name.is_empty() and not _save_progress():
		return false

	var previous_profiles := _profiles.duplicate(true)
	var previous_active_profile := active_profile_name
	_profiles.erase(profile_key)
	if _profile_key(active_profile_name) == profile_key:
		active_profile_name = ""
		_reset_progress()
	if not _write_store():
		_profiles = previous_profiles
		active_profile_name = previous_active_profile
		if previous_active_profile.is_empty():
			_reset_progress()
		else:
			_apply_profile(_profiles[_profile_key(previous_active_profile)] as Dictionary)
		return false
	progression_changed.emit()
	return true


func set_audio_volumes(music: float, effects: float) -> void:
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(effects, 0.0, 1.0)


func save_settings() -> void:
	_save_progress()


func get_upgrade_level(upgrade: String) -> int:
	if not upgrade_levels.has(upgrade):
		return 0
	return int(upgrade_levels[upgrade])


func is_upgrade_maxed(upgrade: String) -> bool:
	return UPGRADE_MAX_LEVELS.has(upgrade) and get_upgrade_level(upgrade) >= int(UPGRADE_MAX_LEVELS[upgrade])


func get_upgrade_cost(upgrade: String) -> int:
	if not UPGRADE_COSTS.has(upgrade):
		return 0
	var base_cost := int(UPGRADE_COSTS[upgrade])
	var level := get_upgrade_level(upgrade)
	var growth := float(UPGRADE_COST_GROWTH.get(upgrade, 1.45))
	if level <= 0:
		return base_cost
	var raw_cost := float(base_cost) * pow(growth, float(level))
	return maxi(base_cost + level * 5, roundi(raw_cost / 5.0) * 5)


func get_skill_upgrade_level(skill_id: String) -> int:
	if not skill_upgrade_levels.has(skill_id):
		return 0
	return int(skill_upgrade_levels[skill_id])


func is_skill_upgrade_maxed(skill_id: String) -> bool:
	return SKILL_UPGRADE_DEFINITIONS.has(skill_id) and get_skill_upgrade_level(skill_id) >= SKILL_UPGRADE_MAX_LEVEL


func get_skill_upgrade_cost(skill_id: String) -> int:
	if not SKILL_UPGRADE_DEFINITIONS.has(skill_id):
		return 0
	var level := get_skill_upgrade_level(skill_id)
	if level >= SKILL_UPGRADE_COST_TABLE.size():
		return int(SKILL_UPGRADE_COST_TABLE[SKILL_UPGRADE_COST_TABLE.size() - 1])
	return int(SKILL_UPGRADE_COST_TABLE[maxi(0, level)])


func purchase_skill_upgrade(skill_id: String) -> bool:
	if not SKILL_UPGRADE_DEFINITIONS.has(skill_id) or not skill_upgrade_levels.has(skill_id):
		push_warning("Unknown skill upgrade requested: %s" % skill_id)
		return false
	if is_skill_upgrade_maxed(skill_id):
		return false
	var cost := get_skill_upgrade_cost(skill_id)
	if souls < cost:
		return false
	souls -= cost
	skill_upgrade_levels[skill_id] = int(skill_upgrade_levels[skill_id]) + 1
	_save_progress()
	progression_changed.emit()
	return true


func get_echo_records() -> Array[Dictionary]:
	return echo_records.duplicate(true)


func begin_run() -> int:
	if run_active:
		push_warning("A run is already active; the duplicate start request was ignored.")
		return attempts
	run_active = true
	_run_reward = 0
	_run_souls_earned = 0
	_cleared_floors.clear()
	attempts += 1
	_save_progress()
	return attempts


func award_scrap(amount: int) -> int:
	if not run_active or amount <= 0:
		return 0
	var safe_amount := maxi(0, amount)
	_run_reward += safe_amount
	points += safe_amount
	_save_progress()
	progression_changed.emit()
	return safe_amount


func award_souls(amount: int) -> int:
	if not run_active or amount <= 0:
		return 0
	var safe_amount := maxi(0, amount)
	_run_souls_earned += safe_amount
	souls += safe_amount
	_save_progress()
	progression_changed.emit()
	return safe_amount


func get_last_run_souls_earned() -> int:
	return _run_souls_earned


func award_floor_clear(floor_number: int) -> int:
	if not run_active:
		push_warning("A floor reward was requested while no run was active.")
		return 0
	if floor_number < 1 or floor_number > FLOOR_COUNT:
		push_warning("A floor reward was requested for an invalid floor: %d." % floor_number)
		return 0
	if _cleared_floors.has(floor_number):
		push_warning("Floor %d was awarded more than once in a run." % floor_number)
		return 0
	if floor_number != _cleared_floors.size() + 1:
		push_warning("Floor %d was cleared out of order." % floor_number)
		return 0

	var reward := FLOOR_CLEAR_REWARD + int(FLOOR_BOSS_BONUSES.get(floor_number, 0))
	_cleared_floors[floor_number] = true
	_run_reward += reward
	points += reward
	_save_progress()
	progression_changed.emit()
	return reward


func finish_run(completed: bool, run_record: Dictionary) -> void:
	if not run_active:
		push_warning("A run outcome was received while no run was active.")
		return

	run_active = false
	if not completed:
		_run_reward += DEATH_REWARD
		points += DEATH_REWARD
	var reward := _run_reward
	var recorded_echo := false

	if not completed:
		var safe_record := _sanitize_record(run_record)
		if not safe_record.is_empty():
			echo_records.append(safe_record)
			recorded_echo = true

	_save_progress()
	run_finished.emit(completed, reward, points, recorded_echo)
	progression_changed.emit()


func purchase_upgrade(upgrade: String) -> bool:
	if not UPGRADE_COSTS.has(upgrade) or not upgrade_levels.has(upgrade):
		push_warning("Unknown permanent upgrade requested: %s" % upgrade)
		return false
	if is_upgrade_maxed(upgrade):
		return false

	var cost := get_upgrade_cost(upgrade)
	if points < cost:
		return false

	points -= cost
	upgrade_levels[upgrade] = int(upgrade_levels[upgrade]) + 1
	_save_progress()
	progression_changed.emit()
	return true


func _sanitize_record(source: Dictionary) -> Dictionary:
	var safe_record := _sanitize_snapshot(source)
	if safe_record.is_empty():
		push_warning("A death snapshot had invalid character statistics and was not saved.")
		return {}
	_copy_death_location(source, safe_record)
	var record_number := maxi(1, attempts)
	safe_record["label"] = "ECHO-%02d" % record_number
	return safe_record


func _load_progress() -> void:
	var config := ConfigFile.new()
	var result := config.load(SAVE_PATH)
	if result == ERR_FILE_NOT_FOUND:
		return
	if result != OK:
		push_warning("Save data could not be loaded (%s); starting with safe defaults." % error_string(result))
		return

	points = maxi(0, int(config.get_value("progress", "points", 0)))
	souls = maxi(0, int(config.get_value("progress", "souls", 0)))
	attempts = maxi(0, int(config.get_value("progress", "attempts", 0)))
	music_volume = clampf(float(config.get_value("settings", "music_volume", 1.0)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("settings", "sfx_volume", 1.0)), 0.0, 1.0)

	var saved_profiles: Variant = config.get_value("profiles", "records", {})
	if typeof(saved_profiles) == TYPE_DICTIONARY:
		for raw_key in saved_profiles:
			if typeof(raw_key) != TYPE_STRING or typeof(saved_profiles[raw_key]) != TYPE_DICTIONARY:
				push_warning("A saved player profile had an invalid key or data and was ignored.")
				continue
			var source: Dictionary = saved_profiles[raw_key]
			var username := str(source.get("username", "")).strip_edges()
			if username.is_empty() or _profile_key(username) != str(raw_key):
				push_warning("A saved player profile had an invalid username and was ignored.")
				continue
			_profiles[str(raw_key)] = _sanitize_profile_data(username, source)
	if not _profiles.is_empty():
		return

	var has_legacy_progress := (
		config.has_section_key("progress", "points")
		or config.has_section_key("progress", "attempts")
		or config.has_section_key("history", "echoes")
	)
	if not has_legacy_progress:
		return

	var legacy_data := {
		"username": LEGACY_PROFILE_NAME,
		"points": config.get_value("progress", "points", 0),
		"souls": config.get_value("progress", "souls", 0),
		"attempts": config.get_value("progress", "attempts", 0),
		"upgrades": config.get_value("progress", "upgrades", {}),
		"skill_upgrades": config.get_value("progress", "skill_upgrades", {}),
		"echoes": config.get_value("history", "echoes", []),
	}
	_profiles[_profile_key(LEGACY_PROFILE_NAME)] = _sanitize_profile_data(LEGACY_PROFILE_NAME, legacy_data)
	_write_store()


func _profile_key(username: String) -> String:
	return username.strip_edges().to_lower()


func _empty_profile_data(username: String) -> Dictionary:
	var empty_upgrades: Dictionary = {}
	for key in upgrade_levels:
		empty_upgrades[key] = 0
	var empty_skill_upgrades: Dictionary = {}
	for key in skill_upgrade_levels:
		empty_skill_upgrades[key] = 0
	return {
		"username": username,
		"points": 0,
		"souls": 0,
		"attempts": 0,
		"upgrades": empty_upgrades,
		"skill_upgrades": empty_skill_upgrades,
		"echoes": [],
		"entry_tutorial_completed": false,
	}


func _sanitize_profile_data(username: String, source: Dictionary) -> Dictionary:
	var safe_upgrades: Dictionary = {}
	var loaded_upgrades: Variant = source.get("upgrades", {})
	for key in upgrade_levels:
		var level := 0
		if typeof(loaded_upgrades) == TYPE_DICTIONARY:
			level = int(loaded_upgrades.get(key, 0))
		safe_upgrades[key] = clampi(level, 0, int(UPGRADE_MAX_LEVELS[key]))

	var safe_skill_upgrades: Dictionary = {}
	var loaded_skill_upgrades: Variant = source.get("skill_upgrades", {})
	for key in skill_upgrade_levels:
		var slevel := 0
		if typeof(loaded_skill_upgrades) == TYPE_DICTIONARY:
			slevel = int(loaded_skill_upgrades.get(key, 0))
		safe_skill_upgrades[key] = clampi(slevel, 0, SKILL_UPGRADE_MAX_LEVEL)

	var safe_echoes: Array[Dictionary] = []
	var loaded_records: Variant = source.get("echoes", [])
	if typeof(loaded_records) == TYPE_ARRAY:
		for item in loaded_records:
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var record := _sanitize_loaded_record(item)
			if not record.is_empty():
				safe_echoes.append(record)
	var saved_tutorial_state: Variant = source.get("entry_tutorial_completed", false)

	return {
		"username": username,
		"points": maxi(0, int(source.get("points", 0))),
		"souls": maxi(0, int(source.get("souls", 0))),
		"attempts": maxi(0, int(source.get("attempts", 0))),
		"upgrades": safe_upgrades,
		"skill_upgrades": safe_skill_upgrades,
		"echoes": safe_echoes,
		"entry_tutorial_completed": (
			bool(saved_tutorial_state) if typeof(saved_tutorial_state) == TYPE_BOOL else false
		),
	}


func _apply_profile(profile: Dictionary) -> void:
	points = int(profile.get("points", 0))
	souls = int(profile.get("souls", 0))
	attempts = int(profile.get("attempts", 0))
	var saved_upgrades: Variant = profile.get("upgrades", {})
	for key in upgrade_levels:
		upgrade_levels[key] = int(saved_upgrades.get(key, 0)) if typeof(saved_upgrades) == TYPE_DICTIONARY else 0
	var saved_skill_upgrades: Variant = profile.get("skill_upgrades", {})
	for key in skill_upgrade_levels:
		skill_upgrade_levels[key] = int(saved_skill_upgrades.get(key, 0)) if typeof(saved_skill_upgrades) == TYPE_DICTIONARY else 0
	echo_records.clear()
	var saved_echoes: Variant = profile.get("echoes", [])
	if typeof(saved_echoes) == TYPE_ARRAY:
		for record in saved_echoes:
			if typeof(record) == TYPE_DICTIONARY:
				echo_records.append(record.duplicate(true))
	entry_tutorial_completed = bool(profile.get("entry_tutorial_completed", false))
	run_active = false
	_run_reward = 0
	_run_souls_earned = 0
	_cleared_floors.clear()


func _reset_progress() -> void:
	points = 0
	souls = 0
	attempts = 0
	for key in upgrade_levels:
		upgrade_levels[key] = 0
	for key in skill_upgrade_levels:
		skill_upgrade_levels[key] = 0
	echo_records.clear()
	entry_tutorial_completed = false
	run_active = false
	_run_reward = 0
	_run_souls_earned = 0
	_cleared_floors.clear()


func _sanitize_loaded_record(source: Dictionary) -> Dictionary:
	var safe_record := _sanitize_snapshot(source)
	if not safe_record.is_empty():
		_copy_death_location(source, safe_record)
	return safe_record


func _copy_death_location(source: Dictionary, target: Dictionary) -> void:
	var floor_number := int(source.get("death_floor", 0))
	var room_number := int(source.get("death_room", 0))
	var source_position: Variant = source.get("death_position", {})
	if (
		floor_number < 1
		or floor_number > FLOOR_COUNT
		or room_number < 1
		or room_number > MAX_ROOMS_PER_FLOOR
		or typeof(source_position) != TYPE_DICTIONARY
	):
		return
	var x_position: Variant = source_position.get("x")
	var y_position: Variant = source_position.get("y")
	if (
		typeof(x_position) not in [TYPE_INT, TYPE_FLOAT]
		or typeof(y_position) not in [TYPE_INT, TYPE_FLOAT]
	):
		return
	target["death_floor"] = floor_number
	target["death_room"] = room_number
	target["death_position"] = {
		"x": clampf(float(x_position), 32.0, 1248.0),
		"y": clampf(float(y_position), 32.0, 688.0),
	}


func _sanitize_snapshot(source: Dictionary) -> Dictionary:
	if not source.has("max_health") or not source.has("attack_damage") or not source.has("move_speed"):
		return {}

	var raw_weapons: Variant = source.get("weapon_archetypes", ["dungeon_edge", "warden_crossbow"])
	if typeof(raw_weapons) != TYPE_ARRAY:
		return {}
	var weapon_archetypes: Array[String] = []
	for item in raw_weapons:
		var weapon_id := str(item)
		if weapon_id in ["dungeon_edge", "warden_crossbow"] and weapon_id not in weapon_archetypes:
			weapon_archetypes.append(weapon_id)
	if weapon_archetypes.is_empty():
		return {}

	var safe_skills: Dictionary = {}
	var raw_skills: Variant = source.get("skill_upgrades", {})
	if typeof(raw_skills) == TYPE_DICTIONARY:
		for key in skill_upgrade_levels:
			safe_skills[key] = clampi(int(raw_skills.get(key, 0)), 0, SKILL_UPGRADE_MAX_LEVEL)

	return {
		"label": str(source.get("label", "ECHO")),
		"max_health": clampi(int(source["max_health"]), 1, 2000),
		"attack_damage": clampi(int(source["attack_damage"]), 1, 500),
		"move_speed": clampf(float(source["move_speed"]), 80.0, 400.0),
		"sword_damage_multiplier": clampf(float(source.get("sword_damage_multiplier", 1.0)), 1.0, 3.0),
		"crossbow_damage_multiplier": clampf(float(source.get("crossbow_damage_multiplier", 1.0)), 1.0, 3.0),
		"skill_upgrades": safe_skills,
		"weapon_archetypes": weapon_archetypes,
	}


func _save_progress() -> bool:
	if not active_profile_name.is_empty():
		_profiles[_profile_key(active_profile_name)] = {
			"username": active_profile_name,
			"points": points,
			"souls": souls,
			"attempts": attempts,
			"upgrades": upgrade_levels.duplicate(true),
			"skill_upgrades": skill_upgrade_levels.duplicate(true),
			"echoes": echo_records.duplicate(true),
			"entry_tutorial_completed": entry_tutorial_completed,
		}
	return _write_store()


func _write_store() -> bool:
	var config := ConfigFile.new()
	var load_result := config.load(SAVE_PATH)
	if load_result != OK and load_result != ERR_FILE_NOT_FOUND:
		push_error("Existing save data could not be opened for update (%s)." % error_string(load_result))
		return false
	config.set_value("profiles", "records", _profiles)
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	if config.has_section("progress"):
		config.erase_section("progress")
	if config.has_section("history"):
		config.erase_section("history")

	var result := config.save(SAVE_PATH)
	if result != OK:
		push_error("Could not save progression to %s (%s)." % [SAVE_PATH, error_string(result)])
		return false
	return true
