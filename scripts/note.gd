extends StaticBody3D

@export var note_text := "Tờ giấy thử. Nội dung thật sẽ viết sau."
@export var record_event: StringName = &""


func _ready() -> void:
	add_to_group(&"interactable")


func prompt_text(_player: Node) -> String:
	return "[E] Đọc"


func interact(player: Node) -> void:
	player.show_note(note_text)
	if record_event != &"":
		player.record(record_event)
