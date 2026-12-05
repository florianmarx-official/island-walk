extends SceneTree


func _init() -> void:
	var all_failures: Array = []
	var suites: Array = [
		"res://tests/test_compass.gd",
		"res://tests/test_distance_tracker.gd",
		"res://tests/test_island_clock.gd",
		"res://tests/test_progress_store.gd",
	]
	for path in suites:
		if not ResourceLoader.exists(path):
			continue
		var suite = load(path).new()
		var fails: Array = suite.run()
		for f in fails:
			all_failures.append("%s: %s" % [path, f])
	if all_failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("TEST FAILURES:")
		for f in all_failures:
			print(" - ", f)
		quit(1)
