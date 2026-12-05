extends RefCounted
class_name ProgressStore

var _path: String = "user://progress.cfg"
var _discovered: Dictionary = {}


func configure(path: String) -> void:
	_path = path


func load_from_disk() -> void:
	_discovered.clear()
	var cfg := ConfigFile.new()
	var err := cfg.load(_path)
	if err != OK:
		return
	if cfg.has_section("discovered"):
		for key in cfg.get_section_keys("discovered"):
			if bool(cfg.get_value("discovered", key, false)):
				_discovered[key] = true


func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	for key in _discovered.keys():
		cfg.set_value("discovered", key, true)
	cfg.save(_path)


func is_discovered(id: String) -> bool:
	return _discovered.has(id)


## Returns true if this call newly discovered the id.
func discover(id: String) -> bool:
	if _discovered.has(id):
		return false
	_discovered[id] = true
	save_to_disk()
	return true


func all_discovered_ids() -> PackedStringArray:
	return PackedStringArray(_discovered.keys())
