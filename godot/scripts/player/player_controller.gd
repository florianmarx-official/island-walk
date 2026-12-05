extends CharacterBody3D
class_name PlayerController

## Heightmap walker: moves on XZ and snaps Y to island height (reliable on mobile).

@export var move_speed: float = 6.0
@export var sprint_multiplier: float = 1.7
@export var eye_height: float = 1.7
@export var pitch_min: float = -0.85
@export var pitch_max: float = 1.0

@export var mouse_sens: float = 0.003
@export var walk_radius: float = 37.5

@onready var camera: Camera3D = $Camera3D

## Stick input: x = strafe, y = forward
var move_vector: Vector2 = Vector2.ZERO
var _yaw: float = 0.0
var _pitch: float = 0.0
var _mouse_look_held: bool = false
var _island: Node = null


func _ready() -> void:
	# Don't fight static mesh collision for ground movement
	collision_layer = 2
	collision_mask = 0 # ignore world collision; edge walls optional via mask later
	floor_snap_length = 0.0
	# Find island builder for height queries
	call_deferred("_find_island")


func _find_island() -> void:
	var main := get_parent()
	if main and main.has_node("Island"):
		_island = main.get_node("Island")


func set_move_vector(v: Vector2) -> void:
	move_vector = v.limit_length(1.0)


func add_look(delta_yaw: float, delta_pitch: float) -> void:
	_yaw -= delta_yaw
	_pitch = clampf(_pitch - delta_pitch, pitch_min, pitch_max)
	rotation.y = _yaw
	if camera:
		camera.rotation.x = _pitch


func get_yaw() -> float:
	return _yaw


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_mouse_look_held = mb.pressed
	elif event is InputEventMouseMotion and _mouse_look_held:
		var mm := event as InputEventMouseMotion
		add_look(mm.relative.x * mouse_sens, mm.relative.y * mouse_sens)


func _keyboard_vector() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	return v.limit_length(1.0)


func _ground_y(x: float, z: float) -> float:
	if _island and _island.has_method("height_at"):
		return float(_island.call("height_at", x, z))
	return 0.0


func _physics_process(delta: float) -> void:
	var key_v := _keyboard_vector()
	var wish2 := key_v if key_v.length() > 0.01 else move_vector

	var speed := move_speed
	if Input.is_physical_key_pressed(KEY_SHIFT):
		speed *= sprint_multiplier

	var basis_yaw := Basis(Vector3.UP, _yaw)
	var forward := -basis_yaw.z
	var right := basis_yaw.x
	var wish := (right * wish2.x + forward * wish2.y)
	if wish.length() > 1.0:
		wish = wish.normalized()

	var pos := global_position
	if wish.length() > 0.001:
		var next := pos + wish * speed * delta
		# Soft island bound
		var flat := Vector2(next.x, next.z)
		if flat.length() > walk_radius:
			flat = flat.normalized() * walk_radius
			next.x = flat.x
			next.z = flat.y
		# Don't walk into deep water
		var gh := _ground_y(next.x, next.z)
		if gh > -0.4:
			pos.x = next.x
			pos.z = next.z

	# Snap to terrain surface every frame
	var ground := _ground_y(pos.x, pos.z)
	if ground < -0.4:
		# push back toward island center
		var back := Vector2(pos.x, pos.z)
		if back.length() > 0.1:
			back = back.normalized() * maxf(back.length() - speed * delta * 2.0, 0.0)
			pos.x = back.x
			pos.z = back.y
		ground = _ground_y(pos.x, pos.z)
	pos.y = ground + eye_height
	global_position = pos
	velocity = wish * speed
