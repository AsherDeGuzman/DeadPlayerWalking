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

const HEALTH_PER_LEVEL := 20
const DAMAGE_PER_LEVEL := 2
const SPEED_PER_LEVEL := 10.0
const WEAPON_DAMAGE_STEP := 0.10
const RESOURCE_REGEN_STEP := 0.18

# Kept for backwards compatibility with legacy save fields
const BASE_MAX_HEALTH := 75
const BASE_ATTACK_DAMAGE := 8
const BASE_MOVE_SPEED := 200.0

# Progressive Scrap costs: cost(lv) = round_to_5(base * growth^lv)
const UPGRADE_COSTS := {
	"health": 30,
	"damage": 40,
	"speed": 35,
	"weapon": 50,
	"resource_regen": 35,
}
const UPGRADE_COST_GROWTH := {
	"health": 1.42,
	"damage": 1.45,
	"speed": 1.45,
	"weapon": 1.48,
	"resource_regen": 1.45,
}
const UPGRADE_MAX_LEVELS := {
	"health": 12,
	"damage": 12,
	"speed": 8,
	"weapon": 8,
	"resource_regen": 10,
}
const UPGRADE_DEFINITIONS := {
	"health": {"name": "VITALS", "description": "+20 maximum health", "stat": "max_health"},
	"damage": {"name": "POWER", "description": "+2 base attack damage", "stat": "attack_damage"},
	"speed": {"name": "MOBILITY", "description": "+10 movement speed", "stat": "move_speed"},
	"weapon": {"name": "CLASS WEAPON", "description": "+10% class weapon & skill damage", "stat": "weapon_damage_multiplier"},
	"resource_regen": {"name": "RESOURCE REGEN", "description": "+18% mana & class resource regeneration", "stat": "resource_regen_multiplier"},
}

var points: int = 0
var souls: int = 0
var attempts: int = 0
var player_class: String = "swordsman"
var difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
var cleared_difficulties: Array[String] = []
var first_kill_soul_claimed: bool = false
var upgrade_levels: Dictionary = {
	"health": 0,
	"damage": 0,
	"speed": 0,
	"weapon": 0,
	"resource_regen": 0,
}
var skill_levels: Dictionary = {}
var skill_shards: Dictionary = {}
var equipped_skills: Array[String] = ["", "", ""]
var echo_records: Array[Dictionary] = []
var run_active: bool = false
var music_volume := 1.0
var sfx_volume := 1.0
var active_profile_name := ""
var last_active_profile_name := ""
var entry_tutorial_completed := false
var forge_unlocked := false
var forge_tutorial_completed := false
var echo_revival_tutorial_completed := false
var _last_run_unlocked_forge := false
var _last_run_cleared_difficulty := false
var _last_cleared_difficulty_id := ""
var _run_reward := 0
var _run_souls_earned := 0
var _cleared_floors: Dictionary = {}
var _profiles: Dictionary = {}


func _ready() -> void:
	_load_progress()


func get_class_definition() -> Dictionary:
	return ClassSkillCatalog.get_class_def(player_class)


func get_difficulty() -> String:
	return difficulty


func get_difficulty_definition() -> Dictionary:
	return DifficultyCatalog.get_difficulty_def(difficulty)


func get_cleared_difficulties() -> Array[String]:
	return cleared_difficulties.duplicate()


func has_cleared_difficulty(diff_id: String = "") -> bool:
	var target_id := difficulty if diff_id.is_empty() else DifficultyCatalog.normalize_difficulty(diff_id)
	return target_id in cleared_difficulties


func did_last_run_clear_difficulty() -> bool:
	return _last_run_cleared_difficulty


func get_last_cleared_difficulty_id() -> String:
	return _last_cleared_difficulty_id


func get_higher_difficulties() -> Array[String]:
	return DifficultyCatalog.get_higher_difficulties(difficulty)


func can_ascend_difficulty() -> bool:
	return has_cleared_difficulty(difficulty) and not get_higher_difficulties().is_empty()


func ascend_difficulty(next_difficulty: String) -> bool:
	if run_active:
		push_warning("Difficulty cannot be changed while a run is active.")
		return false
	if not has_cleared_difficulty(difficulty):
		push_warning("You must clear %s difficulty before ascending." % difficulty.to_upper())
		return false
	if not DifficultyCatalog.can_ascend(difficulty, next_difficulty):
		push_warning("Difficulty can only ascend to a strictly higher tier and cannot be reverted.")
		return false
	var target := DifficultyCatalog.normalize_difficulty(next_difficulty)
	var previous := difficulty
	difficulty = target
	if _save_progress():
		progression_changed.emit()
		return true
	difficulty = previous
	return false


func get_player_stats() -> Dictionary:
	var cdef := ClassSkillCatalog.get_class_def(player_class)
	var weapon_mult := 1.0 + float(int(upgrade_levels.get("weapon", 0))) * WEAPON_DAMAGE_STEP
	var regen_mult := 1.0 + float(int(upgrade_levels.get("resource_regen", 0))) * RESOURCE_REGEN_STEP
	return {
		"player_class": player_class,
		"max_health": int(cdef["base_health"]) + int(upgrade_levels.get("health", 0)) * HEALTH_PER_LEVEL,
		"attack_damage": int(cdef["base_damage"]) + int(upgrade_levels.get("damage", 0)) * DAMAGE_PER_LEVEL,
		"move_speed": float(cdef["base_speed"]) + float(int(upgrade_levels.get("speed", 0))) * SPEED_PER_LEVEL,
		"damage_reduction": float(cdef.get("damage_reduction", 0.0)),
		"weapon_damage_multiplier": weapon_mult,
		"sword_damage_multiplier": weapon_mult,
		"crossbow_damage_multiplier": weapon_mult,
		"resource_regen_multiplier": regen_mult,
		"skill_levels": skill_levels.duplicate(true),
		"skill_upgrades": skill_levels.duplicate(true),
		"skill_shards": skill_shards.duplicate(true),
		"equipped_skills": equipped_skills.duplicate(),
	}


func get_progress_snapshot() -> Dictionary:
	return {
		"profile": active_profile_name,
		"player_class": player_class,
		"difficulty": difficulty,
		"cleared_difficulties": cleared_difficulties.duplicate(),
		"can_ascend_difficulty": can_ascend_difficulty(),
		"points": points,
		"souls": souls,
		"attempts": attempts,
		"upgrades": upgrade_levels.duplicate(true),
		"skill_levels": skill_levels.duplicate(true),
		"skill_upgrades": skill_levels.duplicate(true),
		"skill_shards": skill_shards.duplicate(true),
		"equipped_skills": equipped_skills.duplicate(),
		"first_kill_soul_claimed": first_kill_soul_claimed,
		"echo_count": echo_records.size(),
		"entry_tutorial_completed": entry_tutorial_completed,
		"forge_unlocked": forge_unlocked,
		"forge_tutorial_completed": forge_tutorial_completed,
		"echo_revival_tutorial_completed": echo_revival_tutorial_completed,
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
	var cleared_raw: Variant = profile.get("cleared_difficulties", [])
	var cleared_list: Array[String] = []
	if typeof(cleared_raw) == TYPE_ARRAY:
		for item in (cleared_raw as Array):
			var d := str(item).strip_edges().to_lower()
			if DifficultyCatalog.is_valid_difficulty(d) and d not in cleared_list:
				cleared_list.append(d)
	return {
		"username": str(profile.get("username", username)),
		"player_class": ClassSkillCatalog.normalize_class(str(profile.get("player_class", "swordsman"))),
		"difficulty": DifficultyCatalog.normalize_difficulty(str(profile.get("difficulty", DifficultyCatalog.DEFAULT_DIFFICULTY))),
		"cleared_difficulties": cleared_list,
		"attempts": int(profile.get("attempts", 0)),
		"points": int(profile.get("points", 0)),
		"souls": int(profile.get("souls", 0)),
		"echo_count": echo_count,
	}


func is_forge_unlocked() -> bool:
	return forge_unlocked


func did_last_run_unlock_forge() -> bool:
	return _last_run_unlocked_forge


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


func mark_forge_tutorial_completed() -> bool:
	if forge_tutorial_completed:
		return true
	if active_profile_name.is_empty():
		return false
	forge_tutorial_completed = true
	if _save_progress():
		return true
	forge_tutorial_completed = false
	return false


func mark_echo_revival_tutorial_completed() -> bool:
	if echo_revival_tutorial_completed:
		return true
	if active_profile_name.is_empty():
		return false
	echo_revival_tutorial_completed = true
	if _save_progress():
		return true
	echo_revival_tutorial_completed = false
	return false


func get_unlocked_skill_count() -> int:
	var count := 0
	for sid in ClassSkillCatalog.get_skill_ids_for_class(player_class):
		if get_skill_level(sid) >= 1:
			count += 1
	return count


func get_affordable_stat_upgrade_count() -> int:
	if not forge_unlocked:
		return 0
	var count := 0
	for key in UPGRADE_COSTS:
		if not is_upgrade_maxed(key) and points >= get_upgrade_cost(key):
			count += 1
	return count


func has_affordable_stat_upgrade() -> bool:
	return get_affordable_stat_upgrade_count() > 0


func has_upgradable_skill() -> bool:
	if not forge_unlocked:
		return false
	for sid in ClassSkillCatalog.get_skill_ids_for_class(player_class):
		if can_upgrade_skill(sid):
			return true
	return false


func has_empty_equip_slot_with_available_skill() -> bool:
	if not forge_unlocked:
		return false
	if equipped_skills.find("") < 0:
		return false
	for sid in ClassSkillCatalog.get_skill_ids_for_class(player_class):
		if is_skill_unlocked(sid) and equipped_skills.find(sid) < 0:
			return true
	return false


func auto_equip_best_skills() -> int:
	if not forge_unlocked:
		return 0
	var rarity_rank := {"common": 1, "rare": 2, "epic": 3, "legendary": 4}
	var unlocked: Array[String] = []
	for sid in ClassSkillCatalog.get_skill_ids_for_class(player_class):
		if is_skill_unlocked(sid):
			unlocked.append(sid)
	if unlocked.is_empty():
		return 0
	unlocked.sort_custom(func(a: String, b: String) -> bool:
		var ra := int(rarity_rank.get(str(ClassSkillCatalog.get_skill_def(a).get("rarity", "common")), 0))
		var rb := int(rarity_rank.get(str(ClassSkillCatalog.get_skill_def(b).get("rarity", "common")), 0))
		if ra != rb:
			return ra > rb
		var la := get_skill_level(a)
		var lb := get_skill_level(b)
		if la != lb:
			return la > lb
		return a < b
	)
	var next_slots: Array[String] = ["", "", ""]
	var equipped_count := mini(ClassSkillCatalog.EQUIP_SLOT_COUNT, unlocked.size())
	for i in range(equipped_count):
		next_slots[i] = unlocked[i]
	equipped_skills = next_slots
	_save_progress()
	progression_changed.emit()
	return equipped_count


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


func create_profile(
	username: String,
	chosen_class: String = "swordsman",
	chosen_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> bool:
	var validation_error := validate_profile_name(username)
	if not validation_error.is_empty():
		return false
	var previous_profile_name := active_profile_name
	if not previous_profile_name.is_empty() and not _save_progress():
		return false

	var normalized_name := username.strip_edges()
	var normalized_class := ClassSkillCatalog.normalize_class(chosen_class)
	var normalized_difficulty := DifficultyCatalog.normalize_difficulty(chosen_difficulty)
	var profile_key := _profile_key(normalized_name)
	_profiles[profile_key] = _empty_profile_data(normalized_name, normalized_class, normalized_difficulty)
	active_profile_name = normalized_name
	last_active_profile_name = normalized_name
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
	last_active_profile_name = active_profile_name
	_apply_profile(_profiles[profile_key] as Dictionary)
	_write_store()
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


func get_skill_level(skill_id: String) -> int:
	return clampi(int(skill_levels.get(skill_id, 0)), 0, ClassSkillCatalog.SKILL_MAX_LEVEL)


func get_skill_shards(skill_id: String) -> int:
	return maxi(0, int(skill_shards.get(skill_id, 0)))


func is_skill_unlocked(skill_id: String) -> bool:
	return get_skill_level(skill_id) >= 1


func is_skill_maxed(skill_id: String) -> bool:
	return get_skill_level(skill_id) >= ClassSkillCatalog.SKILL_MAX_LEVEL


func get_skill_shard_upgrade_cost(skill_id: String) -> int:
	return ClassSkillCatalog.get_shard_upgrade_cost(get_skill_level(skill_id))


func can_upgrade_skill(skill_id: String) -> bool:
	if not forge_unlocked:
		return false
	var lv := get_skill_level(skill_id)
	if lv < 1 or lv >= ClassSkillCatalog.SKILL_MAX_LEVEL:
		return false
	var cost := ClassSkillCatalog.get_shard_upgrade_cost(lv)
	return cost > 0 and get_skill_shards(skill_id) >= cost


func upgrade_skill_with_shards(skill_id: String) -> bool:
	if not forge_unlocked:
		return false
	if not ClassSkillCatalog.SKILLS.has(skill_id):
		return false
	if not can_upgrade_skill(skill_id):
		return false
	var lv := get_skill_level(skill_id)
	var cost := ClassSkillCatalog.get_shard_upgrade_cost(lv)
	skill_shards[skill_id] = maxi(0, get_skill_shards(skill_id) - cost)
	skill_levels[skill_id] = lv + 1
	_save_progress()
	progression_changed.emit()
	return true


func get_gacha_cost(draw_count: int) -> int:
	if draw_count >= ClassSkillCatalog.GACHA_MULTI_COUNT:
		return ClassSkillCatalog.GACHA_MULTI_COST
	return ClassSkillCatalog.GACHA_SINGLE_COST * maxi(1, draw_count)


func can_afford_gacha(draw_count: int) -> bool:
	return forge_unlocked and souls >= get_gacha_cost(draw_count)


func pull_gacha(draw_count: int = 1) -> Array[Dictionary]:
	if not forge_unlocked:
		return []
	var count := ClassSkillCatalog.GACHA_MULTI_COUNT if draw_count >= ClassSkillCatalog.GACHA_MULTI_COUNT else 1
	var cost := get_gacha_cost(count)
	if souls < cost:
		return []
	souls -= cost
	var results: Array[Dictionary] = []
	var has_rare_plus := false
	for i in range(count):
		var guarantee := (count >= ClassSkillCatalog.GACHA_MULTI_COUNT and i == count - 1 and not has_rare_plus)
		var sid := ClassSkillCatalog.roll_gacha_skill_id(player_class, guarantee)
		var sdef := ClassSkillCatalog.get_skill_def(sid)
		var rarity := str(sdef.get("rarity", "common"))
		if rarity != "common":
			has_rare_plus = true
		var cur_level := get_skill_level(sid)
		var is_new := cur_level == 0
		var shards_gained := 0
		var auto_equipped_slot := -1
		if is_new:
			skill_levels[sid] = 1
			# Auto-equip into the first open loadout slot if available
			for slot_i in range(ClassSkillCatalog.EQUIP_SLOT_COUNT):
				if equipped_skills[slot_i].is_empty():
					equipped_skills[slot_i] = sid
					auto_equipped_slot = slot_i
					break
		else:
			shards_gained = ClassSkillCatalog.get_duplicate_shards(rarity)
			skill_shards[sid] = get_skill_shards(sid) + shards_gained
		results.append({
			"skill_id": sid,
			"name": str(sdef.get("name", sid)),
			"rarity": rarity,
			"is_new": is_new,
			"auto_equipped_slot": auto_equipped_slot,
			"shards_gained": shards_gained,
			"new_level": get_skill_level(sid),
			"total_shards": get_skill_shards(sid),
		})
	_save_progress()
	progression_changed.emit()
	return results


func get_equipped_skills() -> Array[String]:
	return equipped_skills.duplicate()


func get_equipped_slot_of(skill_id: String) -> int:
	return equipped_skills.find(skill_id)


func equip_skill(skill_id: String, slot_index: int = -1) -> bool:
	if not forge_unlocked:
		return false
	if not is_skill_unlocked(skill_id):
		return false
	var sdef := ClassSkillCatalog.get_skill_def(skill_id)
	if sdef.is_empty() or str(sdef.get("class_id", "")) != player_class:
		return false
	var existing := equipped_skills.find(skill_id)
	var target_slot := slot_index
	if target_slot < 0 or target_slot >= ClassSkillCatalog.EQUIP_SLOT_COUNT:
		if existing >= 0:
			return true
		target_slot = equipped_skills.find("")
		if target_slot < 0:
			target_slot = ClassSkillCatalog.EQUIP_SLOT_COUNT - 1
	if existing >= 0 and existing != target_slot:
		equipped_skills[existing] = equipped_skills[target_slot]
	equipped_skills[target_slot] = skill_id
	_save_progress()
	progression_changed.emit()
	return true


func unequip_skill_slot(slot_index: int) -> bool:
	if not forge_unlocked:
		return false
	if slot_index < 0 or slot_index >= ClassSkillCatalog.EQUIP_SLOT_COUNT:
		return false
	if equipped_skills[slot_index].is_empty():
		return false
	equipped_skills[slot_index] = ""
	_save_progress()
	progression_changed.emit()
	return true


func should_guarantee_first_kill_soul() -> bool:
	return run_active and attempts <= 1 and not first_kill_soul_claimed


func claim_first_kill_soul_guarantee() -> bool:
	if not should_guarantee_first_kill_soul():
		return false
	first_kill_soul_claimed = true
	_save_progress()
	return true


func get_echo_records() -> Array[Dictionary]:
	return echo_records.duplicate(true)


func begin_run() -> int:
	if run_active:
		push_warning("A run is already active; the duplicate start request was ignored.")
		return attempts
	run_active = true
	_last_run_unlocked_forge = false
	_last_run_cleared_difficulty = false
	_last_cleared_difficulty_id = ""
	_run_reward = 0
	_run_souls_earned = 0
	_cleared_floors.clear()
	attempts += 1
	_save_progress()
	return attempts


func award_scrap(amount: int) -> int:
	if not run_active or amount <= 0:
		return 0
	var reward_mult := float(get_difficulty_definition().get("reward_mult", 1.0))
	var safe_amount := maxi(1, roundi(float(amount) * reward_mult))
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

	var base_reward := FLOOR_CLEAR_REWARD + int(FLOOR_BOSS_BONUSES.get(floor_number, 0))
	var reward_mult := float(get_difficulty_definition().get("reward_mult", 1.0))
	var reward := maxi(1, roundi(float(base_reward) * reward_mult))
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
	_last_run_unlocked_forge = false
	_last_run_cleared_difficulty = false
	_last_cleared_difficulty_id = ""
	if completed:
		if difficulty not in cleared_difficulties:
			cleared_difficulties.append(difficulty)
			cleared_difficulties.sort_custom(func(a: String, b: String) -> bool:
				return DifficultyCatalog.get_difficulty_rank(a) < DifficultyCatalog.get_difficulty_rank(b)
			)
		_last_run_cleared_difficulty = true
		_last_cleared_difficulty_id = difficulty
	else:
		_run_reward += DEATH_REWARD
		points += DEATH_REWARD
		if not forge_unlocked:
			forge_unlocked = true
			_last_run_unlocked_forge = true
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
	if not forge_unlocked:
		return false
	var key := upgrade
	if key == "dungeon_edge" or key == "warden_crossbow":
		key = "weapon"
	elif key == "mana_regen":
		key = "resource_regen"
	if not UPGRADE_COSTS.has(key) or not upgrade_levels.has(key):
		push_warning("Unknown permanent upgrade requested: %s" % upgrade)
		return false
	if is_upgrade_maxed(key):
		return false

	var cost := get_upgrade_cost(key)
	if points < cost:
		return false

	points -= cost
	upgrade_levels[key] = int(upgrade_levels[key]) + 1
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
	last_active_profile_name = str(config.get_value("settings", "last_profile", "")).strip_edges()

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
		"player_class": "swordsman",
		"points": config.get_value("progress", "points", 0),
		"souls": config.get_value("progress", "souls", 0),
		"attempts": config.get_value("progress", "attempts", 0),
		"upgrades": config.get_value("progress", "upgrades", {}),
		"echoes": config.get_value("history", "echoes", []),
	}
	_profiles[_profile_key(LEGACY_PROFILE_NAME)] = _sanitize_profile_data(LEGACY_PROFILE_NAME, legacy_data)
	_write_store()


func _profile_key(username: String) -> String:
	return username.strip_edges().to_lower()


func _empty_profile_data(
	username: String,
	chosen_class: String = "swordsman",
	chosen_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> Dictionary:
	var empty_upgrades: Dictionary = {}
	for key in UPGRADE_COSTS:
		empty_upgrades[key] = 0
	return {
		"username": username,
		"player_class": ClassSkillCatalog.normalize_class(chosen_class),
		"difficulty": DifficultyCatalog.normalize_difficulty(chosen_difficulty),
		"cleared_difficulties": [],
		"points": 0,
		"souls": 0,
		"attempts": 0,
		"upgrades": empty_upgrades,
		"skill_levels": {},
		"skill_shards": {},
		"equipped_skills": ["", "", ""],
		"first_kill_soul_claimed": false,
		"echoes": [],
		"entry_tutorial_completed": false,
		"forge_unlocked": false,
		"forge_tutorial_completed": false,
		"echo_revival_tutorial_completed": false,
	}


func _sanitize_profile_data(username: String, source: Dictionary) -> Dictionary:
	var safe_class := ClassSkillCatalog.normalize_class(str(source.get("player_class", "swordsman")))
	var safe_difficulty := DifficultyCatalog.normalize_difficulty(
		str(source.get("difficulty", DifficultyCatalog.DEFAULT_DIFFICULTY))
	)
	var safe_cleared_difficulties: Array[String] = []
	var loaded_cleared: Variant = source.get("cleared_difficulties", [])
	if typeof(loaded_cleared) == TYPE_ARRAY:
		for item in (loaded_cleared as Array):
			var d := str(item).strip_edges().to_lower()
			if DifficultyCatalog.is_valid_difficulty(d) and d not in safe_cleared_difficulties:
				safe_cleared_difficulties.append(d)
	safe_cleared_difficulties.sort_custom(func(a: String, b: String) -> bool:
		return DifficultyCatalog.get_difficulty_rank(a) < DifficultyCatalog.get_difficulty_rank(b)
	)
	var safe_upgrades: Dictionary = {}
	var loaded_upgrades: Variant = source.get("upgrades", {})
	for key in UPGRADE_COSTS:
		var level := 0
		if typeof(loaded_upgrades) == TYPE_DICTIONARY:
			var up_dict := loaded_upgrades as Dictionary
			if key == "weapon":
				level = maxi(
					int(up_dict.get("weapon", 0)),
					maxi(int(up_dict.get("dungeon_edge", 0)), int(up_dict.get("warden_crossbow", 0)))
				)
			else:
				level = int(up_dict.get(key, 0))
		safe_upgrades[key] = clampi(level, 0, int(UPGRADE_MAX_LEVELS[key]))

	var safe_skill_levels: Dictionary = {}
	var loaded_skill_levels: Variant = source.get("skill_levels", {})
	if typeof(loaded_skill_levels) == TYPE_DICTIONARY:
		for raw_sid in (loaded_skill_levels as Dictionary).keys():
			var sid := str(raw_sid)
			if ClassSkillCatalog.SKILLS.has(sid):
				var lv := clampi(int((loaded_skill_levels as Dictionary)[raw_sid]), 0, ClassSkillCatalog.SKILL_MAX_LEVEL)
				if lv > 0:
					safe_skill_levels[sid] = lv

	var safe_skill_shards: Dictionary = {}
	var loaded_shards: Variant = source.get("skill_shards", {})
	if typeof(loaded_shards) == TYPE_DICTIONARY:
		for raw_sid in (loaded_shards as Dictionary).keys():
			var sid := str(raw_sid)
			if ClassSkillCatalog.SKILLS.has(sid):
				var sh := maxi(0, int((loaded_shards as Dictionary)[raw_sid]))
				if sh > 0:
					safe_skill_shards[sid] = sh

	var safe_equipped: Array[String] = ["", "", ""]
	var loaded_equipped: Variant = source.get("equipped_skills", ["", "", ""])
	if typeof(loaded_equipped) == TYPE_ARRAY:
		var seen: Dictionary = {}
		for idx in range(mini(ClassSkillCatalog.EQUIP_SLOT_COUNT, (loaded_equipped as Array).size())):
			var sid := str((loaded_equipped as Array)[idx])
			if (
				not sid.is_empty()
				and not seen.has(sid)
				and safe_skill_levels.get(sid, 0) >= 1
				and str(ClassSkillCatalog.get_skill_def(sid).get("class_id", "")) == safe_class
			):
				safe_equipped[idx] = sid
				seen[sid] = true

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
	var saved_first_kill: Variant = source.get("first_kill_soul_claimed", false)
	var has_any_upgrade := false
	for lv_val in safe_upgrades.values():
		if int(lv_val) > 0:
			has_any_upgrade = true
			break
	var safe_attempts := maxi(0, int(source.get("attempts", 0)))
	var safe_forge_unlocked := false
	if source.has("forge_unlocked") and typeof(source.get("forge_unlocked")) == TYPE_BOOL:
		safe_forge_unlocked = bool(source.get("forge_unlocked"))
	else:
		# Legacy saves from before the first-death lock keep Forge unlocked if they already ran/progressed
		safe_forge_unlocked = safe_echoes.size() > 0 or safe_attempts > 0 or has_any_upgrade or not safe_skill_levels.is_empty()
	var saved_forge_tut: Variant = source.get("forge_tutorial_completed", false)
	var saved_echo_tut: Variant = source.get("echo_revival_tutorial_completed", false)

	return {
		"username": username,
		"player_class": safe_class,
		"difficulty": safe_difficulty,
		"cleared_difficulties": safe_cleared_difficulties,
		"points": maxi(0, int(source.get("points", 0))),
		"souls": maxi(0, int(source.get("souls", 0))),
		"attempts": safe_attempts,
		"upgrades": safe_upgrades,
		"skill_levels": safe_skill_levels,
		"skill_shards": safe_skill_shards,
		"equipped_skills": safe_equipped,
		"first_kill_soul_claimed": bool(saved_first_kill) if typeof(saved_first_kill) == TYPE_BOOL else false,
		"echoes": safe_echoes,
		"entry_tutorial_completed": (
			bool(saved_tutorial_state) if typeof(saved_tutorial_state) == TYPE_BOOL else false
		),
		"forge_unlocked": safe_forge_unlocked,
		"forge_tutorial_completed": (
			bool(saved_forge_tut) if typeof(saved_forge_tut) == TYPE_BOOL else false
		),
		"echo_revival_tutorial_completed": (
			bool(saved_echo_tut) if typeof(saved_echo_tut) == TYPE_BOOL else false
		),
	}


func _apply_profile(profile: Dictionary) -> void:
	player_class = ClassSkillCatalog.normalize_class(str(profile.get("player_class", "swordsman")))
	difficulty = DifficultyCatalog.normalize_difficulty(str(profile.get("difficulty", DifficultyCatalog.DEFAULT_DIFFICULTY)))
	cleared_difficulties.clear()
	var saved_cleared: Variant = profile.get("cleared_difficulties", [])
	if typeof(saved_cleared) == TYPE_ARRAY:
		for item in (saved_cleared as Array):
			var d := str(item).strip_edges().to_lower()
			if DifficultyCatalog.is_valid_difficulty(d) and d not in cleared_difficulties:
				cleared_difficulties.append(d)
	cleared_difficulties.sort_custom(func(a: String, b: String) -> bool:
		return DifficultyCatalog.get_difficulty_rank(a) < DifficultyCatalog.get_difficulty_rank(b)
	)
	points = int(profile.get("points", 0))
	souls = int(profile.get("souls", 0))
	attempts = int(profile.get("attempts", 0))
	first_kill_soul_claimed = bool(profile.get("first_kill_soul_claimed", false))
	var saved_upgrades: Variant = profile.get("upgrades", {})
	for key in upgrade_levels:
		upgrade_levels[key] = int(saved_upgrades.get(key, 0)) if typeof(saved_upgrades) == TYPE_DICTIONARY else 0
	skill_levels.clear()
	var saved_sl: Variant = profile.get("skill_levels", {})
	if typeof(saved_sl) == TYPE_DICTIONARY:
		for k in (saved_sl as Dictionary).keys():
			skill_levels[str(k)] = int((saved_sl as Dictionary)[k])
	skill_shards.clear()
	var saved_sh: Variant = profile.get("skill_shards", {})
	if typeof(saved_sh) == TYPE_DICTIONARY:
		for k in (saved_sh as Dictionary).keys():
			skill_shards[str(k)] = int((saved_sh as Dictionary)[k])
	equipped_skills = ["", "", ""]
	var saved_eq: Variant = profile.get("equipped_skills", ["", "", ""])
	if typeof(saved_eq) == TYPE_ARRAY:
		for i in range(mini(ClassSkillCatalog.EQUIP_SLOT_COUNT, (saved_eq as Array).size())):
			equipped_skills[i] = str((saved_eq as Array)[i])
	echo_records.clear()
	var saved_echoes: Variant = profile.get("echoes", [])
	if typeof(saved_echoes) == TYPE_ARRAY:
		for record in saved_echoes:
			if typeof(record) == TYPE_DICTIONARY:
				echo_records.append(record.duplicate(true))
	entry_tutorial_completed = bool(profile.get("entry_tutorial_completed", false))
	forge_unlocked = bool(profile.get("forge_unlocked", false))
	forge_tutorial_completed = bool(profile.get("forge_tutorial_completed", false))
	echo_revival_tutorial_completed = bool(profile.get("echo_revival_tutorial_completed", false))
	_last_run_unlocked_forge = false
	_last_run_cleared_difficulty = false
	_last_cleared_difficulty_id = ""
	run_active = false
	_run_reward = 0
	_run_souls_earned = 0
	_cleared_floors.clear()


func _reset_progress() -> void:
	player_class = "swordsman"
	difficulty = DifficultyCatalog.DEFAULT_DIFFICULTY
	cleared_difficulties.clear()
	points = 0
	souls = 0
	attempts = 0
	first_kill_soul_claimed = false
	for key in upgrade_levels:
		upgrade_levels[key] = 0
	skill_levels.clear()
	skill_shards.clear()
	equipped_skills = ["", "", ""]
	echo_records.clear()
	entry_tutorial_completed = false
	forge_unlocked = false
	forge_tutorial_completed = false
	echo_revival_tutorial_completed = false
	_last_run_unlocked_forge = false
	_last_run_cleared_difficulty = false
	_last_cleared_difficulty_id = ""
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

	var safe_class := ClassSkillCatalog.normalize_class(str(source.get("player_class", "swordsman")))
	var cdef := ClassSkillCatalog.get_class_def(safe_class)
	var class_ranged := bool(cdef.get("is_ranged", false))
	var default_weapons: Array = ["warden_crossbow"] if class_ranged else ["dungeon_edge"]
	var raw_weapons: Variant = source.get("weapon_archetypes", default_weapons)
	var weapon_archetypes: Array[String] = []
	if typeof(raw_weapons) == TYPE_ARRAY:
		for item in raw_weapons:
			var weapon_id := str(item)
			if not weapon_id.is_empty() and weapon_id not in weapon_archetypes:
				weapon_archetypes.append(weapon_id)
	if weapon_archetypes.is_empty():
		weapon_archetypes.append("warden_crossbow" if class_ranged else "dungeon_edge")

	var safe_is_ranged := bool(source.get("is_ranged", class_ranged or ("warden_crossbow" in weapon_archetypes)))
	var safe_skills: Dictionary = {}
	var raw_skills: Variant = source.get("skill_levels", source.get("skill_upgrades", {}))
	if typeof(raw_skills) == TYPE_DICTIONARY:
		for key in (raw_skills as Dictionary).keys():
			safe_skills[str(key)] = clampi(int((raw_skills as Dictionary)[key]), 0, ClassSkillCatalog.SKILL_MAX_LEVEL)

	var weapon_mult := clampf(
		float(source.get("weapon_damage_multiplier", source.get("sword_damage_multiplier", 1.0))),
		1.0,
		5.0
	)
	var sword_mult := clampf(float(source.get("sword_damage_multiplier", weapon_mult)), 1.0, 5.0)
	var crossbow_mult := clampf(float(source.get("crossbow_damage_multiplier", weapon_mult)), 1.0, 5.0)
	var regen_mult := clampf(float(source.get("resource_regen_multiplier", 1.0)), 1.0, 4.0)

	var snapshot := {
		"label": str(source.get("label", "ECHO")),
		"player_class": safe_class,
		"max_health": clampi(int(source["max_health"]), 1, 2000),
		"attack_damage": clampi(int(source["attack_damage"]), 1, 500),
		"move_speed": clampf(float(source["move_speed"]), 80.0, 400.0),
		"damage_reduction": clampf(
			float(source.get("damage_reduction", float(cdef.get("damage_reduction", 0.0)))),
			0.0,
			0.65
		),
		"weapon_damage_multiplier": weapon_mult,
		"sword_damage_multiplier": sword_mult,
		"crossbow_damage_multiplier": crossbow_mult,
		"resource_regen_multiplier": regen_mult,
		"is_ranged": safe_is_ranged,
		"attack_cooldown": clampf(
			float(source.get("attack_cooldown", float(cdef.get("attack_cooldown", 0.54)))),
			0.12,
			3.0
		),
		"attack_windup": clampf(
			float(source.get("attack_windup", float(cdef.get("attack_windup", 0.09)))),
			0.03,
			1.0
		),
		"attack_recovery": clampf(
			float(source.get("attack_recovery", float(cdef.get("attack_recovery", 0.12)))),
			0.05,
			1.0
		),
		"attack_range": clampf(
			float(source.get("attack_range", float(cdef.get("attack_range", 420.0 if safe_is_ranged else 134.0)))),
			72.0,
			720.0
		),
		"projectile_speed": clampf(float(source.get("projectile_speed", 720.0)), 200.0, 1400.0),
		"projectile_range": clampf(float(source.get("projectile_range", 520.0)), 180.0, 900.0),
		"skill_levels": safe_skills.duplicate(true),
		"skill_upgrades": safe_skills,
		"weapon_archetypes": weapon_archetypes,
	}

	if source.has("equipped_skills") and typeof(source.get("equipped_skills")) == TYPE_ARRAY:
		var safe_equipped: Array[String] = ["", "", ""]
		var seen_equipped: Dictionary = {}
		var raw_equipped := source.get("equipped_skills") as Array
		for idx in range(mini(ClassSkillCatalog.EQUIP_SLOT_COUNT, raw_equipped.size())):
			var sid := str(raw_equipped[idx])
			if sid.is_empty() or seen_equipped.has(sid):
				continue
			if int(safe_skills.get(sid, 0)) > 0:
				safe_equipped[idx] = sid
				seen_equipped[sid] = true
		snapshot["equipped_skills"] = safe_equipped

	return snapshot


func _save_progress() -> bool:
	if not active_profile_name.is_empty():
		_profiles[_profile_key(active_profile_name)] = {
			"username": active_profile_name,
			"player_class": player_class,
			"difficulty": difficulty,
			"cleared_difficulties": cleared_difficulties.duplicate(),
			"points": points,
			"souls": souls,
			"attempts": attempts,
			"upgrades": upgrade_levels.duplicate(true),
			"skill_levels": skill_levels.duplicate(true),
			"skill_shards": skill_shards.duplicate(true),
			"equipped_skills": equipped_skills.duplicate(),
			"first_kill_soul_claimed": first_kill_soul_claimed,
			"echoes": echo_records.duplicate(true),
			"entry_tutorial_completed": entry_tutorial_completed,
			"forge_unlocked": forge_unlocked,
			"forge_tutorial_completed": forge_tutorial_completed,
			"echo_revival_tutorial_completed": echo_revival_tutorial_completed,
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
	config.set_value("settings", "last_profile", last_active_profile_name)
	if config.has_section("progress"):
		config.erase_section("progress")
	if config.has_section("history"):
		config.erase_section("history")

	var result := config.save(SAVE_PATH)
	if result != OK:
		push_error("Could not save progression to %s (%s)." % [SAVE_PATH, error_string(result)])
		return false
	return true
