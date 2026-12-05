extends Node3D
class_name IslandBuilder

## Loads the Blender-authored island (glTF) and provides height_at() for walking.
## Regenerate mesh:
##   "C:\Program Files\Blender Foundation\Blender 3.0\blender.exe" --background --python blender/create_island.py

const MODEL_PATH := "res://assets/models/island.glb"
const WATER_Y := 0.05

## Blender script uses XY horizontal, Z up.
## glTF → Godot: Blender (x,y,z) ≈ Godot (x, z, -y)
## So height_at(godot_x, godot_z) uses island_height(godot_x, -godot_z).


func _ready() -> void:
	_build_environment()
	var ok := _load_blender_island()
	if not ok:
		push_error("[IslandWalk] Failed to load Blender island — run blender/create_island.py")
		_fallback_simple()
	_build_zones_and_pois()
	_self_check()


func height_at(x: float, z: float) -> float:
	# Match blender/create_island.py island_height(x, y) with y = -z
	return _island_height(x, -z)


func _island_height(bx: float, by: float) -> float:
	var rx := bx / 42.0
	var ry := by / 36.0
	var dist := sqrt(rx * rx + ry * ry)

	if dist > 1.2:
		return -2.5
	if dist > 1.0:
		var t := (dist - 1.0) / 0.2
		return lerpf(0.1, -2.5, t)

	# Approximate noise with hash (must be close enough for walking)
	var n := _hash_noise(bx * 0.04, by * 0.04)
	var d := _hash_noise(bx * 0.12 + 10.0, by * 0.12) * 0.35

	var beach_w := smoothstep(0.42, 0.78, dist)
	var beach_h := 0.45 + n * 0.06

	if by > 12.0 and absf(bx) < 20.0:
		var ns := smoothstep(12.0, 18.0, by)
		beach_w = maxf(beach_w, ns)
		beach_h = lerpf(beach_h, 0.42 + n * 0.03, ns)

	var inland := 1.0 - beach_w
	var interior := 1.2 + n * 1.0 + d
	var hills := maxf(n, 0.0) * 2.2 * inland * inland

	var ridge := 0.0
	if bx < -6.0 and inland > 0.3:
		ridge = smoothstep(-6.0, -22.0, -bx) * inland * (3.5 + n * 1.0)

	var land := interior * inland + beach_h * beach_w + hills + ridge
	if dist > 0.9:
		land = lerpf(land, 0.12, smoothstep(0.9, 1.0, dist))

	return maxf(land, 0.05) if dist < 1.0 else land


func _hash_noise(x: float, y: float) -> float:
	# Cheap -1..1 noise (not identical to Blender, but smooth enough)
	var n := sin(x * 12.9898 + y * 78.233) * 43758.5453
	return fposmod(n, 1.0) * 2.0 - 1.0


func _load_blender_island() -> bool:
	if not ResourceLoader.exists(MODEL_PATH):
		return false
	var packed: Resource = load(MODEL_PATH)
	if packed == null:
		return false

	var inst: Node = null
	if packed is PackedScene:
		inst = (packed as PackedScene).instantiate()
	else:
		return false

	inst.name = "BlenderIsland"
	# glTF from Blender is usually correct orientation; if upside down, fix here
	add_child(inst)

	# Ensure meshes cast shadows
	_setup_meshes(inst)
	print("[IslandWalk] Loaded Blender island: ", MODEL_PATH)
	return true


func _setup_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for c in node.get_children():
		_setup_meshes(c)


func _fallback_simple() -> void:
	# Minimal sand disc if glb missing
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 38
	cyl.bottom_radius = 38
	cyl.height = 0.55
	mi.mesh = cyl
	mi.position.y = 0.275
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.75, 0.55)
	mi.material_override = m
	add_child(mi)


func _build_environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color(0.28, 0.55, 0.92)
	proc.sky_horizon_color = Color(0.82, 0.92, 0.98)
	proc.ground_bottom_color = Color(0.12, 0.3, 0.35)
	proc.ground_horizon_color = Color(0.55, 0.75, 0.82)
	proc.sky_energy_multiplier = 1.15
	sky.sky_material = proc
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.0
	e.ssao_enabled = true
	e.ssao_intensity = 1.3
	e.glow_enabled = true
	e.glow_intensity = 0.2
	e.fog_enabled = true
	e.fog_density = 0.00035
	e.fog_light_color = Color(0.75, 0.88, 0.96)
	env.environment = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 45, 0)
	sun.light_color = Color(1.0, 0.97, 0.9)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, -120, 0)
	fill.light_color = Color(0.55, 0.72, 0.95)
	fill.light_energy = 0.3
	add_child(fill)


func _build_zones_and_pois() -> void:
	_zone("nordstrand", "Nordstrand", Vector3(36, 12, 20), Vector3(0, 2, 28))
	_zone("suedlagune", "Südlagune", Vector3(28, 12, 18), Vector3(0, 2, -28))
	_zone("palmenhain", "Palmenhain", Vector3(30, 12, 24), Vector3(12, 2, 8))
	_zone("felsgrat", "Felsgrat", Vector3(22, 14, 20), Vector3(-14, 3, -6))
	_zone("dschungel", "Innenland-Dschungel", Vector3(28, 12, 24), Vector3(0, 2, 0))

	_poi("vp_nordblick", "Nordblick", 0, Vector3(0, 0, 30))
	_poi("vp_cliff", "Felskanzel", 0, Vector3(-14, 0, -6))
	_poi("vp_lagoon", "Lagunenrand", 0, Vector3(4, 0, -26))
	for i in 8:
		var ang := float(i) / 8.0 * TAU
		_poi("trace_%d" % i, "Muschel", 1, Vector3(cos(ang) * 30.0, 0, sin(ang) * 30.0))


func _zone(id: String, display: String, size: Vector3, pos: Vector3) -> void:
	var z = load("res://scripts/world/zone_volume.gd").new() as Area3D
	z.set("zone_id", id)
	z.set("zone_display_name", display)
	z.position = pos
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	z.add_child(c)
	add_child(z)


func _poi(id: String, display: String, kind: int, pos: Vector3) -> void:
	var h := height_at(pos.x, pos.z)
	if h < 0.0:
		return
	var a = load("res://scripts/world/poi_marker.gd").new() as Area3D
	a.set("poi_id", id)
	a.set("display_name", display)
	a.set("kind", kind)
	a.position = Vector3(pos.x, h + 0.25, pos.z)
	var c := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 2.0
	c.shape = s
	a.add_child(c)
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.18
	sp.height = 0.36
	mi.mesh = sp
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.8, 0.35) if kind == 0 else Color(0.9, 0.88, 0.8)
	mi.material_override = m
	a.add_child(mi)
	add_child(a)


func _self_check() -> void:
	var beach := height_at(0, 30)
	var grass := height_at(0, 0)
	var sea := height_at(0, 55)
	var has_model := ResourceLoader.exists(MODEL_PATH)
	print("[IslandWalk] blender model=", has_model, " heights beach/grass/sea=", beach, grass, sea)
	if has_model and beach > 0.2 and beach < 1.2 and sea < 0.0:
		print("[IslandWalk] SELF-CHECK PASSED (Blender pipeline)")
	else:
		push_warning("[IslandWalk] SELF-CHECK issues — check glb / heights")
