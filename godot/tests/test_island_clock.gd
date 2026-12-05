extends RefCounted
class_name TestIslandClock


func run() -> Array:
	var failures: Array = []
	var c = load("res://scripts/game/island_clock.gd").new()
	c.setup(6 * 3600.0, 60.0)
	if c.format_time() != "06:00":
		failures.append("start time %s" % c.format_time())
	c.advance(60.0)
	if c.format_time() != "07:00":
		failures.append("after 1 real min expected 07:00 got %s" % c.format_time())
	return failures
