extends StaticBody3D

signal picked_up

@export var chipped := false
@export var has_fish := false


func _ready() -> void:
	add_to_group(&"interactable")


func prompt_text(player: Node) -> String:
	if player.get_held_item() != null:
		return ""
	return "[E] Nhặt bát"


func interact(player: Node) -> void:
	if prompt_text(player).is_empty():
		return
	player.hold_item(self)


func pick_up(hold_point: Node3D) -> void:
	_set_collision_enabled(false)
	reparent(hold_point, false)
	transform = Transform3D.IDENTITY
	picked_up.emit()


func put_down(new_parent: Node, spot: Transform3D) -> void:
	reparent(new_parent, false)
	global_transform = spot
	_set_collision_enabled(true)


func _set_collision_enabled(enabled: bool) -> void:
	for child in get_children():
		if child is CollisionShape3D:
			(child as CollisionShape3D).disabled = not enabled
