extends RefCounted
class_name TestDistanceTracker


func run() -> Array:
	var failures: Array = []
	var t = load("res://scripts/game/distance_tracker.gd").new()
	t.reset()
	if t.meters != 0.0:
		failures.append("reset not zero")
	t.integrate(Vector3.ZERO, Vector3(3, 0, 4))
	if abs(t.meters - 5.0) > 0.01:
		failures.append("expected 5m got %s" % t.meters)
	t.integrate(Vector3(3, 0, 4), Vector3(3, 10, 4))
	if abs(t.meters - 5.0) > 0.01:
		failures.append("vertical should not add distance")
	t.integrate(Vector3(3, 0, 4), Vector3(3.001, 0, 4))
	if abs(t.meters - 5.0) > 0.01:
		failures.append("jitter should be ignored")
	return failures
