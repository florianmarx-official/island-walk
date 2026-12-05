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
