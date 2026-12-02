extends SceneTree

var _failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== Door & Map Collision Verification ===")
	var level_scene := load("res://scenes/core/level01.tscn") as PackedScene
	_expect(level_scene != null, "Level01 scene should load.")
	if level_scene == null:
		quit(1)
		return

	var level := level_scene.instantiate() as Level01Controller
	root.add_child(level)
	await process_frame

	level.begin_run({
		"player_class": "swordsman",
		"equipped_skills": ["", "", ""],
		"skill_levels": {},
	}, [], 1, 0, 0, false, true, "medium")
	await process_frame
	await physics_frame

	var player := level.get_node("Player") as RunnerController
	var room := level.get_current_room()
	_expect(room != null and not room.is_exit_unlocked(), "Room 1 should start with its exit door locked.")

	# Disable enemy AI movement so enemies do not interfere with player physics tests
	var enemies := room.get_node("Enemies")
	for child in enemies.get_children():
		child.set_physics_process(false)
		var col := child.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null:
			col.disabled = true

	# 1. Verify LockedExit and DoorFrame colliders exist with expected geometry
	var locked_exit := room.get_node_or_null("WorldGeometry/LockedExit") as StaticBody2D
	var locked_shape := locked_exit.get_node("CollisionShape2D").shape as RectangleShape2D if locked_exit != null else null
	var boundary := room.get_node_or_null("WorldGeometry/IrregularBoundary") as StaticBody2D
	_expect(
		locked_exit != null
		and locked_shape != null
		and locked_exit.position.is_equal_approx(DungeonRoom.EXIT_GATE_CENTER)
		and locked_shape.size.is_equal_approx(DungeonRoom.EXIT_GATE_SIZE),
		"LockedExit should cover the full visual door footprint."
	)
	_expect(
		boundary != null
		and boundary.get_node_or_null("DoorTopBackstop") is CollisionShape2D
		and boundary.get_node_or_null("DoorPillarLeft") is CollisionShape2D
		and boundary.get_node_or_null("DoorPillarRight") is CollisionShape2D,
		"IrregularBoundary should include DoorTopBackstop, DoorPillarLeft, and DoorPillarRight colliders."
	)

	# 2. Walking straight UP into the LOCKED door must stop at the door threshold (~y=187), not pass through!
	player.global_position = room.to_global(Vector2(640.0, 240.0))
	await physics_frame
	for _i in range(45):
		player.velocity = Vector2(0.0, -240.0)
		player.move_and_slide()
		await physics_frame
	var locked_up_local := room.to_local(player.global_position)
	_expect(
		locked_up_local.y >= 184.0 and not room.is_player_at_exit(player),
		"Player walking into locked door should stop in front of the door threshold (got y=%.1f)." % locked_up_local.y
	)

	# 3. Walking RIGHT into the side of the door pillar at y=120 must be blocked (~x<=532), not pass through!
	player.global_position = room.to_global(Vector2(490.0, 120.0))
	await physics_frame
	for _i in range(45):
		player.velocity = Vector2(240.0, 0.0)
		player.move_and_slide()
		await physics_frame
	var side_hit_local := room.to_local(player.global_position)
	_expect(
		side_hit_local.x <= 534.0 and not room.is_player_at_exit(player),
		"Player walking sideways into the door frame must be blocked by DoorPillarLeft (got x=%.1f)." % side_hit_local.x
	)

	# 4. Unlock the room: LockedExit is removed, pillars and top backstop remain solid
	room.call("_unlock_exit")
	await process_frame
	await physics_frame

	# 4a. Even when unlocked, walking UP into the left stone archway pillar (x=575) must still collide!
	player.global_position = room.to_global(Vector2(575.0, 240.0))
	await physics_frame
	for _i in range(45):
		player.velocity = Vector2(0.0, -240.0)
		player.move_and_slide()
		await physics_frame
	var pillar_hit_local := room.to_local(player.global_position)
	_expect(
		pillar_hit_local.y >= 184.0,
		"Unlocked door archway pillars should remain solid (got y=%.1f)." % pillar_hit_local.y
	)

	# 4b. Even when unlocked with exit transition temporarily blocked, player walking straight UP through the open doorway
	# must enter the archway (y < 140) and be stopped by DoorTopBackstop (y >= 64) instead of walking off the map!
	player._exit_transition_block_time = 5.0
	player.global_position = room.to_global(Vector2(640.0, 240.0))
	await physics_frame
	for _i in range(60):
		player.velocity = Vector2(0.0, -240.0)
		player.move_and_slide()
		await physics_frame
	var open_backstop_local := room.to_local(player.global_position)
	_expect(
		open_backstop_local.y <= 138.0
		and open_backstop_local.y >= 64.0
		and room.is_player_at_exit(player),
		"Unlocked doorway should let player enter the exit zone while DoorTopBackstop keeps them inside the map (got y=%.1f)." % open_backstop_local.y
	)

	# 4c. Clearing transition block and walking into the open doorway should smoothly advance to Room 2
	player._exit_transition_block_time = 0.0
	player.global_position = room.to_global(Vector2(640.0, 210.0))
	await physics_frame
	for _i in range(45):
		if level.get_current_room_number() == 2:
			break
		player.velocity = Vector2(0.0, -240.0)
		player.move_and_slide()
		await physics_frame
	var wait_frames := 0
	while level.get_current_room_number() != 2 and wait_frames < 120:
		await process_frame
		wait_frames += 1
	_expect(
		level.get_current_room_number() == 2,
		"Walking through the unlocked exit doorway should transition cleanly to Room 2 (got room=%d)." % level.get_current_room_number()
	)

	level.queue_free()
	await process_frame

	if _failed:
		print("=== DOOR COLLISION TESTS FAILED ===")
		quit(1)
	else:
		print("=== ALL DOOR COLLISION TESTS PASSED ===")
		quit(0)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: %s" % message)
	else:
		print("  [PASS] %s" % message)
