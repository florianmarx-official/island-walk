extends Control
class_name LookTouch

signal look_delta(yaw: float, pitch: float)

@export var sensitivity: float = 0.004
var _dragging: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		look_delta.emit(mm.relative.x * sensitivity, mm.relative.y * sensitivity)
		accept_event()
	elif event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		_dragging = e.pressed
		accept_event()
	elif event is InputEventScreenDrag and _dragging:
		var d := event as InputEventScreenDrag
		look_delta.emit(d.relative.x * sensitivity, d.relative.y * sensitivity)
		accept_event()
