extends Node3D

@onready var player: PlayerController = $Player
@onready var island: Node3D = $Island
@onready var island_meta: IslandMeta = $Island/IslandMeta
@onready var hud: ExplorerHUD = $GameUI/Root/HUD
@onready var joystick: Control = $GameUI/Root/Joystick
@onready var look_area: Control = $GameUI/Root/LookArea
@onready var splash: Control = $GameUI/Root/Splash

var _distance := DistanceTracker.new()
var _clock := IslandClock.new()
var _compass := Compass.new()
var _progress := ProgressStore.new()
var _zone_name: String = "Nordstrand"
var _last_pos: Vector3
var _spawn: Vector3 = Vector3(0, 3, 30)
var _wired: bool = false


func _ready() -> void:
	_clock.setup(8.0 * 3600.0, 48.0)
	_progress.configure("user://progress.cfg")
	_progress.load_from_disk()
	_distance.reset()

	if joystick and joystick.has_signal("vector_changed"):
		joystick.connect("vector_changed", _on_move)
	if look_area and look_area.has_signal("look_delta"):
		look_area.connect("look_delta", _on_look)

	if splash:
		splash.visible = true
		splash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		get_tree().create_timer(1.0).timeout.connect(_hide_splash)

	call_deferred("_place_player")
	call_deferred("_wire_world")


func _hide_splash() -> void:
	if splash:
		splash.visible = false


func _place_player() -> void:
	var x := 0.0
	var z := 30.0
	var ground_y := 0.55
	if island and island.has_method("height_at"):
		ground_y = float(island.call("height_at", x, z))
	var eye := 1.7
	if player:
		eye = player.eye_height
		if player.has_method("_find_island"):
			player.call("_find_island")
	_spawn = Vector3(x, ground_y + eye, z)
	if player:
		player.global_position = _spawn
		player.velocity = Vector3.ZERO
		# Face the ocean (+Z)
		player.add_look(PI, 0.0)
		if player.camera:
			player.camera.current = true
		_last_pos = player.global_position
	print("[IslandWalk] spawn beach y=", ground_y, " pos=", _spawn)


func _wire_world() -> void:
	if _wired:
		return
	_wired = true
	for z in get_tree().get_nodes_in_group("zones"):
		if z is ZoneVolume:
			(z as ZoneVolume).zone_entered.connect(_on_zone_entered)
	for p in get_tree().get_nodes_in_group("pois"):
		if p is PoiMarker:
			(p as PoiMarker).discovered.connect(_on_poi_discovered)


func _on_move(v: Vector2) -> void:
	if player:
		player.set_move_vector(Vector2(v.x, -v.y))


func _on_look(yaw: float, pitch: float) -> void:
	if player:
		player.add_look(yaw, pitch)


func _process(_delta: float) -> void:
	if player and joystick and joystick.has_method("get_vector"):
		var v: Vector2 = joystick.call("get_vector")
		player.set_move_vector(Vector2(v.x, -v.y))


func _on_zone_entered(_id: String, display_name: String) -> void:
	_zone_name = display_name


func _on_poi_discovered(id: String, display_name: String) -> void:
	if _progress.discover(id) and hud:
		hud.show_toast("Entdeckt: %s" % display_name)


func _physics_process(delta: float) -> void:
	if player == null or hud == null:
		return
	if player.global_position.y < -5.0:
		player.global_position = _spawn
		player.velocity = Vector3.ZERO
	var pos := player.global_position
	_distance.integrate(_last_pos, pos)
	_last_pos = pos
	_clock.advance(delta)
	var heading := _compass.format_heading(player.get_yaw())
	hud.update_view(heading, _distance.format_meters(), _zone_name, _clock.format_time())
	if island_meta:
		hud.set_minimap_player_uv(island_meta.world_to_uv(pos))
