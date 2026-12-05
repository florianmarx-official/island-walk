extends Node3D
class_name IslandMeta

@export var world_min: Vector2 = Vector2(-50, -50)
@export var world_max: Vector2 = Vector2(50, 50)


func world_to_uv(pos: Vector3) -> Vector2:
	var u := inverse_lerp(world_min.x, world_max.x, pos.x)
	var v := inverse_lerp(world_min.y, world_max.y, pos.z)
	return Vector2(clampf(u, 0.0, 1.0), clampf(v, 0.0, 1.0))
