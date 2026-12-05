# IslandWalk Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a Godot 4 Android-exportable first-person tropical island walker with touch controls, explorer HUD (expandable minimap), zones, and Imagine-generated look/promo assets — content layers 1→2→3.

**Architecture:** Single Godot 4 project under `godot/`. Pure logic (compass, distance, clock, progress) lives in testable GDScript classes; 3D world + touch UI in scenes. Imagine assets generated offline into `assets/imagine/` and imported as textures/splash/promo.

**Tech Stack:** Godot 4.x (GDScript), Android export templates, Imagine (`image_gen` / `image_to_video`), Git

---

## File map

| Path | Responsibility |
|------|----------------|
| `godot/project.godot` | Project config, main scene, landscape, input map |
| `godot/scripts/game/compass.gd` | Yaw → degrees + cardinal |
| `godot/scripts/game/distance_tracker.gd` | Session meters from position deltas |
| `godot/scripts/game/island_clock.gd` | Simulated day time string |
| `godot/scripts/game/progress_store.gd` | Discoveries `user://progress.cfg` |
| `godot/scripts/player/player_controller.gd` | FP move/look, CharacterBody3D |
| `godot/scripts/world/zone_volume.gd` | Area3D zone name emit |
| `godot/scripts/world/poi_marker.gd` | Viewpoint/POI one-shot discover |
| `godot/scripts/ui/virtual_joystick.gd` | Left stick vector |
| `godot/scripts/ui/hud.gd` | Explorer panel + minimap toggle |
| `godot/scripts/ui/look_touch.gd` | Right-half look deltas |
| `godot/scenes/main.tscn` | World + player + UI root |
| `godot/scenes/player/player.tscn` | CharacterBody3D + Camera3D |
| `godot/scenes/ui/game_ui.tscn` | Joystick + look + HUD |
| `godot/scenes/world/island.tscn` | Terrain/ocean/zones/POIs |
| `godot/tests/run_tests.gd` | Headless unit test runner |
| `godot/tests/test_compass.gd` | Compass tests |
| `godot/tests/test_distance_tracker.gd` | Distance tests |
| `godot/tests/test_island_clock.gd` | Clock tests |
| `godot/tests/test_progress_store.gd` | Progress tests |
| `assets/imagine/` | Key art, sky/ref stills, promo clips |
| `README.md` | Build, run, Android export |

---

### Task 1: Scaffold Godot project + README stub

**Files:**
- Create: `godot/project.godot`
- Create: `godot/icon.svg` (minimal placeholder)
- Create: `README.md`
- Create: `godot/.gdignore` only if needed (none)

- [ ] **Step 1: Verify Godot 4 is available**

Run (PowerShell):

```powershell
$godot = @(
  "godot",
  "Godot_v4*",
  "$env:LOCALAPPDATA\Godot\*",
  "C:\Program Files\Godot\*"
)
Get-Command godot -ErrorAction SilentlyContinue
Get-ChildItem "C:\Program Files","C:\Godot","$env:LOCALAPPDATA\Programs" -Filter "Godot*.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 5 FullName
```

Expected: A Godot 4.x executable path. If missing, install Godot 4.3+ standard (not .NET required) from https://godotengine.org and note the path as `$GODOT` for later steps.

- [ ] **Step 2: Create `godot/project.godot`**

```ini
; Engine configuration file.
config_version=5

[application]

config/name="IslandWalk"
run/main_scene="res://scenes/main.tscn"
config/features=PackedStringArray("4.3", "Mobile")
config/icon="res://icon.svg"

[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
window/handheld/orientation=0

[input_devices]

pointing/emulate_touch_from_mouse=true

[rendering]

renderer/rendering_method="mobile"
textures/vram_compression/import_etc2_astc=true

[layer_names]

3d_physics/layer_1="world"
3d_physics/layer_2="player"
3d_physics/layer_3="zones"
3d_physics/layer_4="pois"
```

Note: `window/handheld/orientation=0` is landscape in Godot 4; if editor shows portrait, set to `landscape` string form in Project Settings → Display → Window → Handheld → Orientation = Landscape.

- [ ] **Step 3: Create minimal `godot/icon.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128">
  <rect width="128" height="128" rx="24" fill="#1a7a6d"/>
  <circle cx="88" cy="40" r="18" fill="#ffe566"/>
  <ellipse cx="64" cy="88" rx="48" ry="22" fill="#3cb371"/>
</svg>
```

- [ ] **Step 4: Create root `README.md`**

```markdown
# IslandWalk

First-person tropical island explorer for Android (Godot 4).

## Requirements

- Godot 4.3+ (Standard)
- Android export templates (for device builds)
- Optional: Android SDK / device with USB debugging

## Run (desktop)

Open `godot/` in Godot, press F5. Touch is emulated from mouse.

## Tests

```powershell
# Replace GODOT with your godot.exe path
& $GODOT --path godot --headless -s res://tests/run_tests.gd
```

## Android

Project → Export → Android. Landscape only. See design spec:
`docs/superpowers/specs/2026-07-24-islandwalk-design.md`
```

- [ ] **Step 5: Create placeholder main scene path dirs**

```powershell
$root = "C:\Users\flori\AndroidStudioProjects\IslandWalk"
@(
  "godot/scenes/player",
  "godot/scenes/ui",
  "godot/scenes/world",
  "godot/scripts/game",
  "godot/scripts/player",
  "godot/scripts/world",
  "godot/scripts/ui",
  "godot/tests",
  "assets/imagine"
) | ForEach-Object { New-Item -ItemType Directory -Force -Path (Join-Path $root $_) | Out-Null }
```

- [ ] **Step 6: Commit**

```powershell
cd C:\Users\flori\AndroidStudioProjects\IslandWalk
git add godot/project.godot godot/icon.svg README.md
git commit -m "chore: scaffold Godot 4 IslandWalk project"
```

---

### Task 2: Compass pure logic (TDD)

**Files:**
- Create: `godot/scripts/game/compass.gd`
- Create: `godot/tests/test_compass.gd`
- Create: `godot/tests/run_tests.gd`

- [ ] **Step 1: Write failing compass tests**

Create `godot/tests/test_compass.gd`:

```gdscript
extends RefCounted
class_name TestCompass

func run() -> Array:
	var failures: Array = []
	var c = load("res://scripts/game/compass.gd").new()

	# yaw 0 looks -Z in Godot; define heading: 0° = North = -Z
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
	# wrap negative
	var d = c.degrees_from_yaw(-PI / 2.0)
	if d != 270:
		failures.append("yaw -90° expected 270 got %s" % d)
	return failures
```

- [ ] **Step 2: Write test runner (loads tests, exits with code)**

Create `godot/tests/run_tests.gd`:

```gdscript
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
			# Skip not-yet-added suites until their tasks land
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
```

- [ ] **Step 3: Run tests — expect fail (missing compass or class)**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: error loading `compass.gd` or failures / non-zero (or skip if suite fails to load — ensure runner prints failure). If Godot prints "Can't open" for compass, that is the expected fail before implementation.

- [ ] **Step 4: Implement `godot/scripts/game/compass.gd`**

```gdscript
extends RefCounted
class_name Compass

## Godot camera yaw: 0 looks along -Z (North). Positive yaw turns toward +X (East).

func degrees_from_yaw(yaw_rad: float) -> int:
	var deg := rad_to_deg(yaw_rad)
	# Normalize to [0, 360)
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
```

- [ ] **Step 5: Re-run tests**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: `ALL TESTS PASSED` (other suites skipped until created) or only compass suite run with pass. Adjust runner if empty suites cause issues — only load existing files (already does).

- [ ] **Step 6: Commit**

```powershell
git add godot/scripts/game/compass.gd godot/tests/test_compass.gd godot/tests/run_tests.gd
git commit -m "feat: add compass heading helpers with headless tests"
```

---

### Task 3: Distance tracker + island clock (TDD)

**Files:**
- Create: `godot/scripts/game/distance_tracker.gd`
- Create: `godot/scripts/game/island_clock.gd`
- Create: `godot/tests/test_distance_tracker.gd`
- Create: `godot/tests/test_island_clock.gd`

- [ ] **Step 1: Write distance tests**

```gdscript
extends RefCounted
class_name TestDistanceTracker

func run() -> Array:
	var failures: Array = []
	var t = load("res://scripts/game/distance_tracker.gd").new()
	t.reset()
	if t.meters != 0.0:
		failures.append("reset not zero")
	t.integrate(Vector3.ZERO, Vector3(3, 0, 4)) # 5m horizontal
	if abs(t.meters - 5.0) > 0.01:
		failures.append("expected 5m got %s" % t.meters)
	# vertical-only move should not count
	t.integrate(Vector3(3, 0, 4), Vector3(3, 10, 4))
	if abs(t.meters - 5.0) > 0.01:
		failures.append("vertical should not add distance")
	# tiny jitter below threshold ignored
	t.integrate(Vector3(3, 0, 4), Vector3(3.001, 0, 4))
	if abs(t.meters - 5.0) > 0.01:
		failures.append("jitter should be ignored")
	return failures
```

- [ ] **Step 2: Write clock tests**

```gdscript
extends RefCounted
class_name TestIslandClock

func run() -> Array:
	var failures: Array = []
	var c = load("res://scripts/game/island_clock.gd").new()
	c.setup(6 * 3600.0, 60.0) # start 06:00, 60x realtime
	if c.format_time() != "06:00":
		failures.append("start time %s" % c.format_time())
	c.advance(60.0) # 60 real seconds * 60 = 3600 sim seconds → 07:00
	if c.format_time() != "07:00":
		failures.append("after 1 real min expected 07:00 got %s" % c.format_time())
	return failures
```

- [ ] **Step 3: Run tests — expect fail**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: failures / load errors for missing scripts.

- [ ] **Step 4: Implement distance tracker**

```gdscript
extends RefCounted
class_name DistanceTracker

var meters: float = 0.0
const MIN_STEP := 0.02 # ignore sub-2cm noise

func reset() -> void:
	meters = 0.0

func integrate(from_pos: Vector3, to_pos: Vector3) -> void:
	var a := Vector2(from_pos.x, from_pos.z)
	var b := Vector2(to_pos.x, to_pos.z)
	var d := a.distance_to(b)
	if d >= MIN_STEP:
		meters += d

func format_meters() -> String:
	if meters < 1000.0:
		return "%.1f m" % meters
	return "%.2f km" % (meters / 1000.0)
```

- [ ] **Step 5: Implement island clock**

```gdscript
extends RefCounted
class_name IslandClock

var _sim_seconds: float = 0.0
var _time_scale: float = 60.0 # 1 real second = 60 sim seconds

func setup(start_sim_seconds: float, time_scale: float) -> void:
	_sim_seconds = start_sim_seconds
	_time_scale = time_scale

func advance(delta_real: float) -> void:
	_sim_seconds = fposmod(_sim_seconds + delta_real * _time_scale, 86400.0)

func format_time() -> String:
	var total := int(floor(_sim_seconds)) % 86400
	var h := total / 3600
	var m := (total % 3600) / 60
	return "%02d:%02d" % [h, m]
```

- [ ] **Step 6: Run tests — expect pass**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: `ALL TESTS PASSED`

- [ ] **Step 7: Commit**

```powershell
git add godot/scripts/game/distance_tracker.gd godot/scripts/game/island_clock.gd godot/tests/test_distance_tracker.gd godot/tests/test_island_clock.gd
git commit -m "feat: session distance tracker and island clock"
```

---

### Task 4: Progress store (TDD)

**Files:**
- Create: `godot/scripts/game/progress_store.gd`
- Create: `godot/tests/test_progress_store.gd`

- [ ] **Step 1: Write progress tests**

```gdscript
extends RefCounted
class_name TestProgressStore

func run() -> Array:
	var failures: Array = []
	var path := "user://test_progress_islandwalk.cfg"
	# clean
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
	# corrupt file recovery
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("NOT_A_VALID_CFG{{{")
	f.close()
	var p3 = load("res://scripts/game/progress_store.gd").new()
	p3.configure(path)
	p3.load_from_disk() # must not crash
	if p3.is_discovered("vp_cliff"):
		failures.append("corrupt should yield empty defaults")
	DirAccess.remove_absolute(path)
	return failures
```

- [ ] **Step 2: Run — expect fail**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

- [ ] **Step 3: Implement progress store**

```gdscript
extends RefCounted
class_name ProgressStore

var _path: String = "user://progress.cfg"
var _discovered: Dictionary = {} # id -> true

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
```

- [ ] **Step 4: Run — expect pass**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: `ALL TESTS PASSED`

- [ ] **Step 5: Commit**

```powershell
git add godot/scripts/game/progress_store.gd godot/tests/test_progress_store.gd
git commit -m "feat: discovery progress store with corrupt-file recovery"
```

---

### Task 5: Player controller scene (first person)

**Files:**
- Create: `godot/scripts/player/player_controller.gd`
- Create: `godot/scenes/player/player.tscn` (via editor or text)

- [ ] **Step 1: Implement player script**

```gdscript
extends CharacterBody3D
class_name PlayerController

@export var move_speed: float = 4.5
@export var gravity: float = 20.0
@export var mouse_sens: float = 0.003
@export var pitch_min: float = -1.2
@export var pitch_max: float = 1.2

@onready var camera: Camera3D = $Camera3D

var move_vector: Vector2 = Vector2.ZERO # from joystick, x=strafe, y=forward
var _yaw: float = 0.0
var _pitch: float = 0.0

func _ready() -> void:
	floor_snap_length = 0.2

func set_move_vector(v: Vector2) -> void:
	move_vector = v.limit_length(1.0)

func add_look(delta_yaw: float, delta_pitch: float) -> void:
	_yaw -= delta_yaw
	_pitch = clampf(_pitch - delta_pitch, pitch_min, pitch_max)
	rotation.y = _yaw
	camera.rotation.x = _pitch

func get_yaw() -> float:
	return _yaw

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var basis_yaw := Basis(Vector3.UP, _yaw)
	var forward := -basis_yaw.z
	var right := basis_yaw.x
	var wish := (right * move_vector.x + forward * move_vector.y)
	if wish.length() > 1.0:
		wish = wish.normalized()
	velocity.x = wish.x * move_speed
	velocity.z = wish.z * move_speed
	move_and_slide()
```

- [ ] **Step 2: Create `player.tscn` as text**

```
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scripts/player/player_controller.gd" id="1"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_1"]
radius = 0.35
height = 1.6

[node name="Player" type="CharacterBody3D"]
collision_layer = 2
collision_mask = 1
script = ExtResource("1")

[node name="CollisionShape3D" type="CollisionShape3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.9, 0)
shape = SubResource("CapsuleShape3D_1")

[node name="Camera3D" type="Camera3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.6, 0)
current = true
fov = 75.0
```

- [ ] **Step 3: Manual check in editor**

Open project in Godot. Instance player on a temporary StaticBody3D plane; verify no parse errors. Full move test after Task 6.

- [ ] **Step 4: Commit**

```powershell
git add godot/scripts/player/player_controller.gd godot/scenes/player/player.tscn
git commit -m "feat: first-person player controller scene"
```

---

### Task 6: Touch UI — joystick + look + HUD

**Files:**
- Create: `godot/scripts/ui/virtual_joystick.gd`
- Create: `godot/scripts/ui/look_touch.gd`
- Create: `godot/scripts/ui/hud.gd`
- Create: `godot/scenes/ui/game_ui.tscn`

- [ ] **Step 1: Virtual joystick script**

```gdscript
extends Control
class_name VirtualJoystick

signal vector_changed(vec: Vector2)

@export var radius: float = 64.0
var _touch_index: int = -1
var _center: Vector2
var _value: Vector2 = Vector2.ZERO

@onready var knob: Control = $Knob

func _ready() -> void:
	_center = size * 0.5
	gui_input.connect(_on_gui_input)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed and _touch_index == -1:
			_touch_index = e.index
			_update_from_pos(e.position)
		elif not e.pressed and e.index == _touch_index:
			_touch_index = -1
			_set_value(Vector2.ZERO)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _touch_index:
			_update_from_pos(d.position)

func _update_from_pos(local_pos: Vector2) -> void:
	var delta := local_pos - _center
	if delta.length() > radius:
		delta = delta.normalized() * radius
	_set_value(delta / radius)
	if knob:
		knob.position = _center + delta - knob.size * 0.5

func _set_value(v: Vector2) -> void:
	_value = v
	vector_changed.emit(_value)
	if _value == Vector2.ZERO and knob:
		knob.position = _center - knob.size * 0.5

func get_vector() -> Vector2:
	return _value
```

- [ ] **Step 2: Look touch script**

```gdscript
extends Control
class_name LookTouch

signal look_delta(yaw: float, pitch: float)

@export var sensitivity: float = 0.005
var _touch_index: int = -1

func _ready() -> void:
	gui_input.connect(_on_gui_input)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed and _touch_index == -1:
			_touch_index = e.index
		elif not e.pressed and e.index == _touch_index:
			_touch_index = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _touch_index:
			look_delta.emit(d.relative.x * sensitivity, d.relative.y * sensitivity)
```

- [ ] **Step 3: HUD script**

```gdscript
extends Control
class_name ExplorerHUD

@onready var heading_label: Label = $Panel/VBox/Heading
@onready var meta_label: Label = $Panel/VBox/Meta
@onready var time_label: Label = $Panel/VBox/Time
@onready var minimap: Control = $Panel/VBox/Minimap
@onready var toast_label: Label = $Toast

var _minimap_open: bool = false
var _toast_left: float = 0.0

func _ready() -> void:
	minimap.visible = false
	toast_label.visible = false
	$Panel.gui_input.connect(_on_panel_gui_input)

func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		toggle_minimap()
		accept_event()

func toggle_minimap() -> void:
	_minimap_open = not _minimap_open
	minimap.visible = _minimap_open

func update_view(heading: String, distance_text: String, zone: String, time_text: String) -> void:
	heading_label.text = heading
	meta_label.text = "%s · %s" % [distance_text, zone]
	time_label.text = time_text

func show_toast(text: String, duration: float = 2.5) -> void:
	toast_label.text = text
	toast_label.visible = true
	_toast_left = duration

func _process(delta: float) -> void:
	if _toast_left > 0.0:
		_toast_left -= delta
		if _toast_left <= 0.0:
			toast_label.visible = false

func set_minimap_player_uv(uv: Vector2) -> void:
	# uv 0..1 over island bounds; child PlayerDot anchors
	if minimap.has_node("PlayerDot"):
		var dot: Control = minimap.get_node("PlayerDot")
		var pad := 8.0
		dot.position = Vector2(
			pad + uv.x * (minimap.size.x - pad * 2.0) - dot.size.x * 0.5,
			pad + uv.y * (minimap.size.y - pad * 2.0) - dot.size.y * 0.5
		)
```

- [ ] **Step 4: Build `game_ui.tscn`**

Structure (create in editor or as text scene):

```
GameUI (CanvasLayer)
  Root (Control) anchors full rect
    Joystick (Control) bottom-left ~140x140 — script virtual_joystick.gd
      Base (Panel)
      Knob (Panel) small
    LookArea (Control) anchors right 55% width, full height — script look_touch.gd
      mouse_filter STOP but Joystick and HUD must be higher in tree / separate
    HUD (Control) bottom-right — script hud.gd
      Panel (PanelContainer)
        VBox
          Heading (Label)
          Meta (Label)
          Time (Label)
          Minimap (Control) min size 120x90
            MapBg (ColorRect or TextureRect)
            PlayerDot (ColorRect 8x8)
      Toast (Label) top-center of HUD area
```

**Hit-test order:** Place HUD and Joystick *after* LookArea in tree (drawn on top) so they receive touches first. LookArea should not cover bottom-left joystick rect — set LookArea anchor left = 0.45 so left side is free for joystick.

- [ ] **Step 5: Commit**

```powershell
git add godot/scripts/ui godot/scenes/ui
git commit -m "feat: touch joystick, look zone, and explorer HUD"
```

---

### Task 7: Island world (layer 1 landscape)

**Files:**
- Create: `godot/scripts/world/zone_volume.gd`
- Create: `godot/scenes/world/island.tscn`
- Create: `godot/scripts/world/island_bounds.gd` (optional helper for minimap UV)

- [ ] **Step 1: Zone volume script**

```gdscript
extends Area3D
class_name ZoneVolume

@export var zone_id: String = "zone"
@export var zone_display_name: String = "Zone"

signal zone_entered(zone_id: String, display_name: String)
signal zone_exited(zone_id: String)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	collision_layer = 4
	collision_mask = 2 # player

func _on_body_entered(body: Node) -> void:
	if body is PlayerController:
		zone_entered.emit(zone_id, zone_display_name)

func _on_body_exited(body: Node) -> void:
	if body is PlayerController:
		zone_exited.emit(zone_id)
```

- [ ] **Step 2: Build island scene content**

In Godot editor (preferred for meshes) **or** construct a playable blockout:

1. `StaticBody3D` ground: large `BoxMesh` or plane 80×80, collision.
2. Material: sand-colored `StandardMaterial3D` (albedo ~ `#C2B280`), roughness 0.9.
3. Simple hills: extra boxes or CSGMesh for blockout; replace with heightmap later if time.
4. Ocean: `MeshInstance3D` plane y=-0.2, scale large, blue transparent material; `StaticBody` barriers at island edge.
5. `WorldEnvironment`: sky (ProceduralSky), ambient, tonemap ACES, light fog.
6. `DirectionalLight3D`: warm sun, shadows on if perf allows.
7. Five `ZoneVolume` areas with display names: Nordstrand, Südlagune, Palmenhain, Felsgrat, Innenland-Dschungel.
8. Sparse `MultiMeshInstance3D` or duplicated capsule/tree proxies for palms (green capsules) — polish with Imagine textures in Task 10.
9. Export island AABB center/size on a node `IslandMeta` for minimap:

```gdscript
extends Node3D
class_name IslandMeta
@export var world_min: Vector2 = Vector2(-40, -40) # x,z
@export var world_max: Vector2 = Vector2(40, 40)

func world_to_uv(pos: Vector3) -> Vector2:
	var u := inverse_lerp(world_min.x, world_max.x, pos.x)
	var v := inverse_lerp(world_min.y, world_max.y, pos.z)
	return Vector2(clampf(u, 0.0, 1.0), clampf(v, 0.0, 1.0))
```

- [ ] **Step 3: Edge safety**

Add invisible `StaticBody3D` walls or kill-volume reset: if `player.global_position.y < -5`, teleport to spawn.

- [ ] **Step 4: Commit**

```powershell
git add godot/scenes/world godot/scripts/world
git commit -m "feat: tropical island blockout with zones and ocean"
```

---

### Task 8: Main scene wiring + game loop

**Files:**
- Create: `godot/scenes/main.tscn`
- Create: `godot/scripts/main.gd`

- [ ] **Step 1: Main script**

```gdscript
extends Node3D

@onready var player: PlayerController = $Player
@onready var island_meta: IslandMeta = $Island/IslandMeta
@onready var hud: ExplorerHUD = $GameUI/Root/HUD
@onready var joystick: VirtualJoystick = $GameUI/Root/Joystick
@onready var look_area: LookTouch = $GameUI/Root/LookArea

var _distance := DistanceTracker.new()
var _clock := IslandClock.new()
var _compass := Compass.new()
var _progress := ProgressStore.new()
var _zone_name: String = "Strand"
var _last_pos: Vector3

func _ready() -> void:
	_clock.setup(8.0 * 3600.0, 48.0) # 08:00 start, 48x
	_progress.configure("user://progress.cfg")
	_progress.load_from_disk()
	_last_pos = player.global_position
	_distance.reset()
	joystick.vector_changed.connect(_on_move)
	look_area.look_delta.connect(_on_look)
	for z in get_tree().get_nodes_in_group("zones"):
		(z as ZoneVolume).zone_entered.connect(_on_zone_entered)
	for p in get_tree().get_nodes_in_group("pois"):
		(p as PoiMarker).discovered.connect(_on_poi_discovered)

func _on_move(v: Vector2) -> void:
	# Joystick: y up is forward → player expects y forward
	player.set_move_vector(Vector2(v.x, -v.y))

func _on_look(yaw: float, pitch: float) -> void:
	player.add_look(yaw, pitch)

func _on_zone_entered(_id: String, display_name: String) -> void:
	_zone_name = display_name

func _on_poi_discovered(id: String, display_name: String) -> void:
	if _progress.discover(id):
		hud.show_toast("Entdeckt: %s" % display_name)

func _physics_process(delta: float) -> void:
	var pos := player.global_position
	_distance.integrate(_last_pos, pos)
	_last_pos = pos
	_clock.advance(delta)
	var heading := _compass.format_heading(player.get_yaw())
	hud.update_view(heading, _distance.format_meters(), _zone_name, _clock.format_time())
	hud.set_minimap_player_uv(island_meta.world_to_uv(pos))
```

- [ ] **Step 2: Assemble main.tscn**

- Root `Node3D` + `main.gd`
- Instance `island.tscn` as `Island`
- Instance `player.tscn` at spawn (beach)
- Instance `game_ui.tscn` as `GameUI` (CanvasLayer)

Ensure `project.godot` `run/main_scene` points to `res://scenes/main.tscn`.

- [ ] **Step 3: Playtest checklist (desktop)**

1. F5 runs landscape-ish window.  
2. Left stick (mouse drag on joystick) moves.  
3. Drag on right half looks.  
4. HUD bottom-right updates compass/distance/time.  
5. Tap HUD toggles minimap.  
6. Walking into zones changes zone name.  
7. No crash at edges.

- [ ] **Step 4: Run unit tests again**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: `ALL TESTS PASSED`

- [ ] **Step 5: Commit**

```powershell
git add godot/scenes/main.tscn godot/scripts/main.gd godot/scenes godot/scripts
git commit -m "feat: wire main loop, HUD, zones, and player input"
```

---

### Task 9: Viewpoints + POIs (layers 2–3)

**Files:**
- Create: `godot/scripts/world/poi_marker.gd`
- Modify: `godot/scenes/world/island.tscn` (add markers)

- [ ] **Step 1: POI marker script**

```gdscript
extends Area3D
class_name PoiMarker

enum Kind { VIEWPOINT, TRACE }

@export var poi_id: String = "poi_1"
@export var display_name: String = "Ort"
@export var kind: Kind = Kind.TRACE

signal discovered(id: String, display_name: String)

func _ready() -> void:
	add_to_group("pois")
	body_entered.connect(_on_body_entered)
	monitoring = true
	collision_layer = 8
	collision_mask = 2

func _on_body_entered(body: Node) -> void:
	if body is PlayerController:
		discovered.emit(poi_id, display_name)
```

- [ ] **Step 2: Place content**

- **3–5 VIEWPOINT** markers at scenic spots (cliff, lagoon edge, jungle clearing, rock arch, hill).  
- **8–15 TRACE** markers (shells as small meshes, path markers).  
- Distinct `poi_id` strings: `vp_cliff`, `vp_lagoon`, `trace_shell_01`, …

- [ ] **Step 3: Playtest discovery**

Walk into a viewpoint → toast once. Re-enter → no second toast. Restart app → already discovered stays silent (progress file).

- [ ] **Step 4: Commit**

```powershell
git add godot/scripts/world/poi_marker.gd godot/scenes/world
git commit -m "feat: viewpoints and collectible POI traces"
```

---

### Task 10: Imagine look assets + integration

**Files:**
- Create: `assets/imagine/` outputs (png/mp4)
- Copy selected textures into `godot/assets/textures/`
- Optional splash in `godot/assets/ui/key_art.png`

- [ ] **Step 1: Generate island key art (Imagine `image_gen`)**

Prompt (use as written):

> Hyperrealistic cinematic CGI tropical island at golden hour, turquoise lagoon, white sand beach, palm trees, lush interior jungle, rocky lookout cliff, volumetric light rays, photoreal materials, wide establishing shot from shoreline, 3D rendered, Unreal Engine quality lighting.

Aspect: `16:9`. Save path reported by tool under session images; copy to:

`assets/imagine/key_art_island.png`

- [ ] **Step 2: Generate sand / foliage / sky references**

Three `image_gen` calls (seamless-friendly where possible):

1. Sand albedo close-up, seamless tileable, photoreal.  
2. Palm leaf / tropical foliage detail, photoreal.  
3. HDRI-like tropical sky panorama reference, clear horizon.

Copy to `assets/imagine/ref_sand.png`, `ref_foliage.png`, `ref_sky.png`.

- [ ] **Step 3: Promo walk still + video**

From key art or a first-person shoreline still (`image_gen` FP beach path):

> First-person view standing on white sand tropical beach, path into palm grove, turquoise water left, hyperrealistic CGI, no UI, no hands.

Then `image_to_video` 6s gentle camera push-in. Save under `assets/imagine/promo_walk.mp4`.

- [ ] **Step 4: Import into Godot**

- Apply sand texture to ground material albedo.  
- Sky: use ProceduralSky tuned to match ref, or panorama if converted.  
- Set splash/key art optional `Control` texture on boot 1.5s then hide (optional node in main).

- [ ] **Step 5: Commit assets + material tweaks**

```powershell
git add assets/imagine godot/assets godot/scenes
git commit -m "art: Imagine key art, material refs, promo clip; apply sand/sky look"
```

---

### Task 11: Android export readiness

**Files:**
- Create: `godot/export_presets.cfg` (via editor Export dialog)
- Modify: `README.md` with concrete steps
- Modify: `godot/project.godot` orientation landscape confirmed

- [ ] **Step 1: Install Android export templates** matching Godot version (Editor → Manage Export Templates).

- [ ] **Step 2: Create Android export preset**

- Package: `com.islandwalk.app`  
- Unique name: IslandWalk  
- Architectures: arm64-v8a  
- Min SDK per Godot default  
- **Orientation: Landscape**  
- Permissions: none special required for v1  

- [ ] **Step 3: Export debug APK**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --export-debug "Android" "C:\Users\flori\AndroidStudioProjects\IslandWalk\export\IslandWalk-debug.apk"
```

Expected: APK created (may need keystore/sdk one-time setup). If export fails, document exact error in README troubleshooting; project must still run on desktop.

- [ ] **Step 4: Device smoke (if device available)**

Install APK, verify joystick, look, HUD, 30+ fps on beach view.

- [ ] **Step 5: Update README with export paths and troubleshooting**

- [ ] **Step 6: Commit**

```powershell
git add godot/export_presets.cfg README.md
git commit -m "build: Android export preset and docs"
```

Do not commit large keystores or local SDK paths with secrets.

---

### Task 12: Final verification pass

- [ ] **Step 1: Run unit tests**

```powershell
& $GODOT --path "C:\Users\flori\AndroidStudioProjects\IslandWalk\godot" --headless -s res://tests/run_tests.gd
```

Expected: `ALL TESTS PASSED`

- [ ] **Step 2: Spec acceptance checklist**

Walk through design §10:

1. Landscape controls + HUD not stealing look incorrectly  
2. Compass / distance / zones  
3. Minimap toggle + player dot  
4. POI one-shot  
5. Android or desktop performance note  
6. Imagine assets present under `assets/imagine/`

- [ ] **Step 3: Tag commit**

```powershell
git add -A
git status
git commit -m "chore: IslandWalk layer-1–3 verification pass"
```

---

## Spec coverage (self-review)

| Spec requirement | Task |
|------------------|------|
| FP tropical walk | 5, 7, 8 |
| Mobile cinematic look + Imagine | 7, 10 |
| Joystick + look, landscape | 6, 11 |
| HUD compass/distance/zone/time | 2, 3, 6, 8 |
| Expandable minimap | 6, 8 |
| Zones | 7, 8 |
| Viewpoints + POIs | 9 |
| Progress persistence | 4, 9 |
| Edge/water safety | 7 |
| Corrupt progress recovery | 4 |
| Android export | 11 |
| Tests | 2–4, 12 |
| Deferred 3rd person / survival / biomes | not in plan (correct) |

## Type/name consistency

- `Compass.degrees_from_yaw` / `format_heading`
- `DistanceTracker.integrate` / `format_meters` / `meters`
- `IslandClock.setup` / `advance` / `format_time`
- `ProgressStore.configure` / `discover` / `is_discovered`
- `PlayerController.set_move_vector` / `add_look` / `get_yaw`
- `ExplorerHUD.update_view` / `toggle_minimap` / `show_toast` / `set_minimap_player_uv`
- Groups: `zones`, `pois`

## Notes for implementers

- Prefer creating complex `.tscn` in Godot Editor when text scenes fight transforms; scripts and pure logic stay as specified.
- `$GODOT` must be the full path to `Godot_v4.x.exe` on Windows if not on PATH.
- Do not add survival UI, third-person, or extra biomes in this plan.
- YAGNI: blockout island is acceptable if materials + lighting + Imagine textures read hyperreal enough for mobile.
