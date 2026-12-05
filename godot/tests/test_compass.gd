extends RefCounted
class_name TestCompass


func run() -> Array:
	var failures: Array = []
	var c = load("res://scripts/game/compass.gd").new()

	if c.degrees_from_yaw(0.0) != 0:
		failures.append("yaw0 expected 0 got %s" % c.degrees_from_yaw(0.0))
	if c.cardinal_from_degrees(0) != "N":
		failures.append("0° cardinal")
	if c.cardinal_from_degrees(45) != "NE":
		failures.append("45° cardinal")
	if c.cardinal_from_degrees(90) != "E":
		failures.append("90° cardinal")
	if c.cardinal_from_degrees(180) != "S":
		failures.append("180° cardinal")
	if c.cardinal_from_degrees(270) != "W":
		failures.append("270° cardinal")
	if c.degrees_from_yaw(PI / 2.0) != 90:
		failures.append("yaw +90° expected 90")
	var d = c.degrees_from_yaw(-PI / 2.0)
	if d != 270:
		failures.append("yaw -90° expected 270 got %s" % d)
	return failures
