extends RefCounted
class_name Compass

## Godot camera yaw: 0 looks along -Z (North). Positive yaw turns toward +X (East).

func degrees_from_yaw(yaw_rad: float) -> int:
	var deg := rad_to_deg(yaw_rad)
	var n := fposmod(deg, 360.0)
	return int(round(n)) % 360


func cardinal_from_degrees(degrees: int) -> String:
	var d := ((degrees % 360) + 360) % 360
	if d >= 338 or d < 23:
		return "N"
	if d < 68:
		return "NE"
	if d < 113:
		return "E"
	if d < 158:
		return "SE"
	if d < 203:
		return "S"
	if d < 248:
		return "SW"
	if d < 293:
		return "W"
	return "NW"


func format_heading(yaw_rad: float) -> String:
	var deg := degrees_from_yaw(yaw_rad)
	return "%s %d°" % [cardinal_from_degrees(deg), deg]
