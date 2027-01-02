extends StaticBody3D

var _patcher: Node

@onready var _patch_ui: CanvasLayer = $PatchUI


func _ready() -> void:
	add_to_group(&"interactable")
	_patch_ui.connect(&"completed", _on_patch_completed)


func prompt_text(_player: Node) -> String:
	if _patch_ui.call(&"is_complete"):
		return ""
	return "[E] Vá ảnh"


func interact(player: Node) -> void:
	if prompt_text(player).is_empty():
		return
	_patcher = player
	player.start_patching(_patch_ui)


func _on_patch_completed() -> void:
	if _patcher != null:
		_patcher.call(&"record", &"photo_done")
