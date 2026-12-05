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
	if minimap:
		minimap.visible = false
	if toast_label:
		toast_label.visible = false
	$Panel.gui_input.connect(_on_panel_gui_input)


func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		toggle_minimap()
		accept_event()


func toggle_minimap() -> void:
	_minimap_open = not _minimap_open
	if minimap:
		minimap.visible = _minimap_open


func update_view(heading: String, distance_text: String, zone: String, time_text: String) -> void:
	if heading_label:
		heading_label.text = heading
	if meta_label:
		meta_label.text = "%s · %s" % [distance_text, zone]
	if time_label:
		time_label.text = time_text


func show_toast(text: String, duration: float = 2.5) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.visible = true
	_toast_left = duration


func _process(delta: float) -> void:
	if _toast_left > 0.0:
		_toast_left -= delta
		if _toast_left <= 0.0 and toast_label:
			toast_label.visible = false


func set_minimap_player_uv(uv: Vector2) -> void:
	if minimap == null or not minimap.has_node("PlayerDot"):
		return
	var dot: Control = minimap.get_node("PlayerDot")
	var pad := 8.0
	var w: float = maxf(minimap.size.x, 1.0)
	var h: float = maxf(minimap.size.y, 1.0)
	dot.position = Vector2(
		pad + uv.x * (w - pad * 2.0) - dot.size.x * 0.5,
		pad + uv.y * (h - pad * 2.0) - dot.size.y * 0.5
	)
