extends Node3D

var _item: Node3D
var _home: Node
var _home_transform: Transform3D


func show_item(item: Node3D) -> void:
	_item = item
	_home = item.get_parent()
	_home_transform = item.transform
	item.reparent(self, false)
	# Xoay -90 độ quanh X để đáy (-Y) quay về camera, rồi đưa tâm mesh về đúng điểm xem.
	var turned := Basis(Vector3.RIGHT, -PI / 2.0)
	var mesh := item.get_node("MeshInstance3D") as Node3D
	item.transform = Transform3D(turned, -(turned * mesh.position))


func put_back() -> void:
	if _item == null:
		return
	_item.reparent(_home, false)
	_item.transform = _home_transform
	_item = null


func is_showing() -> bool:
	return _item != null
