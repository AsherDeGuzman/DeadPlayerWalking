extends Node2D
class_name DungeonRoom

enum EncounterState { COMBAT, BOSS, CLEARED }

signal room_cleared(floor_number: int, room_number: int)
signal exit_entered
signal potion_collected(stack_count: int)
signal scrap_collected(amount: int)
signal soul_collected(amount: int)
signal first_kill_soul_claimed
signal chest_spawned
signal boss_encounter_started(boss: DungeonBoss)
signal boss_health_changed(boss_name: String, current: int, maximum: int)
signal boss_defeated(boss_id: StringName)
signal echo_revival_started(echo_node: FacilityEnemy, grave_node: Node2D, record: Dictionary)
signal remaining_enemies_changed(remaining: int, is_cleared: bool)

const ROOM_SIZE := Vector2(1280.0, 720.0)
const GOLD_SCRAP_SCENE := preload("res://scenes/dungeon/gold_scrap_pickup.tscn")
const SOUL_PICKUP_SCENE := preload("res://scenes/dungeon/soul_pickup.tscn")
const ORDINARY_ENEMY_SCRAP_VALUE := 5
const PREVIOUS_SELF_SCRAP_DROPS := 3
const SOUL_DROP_CHANCE := 0.40
const FLOOR_10_ELITE_SOUL_DROP_CHANCE := 0.55
const CHEST_SPAWN_POSITION := Vector2(640.0, 355.0)
const BOSS_ARENA_BACKGROUND := preload("res://ASSETS/Floor 5 Reveal Cutscenes/Asset 50 — Floor 5 boss arena background.png")
const BOSS_ROOM_ENTRANCE_SHEET := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 32 — Dungeon entrances and exits.png")
const UPPER_FLOOR_ATLAS := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 27 — Upper dungeon floor tileset.png")
const DEEP_FLOOR_ATLAS := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 28 — Deep dungeon floor tileset.png")
const UPPER_WALL_ATLAS := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 29 - Dungeon Walls and Corners.png")
const DEEP_WALL_ATLAS := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 30 — Deep dungeon walls.png")
const ENEMY_ARCHETYPES: Array[EnemyArchetype] = [
	preload("res://resources/enemies/skeleton_warrior.tres"),
	preload("res://resources/enemies/dungeon_creature.tres"),
	preload("res://resources/enemies/dungeon_archer.tres"),
]
const FLOOR_10_ELITE_ARCHETYPES: Array[EnemyArchetype] = [
	preload("res://resources/enemies/abyssal_templar.tres"),
	preload("res://resources/enemies/soul_reaper.tres"),
]
const FLOOR_TILE_SIZE := Vector2i(176, 176)
const FLOOR_ATLAS_MARGIN := Vector2i(8, 8)
const FLOOR_ATLAS_SEPARATION := Vector2i(16, 16)
const FLOOR_ATLAS_COLUMNS := 8
const FLOOR_ATLAS_ROWS := 3
const FLOOR_LAYER_COLUMNS := 7
const FLOOR_LAYER_ROWS := 4
const WALL_TILE_REGION := Rect2(0.0, 0.0, 150.0, 120.0)
const BOSS_ROOM_ENTRANCE_REGION := Rect2(365.0, 455.0, 470.0, 545.0)
const DOOR_STATE_EFFECT_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/Asset 41 — Door Lock and Unlock Effects.png")
const DOOR_STATE_EFFECT_FRAME_SIZE := Vector2(887.0, 887.0)
const EXIT_Y := 76.0
const EXIT_GATE_CENTER := Vector2(640.0, 109.0)
const EXIT_GATE_SIZE := Vector2(168.0, 122.0)
const EXIT_TRIGGER_CENTER := Vector2(640.0, 90.0)
const EXIT_TRIGGER_SIZE := Vector2(76.0, 68.0)
const DOOR_BLOCKED_RECT := Rect2(548.0, 24.0, 184.0, 146.0)
const DOOR_TOP_BACKSTOP_CENTER := Vector2(640.0, 32.0)
const DOOR_TOP_BACKSTOP_SIZE := Vector2(204.0, 36.0)
const DOOR_PILLAR_LEFT_CENTER := Vector2(575.0, 97.0)
const DOOR_PILLAR_RIGHT_CENTER := Vector2(705.0, 97.0)
const DOOR_PILLAR_SIZE := Vector2(54.0, 146.0)
const LOCKED_DOOR_SPRITE_OFFSET := Vector2(-48.0, 0.0)
const OPEN_DOOR_SPRITE_OFFSET := Vector2(48.0, 0.0)
const DUNGEON_DOOR_SHEET := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 31 — Dungeon doors.png")
const LOCKED_DOOR_REGION := Rect2(0.0, 512.0, 768.0, 512.0)
const OPEN_DOOR_REGION := Rect2(768.0, 0.0, 768.0, 512.0)
const PROP_SHEET := preload("res://ASSETS/DUNGEON ENVIRONMENT ASSETS/Asset 33 - Dungeon Pillars and Props.png")
const WALL_TORCH_REGION := Rect2(1060.0, 430.0, 210.0, 270.0)
const PREVIOUS_SELF_REVIVAL_SHEET := preload("res://ASSETS/PLAYER ASSETS/Previous Self Revival.png")
const REVIVAL_FRAME_SIZE := Vector2(688.0, 768.0)
const REVIVAL_ANIMATION_COLUMNS := 3
const REVIVAL_ANIMATION_FPS := 7.2
const AUTHORED_ECHO_SLOT_COUNT := 3
const ECHO_GRAVE_SCENE := preload("res://scenes/dungeon/echo_grave.tscn")
const SUMMON_PORTAL_VFX_SHEET := preload("res://ASSETS/VISUAL EFFECTS ASSETS/MiniBoss Skills/Summon Portal VFX Sheet.png")
const MAX_BOSS_SUMMONED_MINIONS := 4
const ROOM_OBSTACLE_LAYOUTS := [
	[],
	[Rect2(256.0, 284.0, 112.0, 30.0), Rect2(912.0, 390.0, 112.0, 30.0)],
	[Rect2(180.0, 330.0, 92.0, 32.0), Rect2(1008.0, 280.0, 92.0, 32.0)],
	[Rect2(430.0, 280.0, 124.0, 30.0), Rect2(726.0, 388.0, 124.0, 30.0)],
]

static var _floor_tile_sets: Dictionary = {}
static var _prop_texture: AtlasTexture
static var _upper_wall_texture: AtlasTexture
static var _deep_wall_texture: AtlasTexture
static var _boss_entrance_texture: AtlasTexture
static var _locked_door_texture: AtlasTexture
static var _open_door_texture: AtlasTexture
static var _locked_door_effect_texture: AtlasTexture
static var _open_door_effect_texture: AtlasTexture
static var _wall_torch_texture: AtlasTexture
static var _revival_frames: SpriteFrames
static var _summon_portal_frames: SpriteFrames

var floor_definition: FloorDefinition
var room_index := 0
var layout_seed := 0
var difficulty_id: String = DifficultyCatalog.DEFAULT_DIFFICULTY
var player: RunnerController
var enemy_scene: PackedScene
var previous_self_scene: PackedScene
var boss_scene: PackedScene
var echo_records: Array[Dictionary] = []
var echo_snapshot: Dictionary = {}
var _remaining_enemies := 0
var _is_cleared := false
var guarantee_first_kill_soul := false
var _encounter_state := EncounterState.COMBAT
var _exit_gate: StaticBody2D
var _exit_door_sprite: Sprite2D
var _enemy_container: Node2D
var _world_geometry: Node2D
var _layout_index := -1
var _obstacle_rects: Array[Rect2] = []
var _obstacle_collider_rects: Array[Rect2] = []
var _nav_grid: AStarGrid2D
var _map_profile: Dictionary = {}
var _playable_polygon: PackedVector2Array = PackedVector2Array()
var _is_initialized := false
var _first_reviving_echo_info: Dictionary = {}

const NAV_CELL_SIZE := 32.0
const NAV_COLS := 40
const NAV_ROWS := 23
const NAV_WALL_CLEARANCE := 20.0
const NAV_OBSTACLE_CLEARANCE := 22.0


func configure(
	definition: FloorDefinition,
	index: int,
	player_node: RunnerController,
	enemy_packed_scene: PackedScene,
	echo_packed_scene: PackedScene,
	boss_packed_scene: PackedScene,
	snapshots: Array[Dictionary],
	room_layout_seed: int = 0,
	run_difficulty: String = DifficultyCatalog.DEFAULT_DIFFICULTY
) -> void:
	floor_definition = definition
	room_index = index
	player = player_node
	enemy_scene = enemy_packed_scene
	previous_self_scene = echo_packed_scene
	boss_scene = boss_packed_scene
	echo_records = snapshots.duplicate(true)
	echo_snapshot = echo_records.back() if not echo_records.is_empty() else {}
	layout_seed = room_layout_seed
	difficulty_id = DifficultyCatalog.normalize_difficulty(run_difficulty)
	if is_inside_tree():
		_initialize_room()


func _ready() -> void:
	_initialize_room()


func _initialize_room() -> void:
	if _is_initialized or floor_definition == null or player == null or enemy_scene == null:
		return
	if not has_node("WorldGeometry") or not has_node("Enemies"):
		push_error("A dungeon room was added without its floor, player, or enemy configuration.")
		return
	_world_geometry = $WorldGeometry as Node2D
	_enemy_container = $Enemies as Node2D
	_map_profile = FloorMapProfiles.get_profile(floor_definition.floor_number)
	_playable_polygon = _map_profile.get("polygon", PackedVector2Array()) as PackedVector2Array
	_configure_floor_layer()
	_build_room_geometry()
	_spawn_enemies()
	_prepare_room_rewards()
	_create_exit_trigger()
	_is_initialized = true
	queue_redraw()


func get_remaining_enemy_count() -> int:
	return _remaining_enemies


func get_first_reviving_echo_info() -> Dictionary:
	return _first_reviving_echo_info


func get_active_guidance_target() -> Dictionary:
	if not _is_cleared:
		return {}
	var chest := get_reward_chest()
	if chest != null and chest.is_spawned() and not chest.is_opened():
		return {"kind": "chest", "world_pos": chest.global_position, "label": "OPEN CHEST"}
	var pickup := get_node_or_null("HealingPickup") as HealingPickup
	if pickup != null and is_instance_valid(pickup) and pickup.visible:
		return {"kind": "potion", "world_pos": pickup.global_position, "label": "POTION"}
	var is_final_boss_room := floor_definition != null and floor_definition.boss_id == &"hollow_warden" and room_index == floor_definition.room_count - 1
	if not is_final_boss_room:
		return {"kind": "exit", "world_pos": to_global(Vector2(ROOM_SIZE.x * 0.5, EXIT_Y + 34.0)), "label": "EXIT OPEN"}
	return {}


func is_exit_unlocked() -> bool:
	return _is_cleared


func is_boss_encounter() -> bool:
	return _encounter_state == EncounterState.BOSS


func get_encounter_state() -> EncounterState:
	return _encounter_state


func get_layout_index() -> int:
	return _layout_index


func get_obstacle_count() -> int:
	return _obstacle_rects.size()


func get_map_shape_kind() -> String:
	return str(_map_profile.get("shape_kind", ""))


func get_playable_polygon() -> PackedVector2Array:
	return _playable_polygon


func get_map_texture_path() -> String:
	var backdrop := get_node_or_null("MapBackdrop") as Sprite2D
	if backdrop != null and backdrop.texture != null:
		return backdrop.texture.resource_path
	return ""


func is_point_inside_playable_area(local_point: Vector2, margin: float = 0.0) -> bool:
	return FloorMapProfiles.is_point_inside_polygon(_playable_polygon, local_point, margin)


func clamp_point_to_playable_area(local_point: Vector2, margin: float = 28.0) -> Vector2:
	return FloorMapProfiles.clamp_point_inside_polygon(_playable_polygon, local_point, margin)


func is_player_at_exit(player_node: Node2D) -> bool:
	if player_node == null:
		return false
	var offset := player_node.global_position - global_position - Vector2(ROOM_SIZE.x * 0.5, EXIT_Y)
	return absf(offset.x) <= 52.0 and absf(offset.y) <= 62.0


func _spawn_enemies() -> void:
	if floor_definition.boss_id != &"" and room_index == floor_definition.room_count - 1:
		_spawn_boss()
		return

	var enemy_count := floor_definition.base_enemy_count
	var archetype_pool: Array[EnemyArchetype] = (
		FLOOR_10_ELITE_ARCHETYPES
		if floor_definition.floor_number == 10
		else ENEMY_ARCHETYPES
	)
	_remaining_enemies = 0
	var spawn_columns := [350.0, 640.0, 930.0]
	var used_spawns: Array[Vector2] = []
	for enemy_index in enemy_count:
		var enemy_name := "Enemy%02d" % (enemy_index + 1)
		var enemy := _enemy_container.get_node_or_null(enemy_name) as FacilityEnemy
		if enemy == null:
			push_error("The dungeon room scene is missing static enemy node %s." % enemy_name)
			continue
		var archetype_index := posmod(
			enemy_index + floor_definition.floor_number - 1 + room_index,
			archetype_pool.size()
		)
		enemy.visible = true
		enemy.collision_layer = 2
		enemy.collision_mask = 6
		enemy.get_node("CollisionShape2D").set_deferred("disabled", false)
		enemy.configure_archetype(archetype_pool[archetype_index])
		var raw_spawn := Vector2(
			spawn_columns[enemy_index % spawn_columns.size()],
			224.0 + floorf(float(enemy_index) / float(spawn_columns.size())) * 96.0
		)
		var safe_spawn := _resolve_safe_enemy_spawn(raw_spawn, used_spawns)
		used_spawns.append(safe_spawn)
		enemy.position = safe_spawn
		enemy.configure_player(player)
		enemy.configure_for_floor(floor_definition.floor_number, 0, difficulty_id)
		var defeated_callback := _on_enemy_defeated.bind(enemy)
		if not enemy.defeated.is_connected(defeated_callback):
			enemy.defeated.connect(defeated_callback)
		_remaining_enemies += 1
	for enemy_index in range(enemy_count, 10):
		var unused_enemy := _enemy_container.get_node_or_null("Enemy%02d" % (enemy_index + 1)) as FacilityEnemy
		if unused_enemy != null:
			unused_enemy.visible = false
			unused_enemy.get_node("CollisionShape2D").set_deferred("disabled", true)
	_spawn_saved_echoes()
	if _remaining_enemies == 0:
		_unlock_exit()


func _spawn_boss() -> void:
	_encounter_state = EncounterState.BOSS
	_remaining_enemies = 1
	for enemy_index in range(1, 11):
		var ordinary_placeholder := _enemy_container.get_node_or_null("Enemy%02d" % enemy_index) as FacilityEnemy
		if ordinary_placeholder != null:
			ordinary_placeholder.visible = false
			ordinary_placeholder.get_node("CollisionShape2D").set_deferred("disabled", true)
	_hide_echo_placeholders()
	if boss_scene == null:
		push_error("A boss floor reached its encounter room without a boss scene.")
		return
	var boss := _enemy_container.get_node_or_null("DungeonBoss") as DungeonBoss
	if boss == null:
		push_error("The dungeon room scene is missing the static DungeonBoss node.")
		return
	boss.position = Vector2(640.0, 250.0)
	boss.visible = true
	boss.get_node("CollisionShape2D").set_deferred("disabled", false)
	var source_snapshot := echo_snapshot if not echo_snapshot.is_empty() else player.build_run_record()
	boss.configure(
		player,
		source_snapshot,
		floor_definition.boss_id == &"hollow_warden",
		floor_definition.floor_number,
		floor_definition.boss_id,
		difficulty_id
	)
	if not boss.health_changed.is_connected(_on_boss_health_changed):
		boss.health_changed.connect(_on_boss_health_changed)
	if not boss.defeated.is_connected(_on_boss_defeated):
		boss.defeated.connect(_on_boss_defeated)
	if not boss.summon_minions_requested.is_connected(_on_boss_summon_minions):
		boss.summon_minions_requested.connect(_on_boss_summon_minions)
	_on_boss_health_changed(boss.boss_name, boss.health, boss.max_health)
	_spawn_saved_echoes()
	boss_encounter_started.emit(boss)


func _on_boss_summon_minions(archetype_ids: Array[StringName], origin_world: Vector2, tint: Color) -> void:
	if _is_cleared or _enemy_container == null or enemy_scene == null or player == null:
		return
	var active_summons := 0
	var occupied: Array[Vector2] = []
	for child in _enemy_container.get_children():
		if not (child is FacilityEnemy or child is DungeonBoss):
			continue
		var node := child as Node2D
		var hp: Variant = node.get("health")
		if node.visible and hp != null and int(hp) > 0:
			occupied.append(node.position)
			if node.has_meta("summoned_by_boss"):
				active_summons += 1
	var available_slots := maxi(0, MAX_BOSS_SUMMONED_MINIONS - active_summons)
	if available_slots <= 0:
		return
	var local_origin := to_local(origin_world)
	var spawn_count := mini(available_slots, archetype_ids.size())
	for i in range(spawn_count):
		var chosen_archetype := _resolve_summon_archetype(archetype_ids[i])
		var minion := enemy_scene.instantiate() as FacilityEnemy
		if minion == null:
			continue
		minion.name = "SummonedMinion%02d" % (_enemy_container.get_child_count() + 1)
		minion.set_meta("summoned_by_boss", true)
		var angle := TAU * float(i) / float(maxi(1, spawn_count)) + float(layout_seed + i) * 0.65
		var raw_pos := local_origin + Vector2(cos(angle), sin(angle)) * 126.0
		var safe_pos := _resolve_safe_enemy_spawn(raw_pos, occupied)
		occupied.append(safe_pos)
		minion.position = safe_pos
		minion.collision_layer = 2
		minion.collision_mask = 6
		_enemy_container.add_child(minion)
		minion.configure_archetype(chosen_archetype)
		minion.configure_player(player)
		minion.configure_for_floor(floor_definition.floor_number, 0, difficulty_id)
		minion.max_health = maxi(12, roundi(float(minion.max_health) * 0.65))
		minion.health = minion.max_health
		minion.call("_update_health_bar")
		minion.defeated.connect(_on_enemy_defeated.bind(minion))
		_remaining_enemies += 1
		_spawn_summon_portal_vfx(safe_pos, tint)


func _resolve_summon_archetype(archetype_id: StringName) -> EnemyArchetype:
	for candidate in ENEMY_ARCHETYPES:
		if candidate.archetype_id == archetype_id:
			return candidate
	return ENEMY_ARCHETYPES[0]


func _spawn_summon_portal_vfx(local_pos: Vector2, tint: Color) -> void:
	if _enemy_container == null:
		return
	if _summon_portal_frames == null:
		_summon_portal_frames = SpriteFrames.new()
		if _summon_portal_frames.has_animation("default"):
			_summon_portal_frames.remove_animation("default")
		_summon_portal_frames.add_animation("portal")
		_summon_portal_frames.set_animation_speed("portal", 25.0)
		_summon_portal_frames.set_animation_loop("portal", false)
		for i in range(16):
			var frame := AtlasTexture.new()
			frame.atlas = SUMMON_PORTAL_VFX_SHEET
			frame.region = Rect2(float(i) * 256.0, 0.0, 256.0, 256.0)
			_summon_portal_frames.add_frame("portal", frame)
	var fx := AnimatedSprite2D.new()
	fx.name = "SummonPortalVfx"
	fx.sprite_frames = _summon_portal_frames
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fx.position = local_pos + Vector2(0.0, -24.0)
	fx.scale = Vector2.ONE * 0.78
	fx.modulate = tint.lightened(0.18)
	fx.z_index = 3
	var bloom_mat := CanvasItemMaterial.new()
	bloom_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var bloom := AnimatedSprite2D.new()
	bloom.name = "AdditiveBloom"
	bloom.sprite_frames = _summon_portal_frames
	bloom.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bloom.material = bloom_mat
	bloom.scale = Vector2.ONE * 1.15
	bloom.modulate = Color(1.0, 1.0, 1.0, 0.55)
	bloom.z_index = 1
	fx.add_child(bloom)
	_enemy_container.add_child(fx)
	fx.animation_finished.connect(fx.queue_free)
	fx.play("portal")
	bloom.play("portal")


func _spawn_saved_echoes() -> void:
	_hide_echo_placeholders()
	_first_reviving_echo_info = {}
	if previous_self_scene == null:
		return
	var occupied_positions: Array[Vector2] = []
	var spawn_slot_index := 0
	for record in echo_records:
		if (
			int(record.get("death_floor", 0)) != floor_definition.floor_number
			or int(record.get("death_room", 0)) != room_index + 1
		):
			continue
		var position_data: Variant = record.get("death_position", {})
		if typeof(position_data) != TYPE_DICTIONARY:
			continue
		var x_position: Variant = position_data.get("x")
		var y_position: Variant = position_data.get("y")
		if (
			typeof(x_position) not in [TYPE_INT, TYPE_FLOAT]
			or typeof(y_position) not in [TYPE_INT, TYPE_FLOAT]
		):
			continue
		var slot := _acquire_echo_slot(spawn_slot_index)
		var echo := slot.get("echo") as FacilityEnemy
		var grave := slot.get("grave") as Node2D
		if echo == null or grave == null:
			continue
		spawn_slot_index += 1
		var base_position := Vector2(
			clampf(float(x_position), 32.0, ROOM_SIZE.x - 32.0),
			clampf(float(y_position), 32.0, ROOM_SIZE.y - 32.0)
		)
		var spawn_position := _resolve_echo_spawn_position(base_position, occupied_positions)
		occupied_positions.append(spawn_position)
		echo.configure_player(player, record)
		echo.position = spawn_position
		echo.modulate.a = 0.0
		echo.visible = true
		echo.set_physics_process(false)
		var collision := echo.get_node("CollisionShape2D") as CollisionShape2D
		collision.set_deferred("disabled", true)
		grave.position = spawn_position
		grave.scale = Vector2.ONE
		grave.modulate.a = 1.0
		grave.visible = true
		if spawn_slot_index == 1:
			_first_reviving_echo_info = {
				"echo": echo,
				"grave": grave,
				"record": record.duplicate(true),
			}
		var echo_defeated_callback := _on_enemy_defeated.bind(echo)
		if not echo.defeated.is_connected(echo_defeated_callback):
			echo.defeated.connect(echo_defeated_callback)
		_remaining_enemies += 1
		var grave_marker := grave.get_node_or_null("GraveMarker") as Sprite2D
		var revival_animation := grave.get_node_or_null("RevivalAnimation") as AnimatedSprite2D
		if revival_animation != null:
			if grave_marker != null:
				grave_marker.visible = false
			revival_animation.sprite_frames = _get_revival_sprite_frames()
			revival_animation.visible = true
			revival_animation.z_index = 2
			revival_animation.frame = 0
			revival_animation.animation_finished.connect(
				_on_echo_revival_finished.bind(echo, collision, revival_animation),
				CONNECT_ONE_SHOT
			)
			revival_animation.play("revive")
		else:
			if grave_marker != null:
				grave_marker.visible = true
			echo.position = spawn_position + Vector2(0.0, 32.0)
			grave.scale = Vector2.ZERO
			var emergence := create_tween()
			emergence.tween_property(grave, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			emergence.tween_interval(0.12)
			emergence.tween_property(echo, "position:y", spawn_position.y, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			emergence.parallel().tween_property(echo, "modulate:a", 1.0, 0.56)
			emergence.tween_callback(_activate_echo.bind(echo, collision))
	if spawn_slot_index > 0:
		var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
		if audio_manager != null:
			audio_manager.play_sfx("echo")
		if not _first_reviving_echo_info.is_empty():
			call_deferred(
				"_emit_echo_revival_started",
				_first_reviving_echo_info["echo"],
				_first_reviving_echo_info["grave"],
				_first_reviving_echo_info["record"]
			)


func _emit_echo_revival_started(echo_node: FacilityEnemy, grave_node: Node2D, record: Dictionary) -> void:
	if is_instance_valid(echo_node) and is_instance_valid(grave_node):
		echo_revival_started.emit(echo_node, grave_node, record)


func _acquire_echo_slot(slot_index: int) -> Dictionary:
	var echo_name := "PreviousSelf" if slot_index == 0 else "PreviousSelf%02d" % (slot_index + 1)
	var grave_name := "EchoGrave%02d" % (slot_index + 1)
	if slot_index < AUTHORED_ECHO_SLOT_COUNT:
		var authored_echo := _enemy_container.get_node_or_null(echo_name) as FacilityEnemy
		var authored_grave := _enemy_container.get_node_or_null(grave_name) as Node2D
		if authored_echo == null or authored_grave == null:
			push_error("The dungeon room is missing authored echo/grave slot %d." % (slot_index + 1))
			return {}
		return {"echo": authored_echo, "grave": authored_grave}

	var dynamic_echo := previous_self_scene.instantiate() as FacilityEnemy
	var dynamic_grave := ECHO_GRAVE_SCENE.instantiate() as Node2D
	if dynamic_echo == null or dynamic_grave == null:
		push_error("Could not instantiate dynamic previous-self slot %d." % (slot_index + 1))
		if dynamic_echo != null:
			dynamic_echo.free()
		if dynamic_grave != null:
			dynamic_grave.free()
		return {}
	dynamic_echo.name = echo_name
	dynamic_echo.is_previous_self = true
	dynamic_echo.set_meta("dynamic_echo_slot", true)
	dynamic_grave.name = grave_name
	dynamic_grave.set_meta("dynamic_echo_slot", true)
	_enemy_container.add_child(dynamic_echo)
	_enemy_container.add_child(dynamic_grave)
	_hide_echo_slot(dynamic_echo, dynamic_grave)
	return {"echo": dynamic_echo, "grave": dynamic_grave}


func _resolve_safe_enemy_spawn(desired: Vector2, occupied_positions: Array[Vector2]) -> Vector2:
	var candidate := clamp_point_to_playable_area(desired, 52.0)
	if _is_enemy_spawn_clear(candidate, occupied_positions):
		return candidate
	for ring in range(1, 9):
		var radius := 44.0 * float(ring)
		var samples := 8 * ring
		for sample_index in samples:
			var angle := TAU * float(sample_index) / float(samples)
			var probe := desired + Vector2(cos(angle), sin(angle)) * radius
			if is_point_inside_playable_area(probe, 52.0) and _is_enemy_spawn_clear(probe, occupied_positions):
				return probe
	return clamp_point_to_playable_area(Vector2(640.0, 290.0), 52.0)


func _is_enemy_spawn_clear(candidate: Vector2, occupied_positions: Array[Vector2]) -> bool:
	if candidate.distance_to(Vector2(640.0, 610.0)) < 120.0:
		return false
	if DOOR_BLOCKED_RECT.grow(32.0).has_point(candidate):
		return false
	for rect in _obstacle_rects:
		if rect.grow(38.0).has_point(candidate):
			return false
	for existing in occupied_positions:
		if existing.distance_to(candidate) < 42.0:
			return false
	return true


func _resolve_echo_spawn_position(base_position: Vector2, occupied_positions: Array[Vector2]) -> Vector2:
	var safe_base := base_position if is_point_inside_playable_area(base_position, 24.0) else clamp_point_to_playable_area(base_position, 32.0)
	if _is_echo_position_clear(safe_base, occupied_positions):
		return safe_base
	for ring in range(1, 8):
		var radius := 48.0 * float(ring)
		var samples := 8 * ring
		for sample_index in samples:
			var angle := TAU * float(sample_index) / float(samples)
			var candidate := clamp_point_to_playable_area(
				safe_base + Vector2(cos(angle) * radius, sin(angle) * radius),
				32.0
			)
			if _is_echo_position_clear(candidate, occupied_positions):
				return candidate
	return safe_base


func _is_echo_position_clear(candidate: Vector2, occupied_positions: Array[Vector2]) -> bool:
	if DOOR_BLOCKED_RECT.grow(24.0).has_point(candidate):
		return false
	for occupied_position in occupied_positions:
		if occupied_position.distance_to(candidate) < 44.0:
			return false
	return true


func _hide_echo_placeholders() -> void:
	for echo_index in AUTHORED_ECHO_SLOT_COUNT:
		var echo_name := "PreviousSelf" if echo_index == 0 else "PreviousSelf%02d" % (echo_index + 1)
		var echo := _enemy_container.get_node_or_null(echo_name) as FacilityEnemy
		var grave := _enemy_container.get_node_or_null("EchoGrave%02d" % (echo_index + 1)) as Node2D
		if echo == null or grave == null:
			push_error("The dungeon room is missing authored echo/grave slot %d." % (echo_index + 1))
			continue
		_hide_echo_slot(echo, grave)
	for child in _enemy_container.get_children():
		if child.has_meta("dynamic_echo_slot"):
			_enemy_container.remove_child(child)
			child.queue_free()


func _hide_echo_slot(echo: FacilityEnemy, grave: Node2D) -> void:
	echo.visible = false
	echo.modulate = Color.WHITE
	echo.set_physics_process(false)
	var collision := echo.get_node("CollisionShape2D") as CollisionShape2D
	collision.set_deferred("disabled", true)
	grave.visible = false
	grave.scale = Vector2.ONE
	grave.modulate = Color.WHITE
	var grave_marker := grave.get_node_or_null("GraveMarker") as Sprite2D
	if grave_marker != null:
		grave_marker.visible = false
	var revival_animation := grave.get_node_or_null("RevivalAnimation") as AnimatedSprite2D
	if revival_animation != null:
		for connection in revival_animation.animation_finished.get_connections():
			var callable: Callable = connection["callable"]
			if callable.get_object() == self:
				revival_animation.animation_finished.disconnect(callable)
		revival_animation.stop()
		revival_animation.visible = false


func _on_echo_revival_finished(
	echo: Variant,
	collision: Variant,
	revival_animation: Variant
) -> void:
	if is_instance_valid(revival_animation) and revival_animation is AnimatedSprite2D:
		var anim := revival_animation as AnimatedSprite2D
		anim.z_index = 1
		anim.play("grave")
	if not is_instance_valid(echo) or not is_instance_valid(collision):
		return
	var echo_node := echo as FacilityEnemy
	var collision_node := collision as CollisionShape2D
	if echo_node == null or collision_node == null or echo_node.health <= 0:
		return
	echo_node.modulate.a = 1.0
	_activate_echo(echo_node, collision_node)


static func _get_revival_sprite_frames() -> SpriteFrames:
	if _revival_frames != null:
		return _revival_frames
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("revive")
	frames.set_animation_speed("revive", REVIVAL_ANIMATION_FPS)
	frames.set_animation_loop("revive", false)
	for frame_index in 8:
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = PREVIOUS_SELF_REVIVAL_SHEET
		atlas_frame.region = Rect2(
			Vector2(
				float(posmod(frame_index, REVIVAL_ANIMATION_COLUMNS)) * REVIVAL_FRAME_SIZE.x,
				float(floori(float(frame_index) / float(REVIVAL_ANIMATION_COLUMNS))) * REVIVAL_FRAME_SIZE.y
			),
			REVIVAL_FRAME_SIZE
		)
		frames.add_frame("revive", atlas_frame)
	frames.add_animation("grave")
	frames.set_animation_speed("grave", 1.0)
	frames.set_animation_loop("grave", false)
	var grave_frame := AtlasTexture.new()
	grave_frame.atlas = PREVIOUS_SELF_REVIVAL_SHEET
	grave_frame.region = Rect2(
		Vector2(2.0 * REVIVAL_FRAME_SIZE.x, 2.0 * REVIVAL_FRAME_SIZE.y),
		REVIVAL_FRAME_SIZE
	)
	frames.add_frame("grave", grave_frame)
	_revival_frames = frames
	return _revival_frames


func _activate_echo(echo: FacilityEnemy, collision: CollisionShape2D) -> void:
	if not is_instance_valid(echo):
		return
	echo.set_physics_process(true)
	collision.set_deferred("disabled", false)


func get_reward_chest() -> RewardChest:
	return get_node_or_null("RewardChest") as RewardChest


func try_open_nearby_chest(player_node: RunnerController) -> bool:
	var chest := get_reward_chest()
	if chest == null or not chest.is_spawned() or chest.is_opened() or player_node == null:
		return false
	if player_node.global_position.distance_to(chest.global_position) <= 84.0:
		return chest.open(player_node)
	return false


func _prepare_room_rewards() -> void:
	# Health potions no longer auto-spawn on room/floor entry; they come from the room-clear chest.
	var pickup := get_node_or_null("HealingPickup") as HealingPickup
	if pickup != null:
		pickup.visible = false
		var collision := pickup.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if collision != null:
			collision.set_deferred("disabled", true)
		if not pickup.collected.is_connected(_on_potion_collected):
			pickup.collected.connect(_on_potion_collected)
	else:
		push_error("The dungeon room scene is missing its HealingPickup node.")

	var chest := get_reward_chest()
	if chest != null:
		chest.reset_hidden()
		if not chest.chest_opened.is_connected(_on_reward_chest_opened):
			chest.chest_opened.connect(_on_reward_chest_opened)
	else:
		push_error("The dungeon room scene is missing its RewardChest node.")


func _spawn_room_clear_chest() -> void:
	# Skip spawning a chest on the final floor's boss arena since defeating the final boss ends the run immediately.
	if floor_definition != null and floor_definition.boss_id == &"hollow_warden" and room_index == floor_definition.room_count - 1:
		return
	var chest := get_reward_chest()
	if chest == null or chest.is_spawned():
		return
	chest.spawn_at(CHEST_SPAWN_POSITION)
	chest_spawned.emit()


func _on_reward_chest_opened(chest_local_position: Vector2, _collector: RunnerController) -> void:
	var pickup := get_node_or_null("HealingPickup") as HealingPickup
	if pickup == null:
		return
	var landing_position := clamp_point_to_playable_area(
		Vector2(
			clampf(chest_local_position.x, 96.0, ROOM_SIZE.x - 96.0),
			clampf(chest_local_position.y + 56.0, 140.0, ROOM_SIZE.y - 96.0)
		),
		42.0
	)
	pickup.pop_from_chest(chest_local_position + Vector2(0.0, -8.0), landing_position)


func _spawn_gold_scrap_drops(drop_origin: Vector2, enemy_type: String) -> void:
	var drop_parent := get_node_or_null("Drops") as Node2D
	if drop_parent == null:
		drop_parent = self
	var is_floor_10_elite := floor_definition != null and floor_definition.floor_number == 10 and enemy_type == "ordinary"
	var coin_count := PREVIOUS_SELF_SCRAP_DROPS if enemy_type == "previous_self" else (2 if is_floor_10_elite else 1)
	for coin_index in range(coin_count):
		var drop := GOLD_SCRAP_SCENE.instantiate() as GoldScrapPickup
		if drop == null:
			continue
		drop.name = "GoldScrapDrop%02d" % (drop_parent.get_child_count() + 1)
		drop.collected.connect(_on_gold_scrap_collected)
		drop_parent.add_child(drop)
		var angle := (TAU * float(coin_index) / float(maxi(1, coin_count))) + float(layout_seed + drop_parent.get_child_count()) * 0.7
		var scatter_speed := 72.0 if coin_count > 1 else 46.0
		var scatter_velocity := Vector2(cos(angle), sin(angle)) * scatter_speed
		drop.launch_drop(drop_origin, scatter_velocity, ORDINARY_ENEMY_SCRAP_VALUE, player)


func _on_gold_scrap_collected(amount: int, _pickup_position: Vector2) -> void:
	scrap_collected.emit(amount)


func spawn_soul_drop(drop_origin: Vector2, amount: int = 1) -> SoulPickup:
	var drop_parent := get_node_or_null("Drops") as Node2D
	if drop_parent == null:
		drop_parent = self
	var soul := SOUL_PICKUP_SCENE.instantiate() as SoulPickup
	if soul == null:
		return null
	soul.name = "SoulDrop%02d" % (drop_parent.get_child_count() + 1)
	soul.collected.connect(_on_soul_drop_collected)
	drop_parent.add_child(soul)
	var angle := float(layout_seed + drop_parent.get_child_count()) * 1.15
	var scatter_velocity := Vector2(cos(angle), sin(angle)) * 54.0
	soul.launch_drop(drop_origin, scatter_velocity, maxi(1, amount), player)
	return soul


func _maybe_spawn_soul_drop(drop_origin: Vector2, enemy_type: String) -> void:
	if guarantee_first_kill_soul:
		guarantee_first_kill_soul = false
		first_kill_soul_claimed.emit()
		spawn_soul_drop(drop_origin, 1)
		return
	if enemy_type == "previous_self":
		spawn_soul_drop(drop_origin, 1)
		return
	var chance := FLOOR_10_ELITE_SOUL_DROP_CHANCE if (floor_definition != null and floor_definition.floor_number == 10) else SOUL_DROP_CHANCE
	if randf() < chance:
		spawn_soul_drop(drop_origin, 1)


func _on_soul_drop_collected(amount: int, _pickup_position: Vector2) -> void:
	soul_collected.emit(amount)


func _on_potion_collected(stack_count: int) -> void:
	var pickup := get_node_or_null("HealingPickup") as HealingPickup
	var effect := get_node_or_null("HealingCollectionEffect") as Sprite2D
	if pickup == null or effect == null:
		push_error("The dungeon room is missing its authored potion collection effect.")
		return
	effect.global_position = pickup.global_position
	effect.visible = true
	effect.modulate = Color.WHITE
	effect.scale = Vector2.ONE * 0.055
	var tween := effect.create_tween()
	tween.set_parallel(true)
	tween.tween_property(effect, "modulate:a", 0.0, 0.65)
	tween.tween_property(effect, "scale", Vector2.ONE * 0.09, 0.65)
	tween.chain().tween_callback(func() -> void: effect.visible = false)
	potion_collected.emit(stack_count)


func _on_boss_health_changed(boss_name: String, current: int, maximum: int) -> void:
	boss_health_changed.emit(boss_name, current, maximum)


func _on_boss_defeated(boss_id: StringName) -> void:
	var boss_node := _enemy_container.get_node_or_null("DungeonBoss") as Node2D if _enemy_container != null else null
	if boss_node != null and is_instance_valid(boss_node):
		var boss_souls := 5 if boss_id == &"hollow_warden" else 2
		spawn_soul_drop(boss_node.position, boss_souls)
		if boss_id != &"hollow_warden":
			_spawn_gold_scrap_drops(boss_node.position, "previous_self")
	if _enemy_container != null:
		for child in _enemy_container.get_children():
			var minion := child as FacilityEnemy
			if minion != null and minion.has_meta("summoned_by_boss") and minion.health > 0:
				minion.take_damage(999999)
	boss_defeated.emit(boss_id)
	_on_enemy_defeated(String(boss_id), null)


func _on_enemy_defeated(enemy_type: String, defeated_enemy: Node2D = null) -> void:
	(get_node("/root/AudioManager") as GameAudioManager).play_sfx("enemy_down")
	if defeated_enemy != null and is_instance_valid(defeated_enemy):
		_spawn_gold_scrap_drops(defeated_enemy.position, enemy_type)
		_maybe_spawn_soul_drop(defeated_enemy.position, enemy_type)
	_remaining_enemies = maxi(0, _remaining_enemies - 1)
	remaining_enemies_changed.emit(_remaining_enemies, _is_cleared)
	if _remaining_enemies == 0:
		_unlock_exit()


func _unlock_exit() -> void:
	if _is_cleared:
		return
	_is_cleared = true
	_encounter_state = EncounterState.CLEARED
	_set_exit_door_state(true)
	var is_final_boss_room := floor_definition != null and floor_definition.boss_id == &"hollow_warden" and room_index == floor_definition.room_count - 1
	if not is_final_boss_room and is_instance_valid(_exit_gate):
		_exit_gate.queue_free()
	_spawn_room_clear_chest()
	_magnetize_room_drops()
	remaining_enemies_changed.emit(0, true)
	room_cleared.emit(floor_definition.floor_number, room_index + 1)
	var audio_manager := get_node_or_null("/root/AudioManager") as GameAudioManager
	if audio_manager != null:
		audio_manager.play_sfx("ui")
	queue_redraw()
	if is_player_at_exit(player):
		call_deferred("_emit_exit_for_waiting_player")


func _magnetize_room_drops() -> void:
	var drop_parent := get_node_or_null("Drops") as Node2D
	if drop_parent == null:
		drop_parent = self
	for child in drop_parent.get_children():
		if child.has_method("force_magnetize"):
			child.call("force_magnetize")


func _is_player_exit_blocked(player_node: Node) -> bool:
	return (
		player_node != null
		and player_node.has_method("is_exit_transition_blocked")
		and bool(player_node.call("is_exit_transition_blocked"))
	)


func _emit_exit_for_waiting_player() -> void:
	if _is_cleared and is_instance_valid(player) and is_player_at_exit(player) and not _is_player_exit_blocked(player):
		exit_entered.emit()


func _create_exit_trigger() -> void:
	var exit_trigger := get_node_or_null("ExitTrigger") as Area2D
	if exit_trigger == null:
		push_error("The dungeon room scene is missing its ExitTrigger node.")
		return
	exit_trigger.position = EXIT_TRIGGER_CENTER
	var trigger_collision := exit_trigger.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if trigger_collision != null and trigger_collision.shape is RectangleShape2D:
		var trigger_shape := (trigger_collision.shape as RectangleShape2D).duplicate() as RectangleShape2D
		trigger_shape.size = EXIT_TRIGGER_SIZE
		trigger_collision.shape = trigger_shape
	exit_trigger.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if _is_cleared and body == player and not _is_player_exit_blocked(player):
		exit_entered.emit()


func _build_room_geometry() -> void:
	_exit_gate = _world_geometry.get_node("LockedExit") as StaticBody2D
	if _exit_gate != null:
		_exit_gate.position = EXIT_GATE_CENTER
		_exit_gate.collision_layer = 4
		_exit_gate.collision_mask = 0
		var gate_collision := _exit_gate.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if gate_collision != null:
			gate_collision.disabled = false
			if gate_collision.shape is RectangleShape2D:
				var gate_shape := (gate_collision.shape as RectangleShape2D).duplicate() as RectangleShape2D
				gate_shape.size = EXIT_GATE_SIZE
				gate_collision.shape = gate_shape
	_build_irregular_boundary()
	_create_room_wall_art()

	var is_boss_room := floor_definition.boss_id != &"" and room_index == floor_definition.room_count - 1
	if is_boss_room:
		_hide_all_obstacles()
		if floor_definition.boss_id == &"hollow_warden":
			var boss_exit_door := _world_geometry.get_node_or_null("ExitDoor") as Sprite2D
			if boss_exit_door != null:
				boss_exit_door.visible = false
			_create_boss_room_entrance()
		else:
			var entrance := _world_geometry.get_node_or_null("BossRoomEntrance") as Sprite2D
			if entrance != null:
				entrance.visible = false
			_create_exit_door()
			_create_wall_torches()
		_build_navigation_grid()
		return

	_create_exit_door()
	_create_wall_torches()
	var floor_layouts: Array = _map_profile.get("layouts", ROOM_OBSTACLE_LAYOUTS) as Array
	if floor_layouts.is_empty():
		floor_layouts = ROOM_OBSTACLE_LAYOUTS
	_layout_index = posmod(layout_seed, floor_layouts.size())
	var layout: Array = floor_layouts[_layout_index]
	var floor_obstacle_textures := FloorMapProfiles.get_obstacle_textures(floor_definition.floor_number)
	var obstacle_container := _world_geometry.get_node("Obstacles") as Node2D
	_obstacle_rects.clear()
	_obstacle_collider_rects.clear()
	for obstacle_index in obstacle_container.get_child_count():
		var obstacle := obstacle_container.get_child(obstacle_index) as StaticBody2D
		var collision := obstacle.get_node("CollisionShape2D") as CollisionShape2D
		var is_active := obstacle_index < layout.size()
		collision.set_deferred("disabled", not is_active)
		var prop := obstacle.get_node_or_null("SuppliedDungeonProp") as Sprite2D
		if prop != null:
			prop.visible = is_active
		if is_active:
			var entry: Variant = layout[obstacle_index]
			var bounds: Rect2
			var variant_index := obstacle_index % maxi(1, floor_obstacle_textures.size())
			if typeof(entry) == TYPE_DICTIONARY:
				bounds = (entry as Dictionary).get("rect", Rect2(640.0, 360.0, 96.0, 38.0)) as Rect2
				variant_index = int((entry as Dictionary).get("variant", variant_index))
			else:
				bounds = entry as Rect2
			obstacle.position = bounds.position + bounds.size * 0.5
			var collider_size := Vector2(bounds.size.x, maxf(38.0, bounds.size.y))
			if collision.shape is RectangleShape2D:
				var rect_shape := (collision.shape as RectangleShape2D).duplicate() as RectangleShape2D
				rect_shape.size = collider_size
				collision.shape = rect_shape
			var collider_offset := Vector2(0.0, bounds.size.y * 0.65)
			collision.position = collider_offset
			_obstacle_rects.append(bounds)
			var collider_center := obstacle.position + collider_offset
			_obstacle_collider_rects.append(Rect2(collider_center - collider_size * 0.5, collider_size))
			if prop == null:
				push_error("The dungeon room scene is missing a static SuppliedDungeonProp node.")
				continue
			if not floor_obstacle_textures.is_empty():
				prop.texture = floor_obstacle_textures[posmod(variant_index, floor_obstacle_textures.size())] as Texture2D
			else:
				if _prop_texture == null:
					_prop_texture = AtlasTexture.new()
					_prop_texture.atlas = PROP_SHEET
					_prop_texture.region = Rect2(276.0, 430.0, 226.0, 254.0)
				prop.texture = _prop_texture
			prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			prop.scale = Vector2(0.56, 0.56)
			prop.position = Vector2(0.0, -34.0)
			prop.z_index = 2
			prop.visible = true
	_build_navigation_grid()


func _hide_all_obstacles() -> void:
	_obstacle_rects.clear()
	_obstacle_collider_rects.clear()
	var obstacle_container := _world_geometry.get_node_or_null("Obstacles") as Node2D
	if obstacle_container == null:
		return
	for obstacle_node in obstacle_container.get_children():
		var obstacle := obstacle_node as StaticBody2D
		if obstacle == null:
			continue
		var collision := obstacle.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if collision != null:
			collision.set_deferred("disabled", true)
		var prop := obstacle.get_node_or_null("SuppliedDungeonProp") as Sprite2D
		if prop != null:
			prop.visible = false


func get_obstacle_collider_rects() -> Array[Rect2]:
	return _obstacle_collider_rects.duplicate()


func _build_navigation_grid() -> void:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0, 0, NAV_COLS, NAV_ROWS)
	grid.cell_size = Vector2(NAV_CELL_SIZE, NAV_CELL_SIZE)
	grid.offset = Vector2(NAV_CELL_SIZE * 0.5, NAV_CELL_SIZE * 0.5)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()

	for y in range(NAV_ROWS):
		for x in range(NAV_COLS):
			var cell := Vector2i(x, y)
			var cell_center := Vector2((float(x) + 0.5) * NAV_CELL_SIZE, (float(y) + 0.5) * NAV_CELL_SIZE)
			var blocked := not is_point_inside_playable_area(cell_center, NAV_WALL_CLEARANCE)
			if not blocked and DOOR_BLOCKED_RECT.grow(NAV_OBSTACLE_CLEARANCE).has_point(cell_center):
				blocked = true
			if not blocked:
				for rect in _obstacle_collider_rects:
					if rect.grow(NAV_OBSTACLE_CLEARANCE).has_point(cell_center):
						blocked = true
						break
			if blocked:
				grid.set_point_solid(cell, true)

	# Gently penalize cells hugging walls/obstacles so mobs prefer open corridors
	for y in range(NAV_ROWS):
		for x in range(NAV_COLS):
			var cell := Vector2i(x, y)
			if grid.is_point_solid(cell):
				continue
			var near_solid := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					var nx := x + dx
					var ny := y + dy
					if nx < 0 or nx >= NAV_COLS or ny < 0 or ny >= NAV_ROWS or grid.is_point_solid(Vector2i(nx, ny)):
						near_solid = true
						break
				if near_solid:
					break
			if near_solid:
				grid.set_point_weight_scale(cell, 1.55)

	_nav_grid = grid


func has_clear_corridor(from_world: Vector2, to_world: Vector2, clearance: float = 16.0) -> bool:
	return _has_clear_local_corridor(to_local(from_world), to_local(to_world), clearance)


func _has_clear_local_corridor(local_from: Vector2, local_to: Vector2, clearance: float) -> bool:
	if _segment_intersects_rect(local_from, local_to, DOOR_BLOCKED_RECT.grow(clearance)):
		return false
	for rect in _obstacle_collider_rects:
		if _segment_intersects_rect(local_from, local_to, rect.grow(clearance)):
			return false
	var dist := local_from.distance_to(local_to)
	if dist <= 12.0:
		return true
	var wall_margin := maxf(10.0, clearance * 0.72)
	var samples := maxi(2, int(ceilf(dist / 28.0)))
	for i in range(1, samples):
		var t := float(i) / float(samples)
		var probe := local_from.lerp(local_to, t)
		if not is_point_inside_playable_area(probe, wall_margin):
			return false
	return true


func find_navigation_path(from_world: Vector2, to_world: Vector2, clearance: float = 18.0) -> PackedVector2Array:
	var local_from := to_local(from_world)
	var local_to := to_local(to_world)
	if _nav_grid == null or _has_clear_local_corridor(local_from, local_to, clearance):
		return PackedVector2Array([to_world])

	var start_cell := _find_nearest_walkable_cell(local_from)
	var end_cell := _find_nearest_walkable_cell(local_to)
	if start_cell.x < 0 or end_cell.x < 0:
		return PackedVector2Array([to_world])

	var raw_path := _nav_grid.get_point_path(start_cell, end_cell)
	if raw_path.is_empty():
		return PackedVector2Array([to_world])

	# Greedy line-of-sight string-pulling to smooth grid stair-stepping into crisp turns
	var smoothed_local: Array[Vector2] = []
	var anchor := local_from
	var cursor := 0
	var count := raw_path.size()
	while cursor < count:
		var furthest := cursor
		for probe_index in range(count - 1, cursor, -1):
			if _has_clear_local_corridor(anchor, raw_path[probe_index], clearance):
				furthest = probe_index
				break
		var next_pt := raw_path[furthest]
		if anchor.distance_squared_to(next_pt) > 64.0:
			smoothed_local.append(next_pt)
			anchor = next_pt
		cursor = furthest + 1

	if smoothed_local.is_empty():
		smoothed_local.append(local_to)
	elif smoothed_local.back().distance_squared_to(local_to) > 256.0:
		if smoothed_local.size() >= 2 and _has_clear_local_corridor(smoothed_local[smoothed_local.size() - 2], local_to, clearance):
			smoothed_local[smoothed_local.size() - 1] = local_to
		else:
			smoothed_local.append(local_to)

	var world_path := PackedVector2Array()
	for pt in smoothed_local:
		world_path.append(to_global(pt))
	return world_path


func _find_nearest_walkable_cell(local_point: Vector2) -> Vector2i:
	if _nav_grid == null:
		return Vector2i(-1, -1)
	var base_x := clampi(floori(local_point.x / NAV_CELL_SIZE), 0, NAV_COLS - 1)
	var base_y := clampi(floori(local_point.y / NAV_CELL_SIZE), 0, NAV_ROWS - 1)
	var base_cell := Vector2i(base_x, base_y)
	if not _nav_grid.is_point_solid(base_cell):
		return base_cell

	var best_cell := Vector2i(-1, -1)
	var best_dist_sq := INF
	for radius in range(1, 7):
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				if absi(dx) != radius and absi(dy) != radius:
					continue
				var nx := base_x + dx
				var ny := base_y + dy
				if nx < 0 or nx >= NAV_COLS or ny < 0 or ny >= NAV_ROWS:
					continue
				var candidate := Vector2i(nx, ny)
				if _nav_grid.is_point_solid(candidate):
					continue
				var center := Vector2((float(nx) + 0.5) * NAV_CELL_SIZE, (float(ny) + 0.5) * NAV_CELL_SIZE)
				var d_sq := center.distance_squared_to(local_point)
				if d_sq < best_dist_sq:
					best_dist_sq = d_sq
					best_cell = candidate
		if best_cell.x >= 0:
			return best_cell
	return best_cell


static func _segment_intersects_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	if rect.has_point(a) or rect.has_point(b):
		return true
	var d := b - a
	var t_min := 0.0
	var t_max := 1.0
	if absf(d.x) < 0.0001:
		if a.x < rect.position.x or a.x > rect.end.x:
			return false
	else:
		var inv_dx := 1.0 / d.x
		var tx1 := (rect.position.x - a.x) * inv_dx
		var tx2 := (rect.end.x - a.x) * inv_dx
		if tx1 > tx2:
			var tmp := tx1
			tx1 = tx2
			tx2 = tmp
		t_min = maxf(t_min, tx1)
		t_max = minf(t_max, tx2)
		if t_min > t_max:
			return false
	if absf(d.y) < 0.0001:
		if a.y < rect.position.y or a.y > rect.end.y:
			return false
	else:
		var inv_dy := 1.0 / d.y
		var ty1 := (rect.position.y - a.y) * inv_dy
		var ty2 := (rect.end.y - a.y) * inv_dy
		if ty1 > ty2:
			var tmp2 := ty1
			ty1 = ty2
			ty2 = tmp2
		t_min = maxf(t_min, ty1)
		t_max = minf(t_max, ty2)
		if t_min > t_max:
			return false
	return true


func _build_irregular_boundary() -> void:
	var boundary_body := _world_geometry.get_node_or_null("IrregularBoundary") as StaticBody2D
	if boundary_body == null:
		boundary_body = StaticBody2D.new()
		boundary_body.name = "IrregularBoundary"
		boundary_body.collision_layer = 4
		boundary_body.collision_mask = 0
		_world_geometry.add_child(boundary_body)
	for child in boundary_body.get_children():
		boundary_body.remove_child(child)
		child.queue_free()
	if _playable_polygon.size() < 3:
		return
	const WALL_THICKNESS := 32.0
	var vertex_count := _playable_polygon.size()
	for i in range(vertex_count):
		var a := _playable_polygon[i]
		var b := _playable_polygon[(i + 1) % vertex_count]
		if FloorMapProfiles.is_exit_edge(a, b):
			continue
		var edge := b - a
		var length := edge.length()
		if length < 1.0:
			continue
		# Clockwise polygon in screen space (y-down): outward normal is (edge.y, -edge.x) / length
		var outward := Vector2(edge.y / length, -edge.x / length)
		var wall_collider := CollisionShape2D.new()
		wall_collider.name = "EdgeWall%02d" % (i + 1)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(length + 18.0, WALL_THICKNESS)
		wall_collider.shape = shape
		wall_collider.position = (a + b) * 0.5 + outward * (WALL_THICKNESS * 0.5)
		wall_collider.rotation = edge.angle()
		boundary_body.add_child(wall_collider)
	_add_box_boundary_collider(boundary_body, "DoorTopBackstop", DOOR_TOP_BACKSTOP_CENTER, DOOR_TOP_BACKSTOP_SIZE)
	_add_box_boundary_collider(boundary_body, "DoorPillarLeft", DOOR_PILLAR_LEFT_CENTER, DOOR_PILLAR_SIZE)
	_add_box_boundary_collider(boundary_body, "DoorPillarRight", DOOR_PILLAR_RIGHT_CENTER, DOOR_PILLAR_SIZE)


func _add_box_boundary_collider(parent_body: StaticBody2D, node_name: String, center: Vector2, box_size: Vector2) -> void:
	var collider := CollisionShape2D.new()
	collider.name = node_name
	var shape := RectangleShape2D.new()
	shape.size = box_size
	collider.shape = shape
	collider.position = center
	parent_body.add_child(collider)


func _create_room_wall_art() -> void:
	var is_deep_dungeon := floor_definition.floor_number >= 5
	var walls := _world_geometry.get_node_or_null("SuppliedWalls") as Node2D
	if walls == null:
		push_error("The dungeon room scene is missing its static SuppliedWalls node.")
		return
	for wall_node in walls.get_children():
		var wall := wall_node as Sprite2D
		if wall == null:
			continue
		if is_deep_dungeon:
			if _deep_wall_texture == null:
				_deep_wall_texture = AtlasTexture.new()
				_deep_wall_texture.atlas = DEEP_WALL_ATLAS
				_deep_wall_texture.region = WALL_TILE_REGION
			wall.texture = _deep_wall_texture
		else:
			if _upper_wall_texture == null:
				_upper_wall_texture = AtlasTexture.new()
				_upper_wall_texture.atlas = UPPER_WALL_ATLAS
				_upper_wall_texture.region = WALL_TILE_REGION
			wall.texture = _upper_wall_texture
		wall.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Irregular floor maps render textured pixel-art walls along their non-box silhouette
		wall.visible = false


func _create_wall_tile(atlas: Texture2D, tile_position: Vector2, tile_rotation: float = 0.0) -> Sprite2D:
	var wall := Sprite2D.new()
	var wall_texture := AtlasTexture.new()
	wall_texture.atlas = atlas
	wall_texture.region = WALL_TILE_REGION
	wall.texture = wall_texture
	wall.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wall.position = tile_position
	wall.rotation = tile_rotation
	wall.scale = Vector2.ONE * 0.95
	wall.z_index = 0
	_world_geometry.add_child(wall)
	return wall


func _create_boss_room_entrance() -> void:
	var entrance := _world_geometry.get_node_or_null("BossRoomEntrance") as Sprite2D
	if entrance == null:
		push_error("The dungeon room scene is missing its static BossRoomEntrance node.")
		return
	if _boss_entrance_texture == null:
		_boss_entrance_texture = AtlasTexture.new()
		_boss_entrance_texture.atlas = BOSS_ROOM_ENTRANCE_SHEET
		_boss_entrance_texture.region = BOSS_ROOM_ENTRANCE_REGION
	entrance.texture = _boss_entrance_texture
	entrance.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	entrance.position = Vector2(ROOM_SIZE.x * 0.5, 116.0)
	entrance.scale = Vector2.ONE * 0.22
	entrance.z_index = 0
	entrance.visible = true


func _create_exit_door() -> void:
	_exit_door_sprite = _world_geometry.get_node_or_null("ExitDoor") as Sprite2D
	if _exit_door_sprite == null:
		push_error("The dungeon room scene is missing its static ExitDoor node.")
		return
	_exit_door_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_exit_door_sprite.position = Vector2(ROOM_SIZE.x * 0.5, EXIT_Y + 34.0)
	_exit_door_sprite.scale = Vector2(0.3, 0.3)
	_set_exit_door_state(false)


func _set_exit_door_state(is_open: bool) -> void:
	if not is_instance_valid(_exit_door_sprite):
		return
	if _locked_door_texture == null:
		_locked_door_texture = AtlasTexture.new()
		_locked_door_texture.atlas = DUNGEON_DOOR_SHEET
		_locked_door_texture.region = LOCKED_DOOR_REGION
	if _open_door_texture == null:
		_open_door_texture = AtlasTexture.new()
		_open_door_texture.atlas = DUNGEON_DOOR_SHEET
		_open_door_texture.region = OPEN_DOOR_REGION
	_exit_door_sprite.texture = _open_door_texture if is_open else _locked_door_texture
	_exit_door_sprite.offset = OPEN_DOOR_SPRITE_OFFSET if is_open else LOCKED_DOOR_SPRITE_OFFSET
	(get_node("/root/AudioManager") as GameAudioManager).play_sfx(
		"door_unlock" if is_open else "door_lock"
	)
	_spawn_door_state_effect(is_open)


func _spawn_door_state_effect(is_open: bool) -> void:
	var effect := _world_geometry.get_node_or_null("DoorStateEffect") as Sprite2D
	if effect == null:
		push_error("The dungeon room scene is missing its static DoorStateEffect node.")
		return
	if _locked_door_effect_texture == null:
		_locked_door_effect_texture = AtlasTexture.new()
		_locked_door_effect_texture.atlas = DOOR_STATE_EFFECT_SHEET
		_locked_door_effect_texture.region = Rect2(
			Vector2.ZERO,
			DOOR_STATE_EFFECT_FRAME_SIZE
		)
	if _open_door_effect_texture == null:
		_open_door_effect_texture = AtlasTexture.new()
		_open_door_effect_texture.atlas = DOOR_STATE_EFFECT_SHEET
		_open_door_effect_texture.region = Rect2(
			Vector2(DOOR_STATE_EFFECT_FRAME_SIZE.x, 0.0),
			DOOR_STATE_EFFECT_FRAME_SIZE
		)
	effect.texture = _open_door_effect_texture if is_open else _locked_door_effect_texture
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.position = _exit_door_sprite.position
	effect.scale = Vector2.ONE * 0.12
	effect.z_index = 2
	effect.visible = true
	effect.modulate.a = 1.0
	var tween := effect.create_tween()
	tween.tween_property(effect, "modulate:a", 0.0, 0.55)
	tween.tween_callback(func() -> void: effect.visible = false)


func _create_wall_torches() -> void:
	var torch_positions: Array = _map_profile.get(
		"torch_positions",
		[Vector2(96.0, 210.0), Vector2(ROOM_SIZE.x - 96.0, 210.0)]
	) as Array
	for torch_index in 2:
		var torch_name := "WallTorch%d" % (torch_index + 1)
		var torch := _world_geometry.get_node_or_null(torch_name) as Sprite2D
		if torch == null:
			push_error("The dungeon room scene is missing static node %s." % torch_name)
			continue
		if _wall_torch_texture == null:
			_wall_torch_texture = AtlasTexture.new()
			_wall_torch_texture.atlas = PROP_SHEET
			_wall_torch_texture.region = WALL_TORCH_REGION
		torch.texture = _wall_torch_texture
		torch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if torch_index < torch_positions.size():
			torch.position = torch_positions[torch_index] as Vector2
		else:
			torch.position = Vector2(96.0 if torch_index == 0 else ROOM_SIZE.x - 96.0, 210.0)
		torch.scale = Vector2(0.32, 0.32)
		torch.flip_h = torch_index == 1
		torch.z_index = 1
		torch.visible = true


func _configure_floor_layer() -> void:
	var floor_layer := get_node_or_null("FloorLayer") as TileMapLayer
	if floor_layer == null:
		push_error("A dungeon room is missing its FloorLayer TileMapLayer.")
		return

	var is_deep_dungeon := floor_definition.floor_number >= 5
	floor_layer.tile_set = _get_floor_tile_set(is_deep_dungeon)
	floor_layer.position = Vector2(
		(ROOM_SIZE.x - FLOOR_TILE_SIZE.x * FLOOR_LAYER_COLUMNS) * 0.5,
		(ROOM_SIZE.y - FLOOR_TILE_SIZE.y * FLOOR_LAYER_ROWS) * 0.5
	)
	floor_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_layer.clear()
	for y in range(FLOOR_LAYER_ROWS):
		for x in range(FLOOR_LAYER_COLUMNS):
			var tile_index := posmod(layout_seed + x * 5 + y * 7 + x * y * 2, FLOOR_ATLAS_COLUMNS * FLOOR_ATLAS_ROWS)
			var atlas_coords := Vector2i(
				posmod(tile_index, FLOOR_ATLAS_COLUMNS),
				floori(float(tile_index) / FLOOR_ATLAS_COLUMNS)
			)
			floor_layer.set_cell(Vector2i(x, y), 0, atlas_coords)

	var map_backdrop := get_node_or_null("MapBackdrop") as Sprite2D
	if map_backdrop != null:
		map_backdrop.texture = FloorMapProfiles.get_map_texture(floor_definition.floor_number)
		map_backdrop.position = Vector2.ZERO
		map_backdrop.centered = false
		map_backdrop.z_index = 0
		map_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		map_backdrop.visible = true
		floor_layer.visible = false
	else:
		var is_boss_room := floor_definition.boss_id != &"" and room_index == floor_definition.room_count - 1
		floor_layer.visible = not is_boss_room


static func _get_floor_tile_set(is_deep_dungeon: bool) -> TileSet:
	var cache_key := "deep" if is_deep_dungeon else "upper"
	if _floor_tile_sets.has(cache_key):
		return _floor_tile_sets[cache_key] as TileSet

	var atlas_source := TileSetAtlasSource.new()
	atlas_source.texture = DEEP_FLOOR_ATLAS if is_deep_dungeon else UPPER_FLOOR_ATLAS
	atlas_source.texture_region_size = FLOOR_TILE_SIZE
	atlas_source.margins = FLOOR_ATLAS_MARGIN
	atlas_source.separation = FLOOR_ATLAS_SEPARATION
	for y in range(FLOOR_ATLAS_ROWS):
		for x in range(FLOOR_ATLAS_COLUMNS):
			atlas_source.create_tile(Vector2i(x, y))

	var tile_set := TileSet.new()
	tile_set.tile_size = FLOOR_TILE_SIZE
	tile_set.add_source(atlas_source, 0)
	_floor_tile_sets[cache_key] = tile_set
	return tile_set


func _draw() -> void:
	if floor_definition == null:
		return
	var map_backdrop := get_node_or_null("MapBackdrop") as Sprite2D
	if map_backdrop != null and map_backdrop.visible:
		return
	var is_boss_room := floor_definition.boss_id != &"" and room_index == floor_definition.room_count - 1
	if is_boss_room:
		var texture_size := BOSS_ARENA_BACKGROUND.get_size()
		var cover_scale := maxf(ROOM_SIZE.x / texture_size.x, ROOM_SIZE.y / texture_size.y)
		var source_size := ROOM_SIZE / cover_scale
		var source_origin := (texture_size - source_size) * 0.5
		draw_texture_rect_region(
			BOSS_ARENA_BACKGROUND,
			Rect2(Vector2.ZERO, ROOM_SIZE),
			Rect2(source_origin, source_size),
			Color(0.82, 0.82, 0.9, 1.0)
		)
		draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color(0.02, 0.015, 0.03, 0.2))
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color(0.02, 0.015, 0.03, 0.12))
