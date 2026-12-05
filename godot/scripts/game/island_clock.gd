extends RefCounted
class_name IslandClock

var _sim_seconds: float = 0.0
var _time_scale: float = 60.0


func setup(start_sim_seconds: float, time_scale: float) -> void:
	_sim_seconds = start_sim_seconds
	_time_scale = time_scale


func advance(delta_real: float) -> void:
	_sim_seconds = fposmod(_sim_seconds + delta_real * _time_scale, 86400.0)


func format_time() -> String:
	var total := int(floor(_sim_seconds)) % 86400
	var h := int(total / 3600)
	var m := int((total % 3600) / 60)
	return "%02d:%02d" % [h, m]
