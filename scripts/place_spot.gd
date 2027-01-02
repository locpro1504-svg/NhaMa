extends StaticBody3D

signal item_placed(item: Node3D)
signal item_removed

var _item: Node3D

@onready var _slot: Marker3D = $Slot


func _ready() -> void:
	add_to_group(&"interactable")


func prompt_text(player: Node) -> String:
	if _item != null or player.get_held_item() == null:
		return ""
	return "[E] Đặt bát"


func interact(player: Node) -> void:
	if prompt_text(player).is_empty():
		return
	_item = player.release_item()
	_item.call(&"put_down", get_parent(), _slot.global_transform)
	_item.connect(&"picked_up", _on_item_picked_up, CONNECT_ONE_SHOT)
	item_placed.emit(_item)


func get_item() -> Node3D:
	return _item


func _on_item_picked_up() -> void:
	_item = null
	item_removed.emit()
