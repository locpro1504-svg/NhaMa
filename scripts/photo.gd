extends StaticBody3D

@onready var _patch_ui: CanvasLayer = $PatchUI


func _ready() -> void:
	add_to_group(&"interactable")


func prompt_text(_player: Node) -> String:
	if _patch_ui.call(&"is_complete"):
		return ""
	return "[E] Vá ảnh"


func interact(player: Node) -> void:
	if prompt_text(player).is_empty():
		return
	player.start_patching(_patch_ui)
