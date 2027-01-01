extends StaticBody3D

const OPEN_DEGREES := 100.0

var _open := false

@onready var _lid: Node3D = $Lid
@onready var _lid_collision: CollisionShape3D = $LidCollision


func _ready() -> void:
	add_to_group(&"interactable")


func prompt_text(_player: Node) -> String:
	if _open:
		return ""
	return "[E] Mở rương"


func interact(_player: Node) -> void:
	if _open:
		return
	_open = true
	_lid.rotation.x = deg_to_rad(-OPEN_DEGREES)
	_lid_collision.disabled = true


func is_open() -> bool:
	return _open
