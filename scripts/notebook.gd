extends Panel

const EMPTY_SEEN := "Chưa có gì."
const TODO_START := "Phục chế xong tấm ảnh rồi ra khỏi nhà."
const TODO_BOWL := "Tìm cái bát sứt có con cá."
const SEEN_BOWL := "Tờ giấy ghi: bát của Út sứt một miếng, đáy có con cá. Có người đã cất nó đi."
const SEEN_PHOTO := "Ảnh đã vá đủ bốn mảnh."
const SEEN_RICE := "Cơm trong bát vơi đi, dù không ai ngồi đó."
const SEEN_LINES := {
	&"bowl_note_read": SEEN_BOWL,
	&"photo_done": SEEN_PHOTO,
	&"rice_sunk": SEEN_RICE,
}
const TODO_LINES := {&"bowl_note_read": TODO_BOWL}

var _todo := PackedStringArray([TODO_START])
var _seen := PackedStringArray()
var _recorded: Array[StringName] = []

@onready var _todo_label: Label = $TodoText
@onready var _seen_label: Label = $SeenText


func _ready() -> void:
	_refresh()


func record(event: StringName) -> void:
	if _recorded.has(event) or not SEEN_LINES.has(event):
		return
	_recorded.append(event)
	_seen.append(SEEN_LINES[event])
	if TODO_LINES.has(event):
		_todo.append(TODO_LINES[event])
	_refresh()


func todo_entries() -> PackedStringArray:
	return _todo.duplicate()


func seen_entries() -> PackedStringArray:
	return _seen.duplicate()


func _refresh() -> void:
	_todo_label.text = "\n".join(_todo)
	_seen_label.text = EMPTY_SEEN if _seen.is_empty() else "\n".join(_seen)
