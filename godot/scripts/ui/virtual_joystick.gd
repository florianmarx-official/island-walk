extends Control
class_name IslandVirtualJoystick

signal vector_changed(vec: Vector2)

@export var radius: float = 72.0
var _active: bool = false
var _center: Vector2 = Vector2.ZERO
var _value: Vector2 = Vector2.ZERO

@onready var knob: Control = $Knob


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	resized.connect(_recenter)
	call_deferred("_recenter")


func _recenter() -> void:
	_center = size * 0.5
	if knob and not _active:
		knob.position = _center - knob.size * 0.5


func _on_gui_input(event: InputEvent) -> void:
	# Desktop mouse
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_active = true
				_update_from_pos(mb.position)
				accept_event()
			elif _active:
				_active = false
				_set_value(Vector2.ZERO)
				accept_event()
	elif event is InputEventMouseMotion and _active:
		var mm := event as InputEventMouseMotion
		_update_from_pos(mm.position)
		accept_event()

	# Touch / touch-from-mouse emulation
	elif event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_active = true
			_update_from_pos(e.position)
			accept_event()
		elif _active:
			_active = false
			_set_value(Vector2.ZERO)
			accept_event()
	elif event is InputEventScreenDrag and _active:
		var d := event as InputEventScreenDrag
		_update_from_pos(d.position)
		accept_event()


func _update_from_pos(local_pos: Vector2) -> void:
	if _center.length_squared() < 1.0:
		_center = size * 0.5
	var delta := local_pos - _center
	if delta.length() > radius:
		delta = delta.normalized() * radius
	_set_value(delta / radius)
	if knob:
		knob.position = _center + delta - knob.size * 0.5


func _set_value(v: Vector2) -> void:
	_value = v.limit_length(1.0)
	vector_changed.emit(_value)
	if _value == Vector2.ZERO and knob:
		knob.position = _center - knob.size * 0.5


func get_vector() -> Vector2:
	return _value
