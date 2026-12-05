extends RefCounted
class_name DistanceTracker

var meters: float = 0.0
const MIN_STEP := 0.02


func reset() -> void:
	meters = 0.0


func integrate(from_pos: Vector3, to_pos: Vector3) -> void:
	var a := Vector2(from_pos.x, from_pos.z)
	var b := Vector2(to_pos.x, to_pos.z)
	var d := a.distance_to(b)
	if d >= MIN_STEP:
		meters += d


func format_meters() -> String:
	if meters < 1000.0:
		return "%.1f m" % meters
	return "%.2f km" % (meters / 1000.0)
