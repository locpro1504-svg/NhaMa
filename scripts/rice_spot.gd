extends StaticBody3D

const SINK_EVENT := &"rice_sunk"
const WRONG_NOTE := "Đũa tự dựng đứng trong bát."
const SUNK_SCALE := 0.05

@export var tray_path: NodePath = ^"../Tray"
@export var sink_seconds := 3.0

var _served := false
var _tween: Tween

@onready var _tray: Node = get_node(tray_path)
@onready var _rice: Node3D = _tray.get_node(^"Rice")
@onready var _chopsticks: Node3D = _tray.get_node(^"Chopsticks")


func _ready() -> void:
	add_to_group(&"interactable")
	_tray.connect(&"item_placed", _on_item_placed)
	_tray.connect(&"item_removed", _on_item_removed)


func prompt_text(_player: Node) -> String:
	if _served or _tray.call(&"get_item") == null:
		return ""
	return "[E] Xới cơm"


func interact(player: Node) -> void:
	if prompt_text(player).is_empty():
		return
	var bowl: Node3D = _tray.call(&"get_item")
	_served = true
	if bowl.get(&"chipped") and bowl.get(&"has_fish"):
		_serve_rice(player)
	else:
		_chopsticks.show()
		player.show_note(WRONG_NOTE)


func _serve_rice(player: Node) -> void:
	_rice.scale = Vector3.ONE
	_rice.show()
	_tween = create_tween()
	_tween.tween_property(_rice, ^"scale:y", SUNK_SCALE, sink_seconds)
	_tween.tween_callback(_on_sunk.bind(player))


func _on_sunk(player: Node) -> void:
	_rice.hide()
	player.record(SINK_EVENT)


func _on_item_placed(_item: Node3D) -> void:
	_reset()


func _on_item_removed() -> void:
	_reset()


func _reset() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	_served = false
	_rice.hide()
	_rice.scale = Vector3.ONE
	_chopsticks.hide()
