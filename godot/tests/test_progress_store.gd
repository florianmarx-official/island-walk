extends RefCounted
class_name TestProgressStore


func run() -> Array:
	var failures: Array = []
	var path := "user://test_progress_islandwalk.cfg"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

	var p = load("res://scripts/game/progress_store.gd").new()
	p.configure(path)
	p.load_from_disk()
	if p.is_discovered("vp_cliff"):
		failures.append("should start undiscovered")
	if not p.discover("vp_cliff"):
		failures.append("first discover should return true")
	if p.discover("vp_cliff"):
		failures.append("second discover should return false")
	if not p.is_discovered("vp_cliff"):
		failures.append("should be discovered")
	p.save_to_disk()

	var p2 = load("res://scripts/game/progress_store.gd").new()
	p2.configure(path)
	p2.load_from_disk()
	if not p2.is_discovered("vp_cliff"):
		failures.append("persist failed")

	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("NOT_A_VALID_CFG{{{")
	f.close()
	var p3 = load("res://scripts/game/progress_store.gd").new()
	p3.configure(path)
	p3.load_from_disk()
	if p3.is_discovered("vp_cliff"):
		failures.append("corrupt should yield empty defaults")

	DirAccess.remove_absolute(path)
	return failures
