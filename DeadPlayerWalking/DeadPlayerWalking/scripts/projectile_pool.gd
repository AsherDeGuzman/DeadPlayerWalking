extends Node
class_name GameProjectilePool

const PROJECTILE_SCENE := preload("res://scenes/projectiles/crossbow_projectile.tscn")

var _available: Array[CrossbowProjectile] = []


func spawn(
	parent: Node,
	projectile_direction: Vector2,
	projectile_damage: int,
	projectile_speed: float,
	projectile_range: float,
	projectile_name: String,
	projectile_group: StringName,
	pierce_count: int = 0
) -> CrossbowProjectile:
	var projectile: CrossbowProjectile
	if not _available.is_empty():
		projectile = _available.pop_back()
	else:
		projectile = PROJECTILE_SCENE.instantiate() as CrossbowProjectile
	if projectile == null:
		push_error("The crossbow projectile scene could not be instantiated.")
		return null
	projectile.name = projectile_name
	parent.add_child(projectile)
	projectile.reinitialize(
		projectile_direction,
		projectile_damage,
		projectile_speed,
		projectile_range,
		projectile_group,
		pierce_count
	)
	projectile.visible = true
	projectile.set_physics_process(true)
	projectile.set_deferred("monitoring", true)
	return projectile


func release(projectile: CrossbowProjectile) -> void:
	if projectile == null or not is_instance_valid(projectile):
		return
	projectile.set_physics_process(false)
	projectile.set_deferred("monitoring", false)
	projectile.visible = false
	if projectile.get_parent() != null:
		projectile.get_parent().remove_child(projectile)
	if not _available.has(projectile):
		_available.append(projectile)


func _exit_tree() -> void:
	for projectile in _available:
		if is_instance_valid(projectile):
			projectile.queue_free()
	_available.clear()
