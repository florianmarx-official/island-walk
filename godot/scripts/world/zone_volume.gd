extends Area3D
class_name ZoneVolume

@export var zone_id: String = "zone"
@export var zone_display_name: String = "Zone"

signal zone_entered(zone_id: String, display_name: String)
signal zone_exited(zone_id: String)


func _ready() -> void:
	add_to_group("zones")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	collision_layer = 4
	collision_mask = 2


func _on_body_entered(body: Node) -> void:
	if body is PlayerController:
		zone_entered.emit(zone_id, zone_display_name)


func _on_body_exited(body: Node) -> void:
	if body is PlayerController:
		zone_exited.emit(zone_id)
