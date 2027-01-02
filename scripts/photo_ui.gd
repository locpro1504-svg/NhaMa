extends CanvasLayer

signal completed

const BOARD_SIZE := Vector2(800.0, 400.0)
const PIECE_SIZE := Vector2(150.0, 150.0)
const SNAP_DISTANCE := 30.0
const TARGETS: Array[Vector2] = [
	Vector2(40.0, 50.0),
	Vector2(190.0, 50.0),
	Vector2(40.0, 200.0),
	Vector2(190.0, 200.0),
]

var _locked: Array[bool] = [false, false, false, false]
var _dragged := -1
var _grab_offset := Vector2.ZERO

@onready var _board: Control = $Board
@onready var _message: Label = $Board/Message
@onready var _pieces: Array[Control] = [
	$Board/Pieces/Piece0,
	$Board/Pieces/Piece1,
	$Board/Pieces/Piece2,
	$Board/Pieces/Piece3,
]


func _ready() -> void:
	set_process_input(visible)


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index != MOUSE_BUTTON_LEFT:
			return
		if button.pressed:
			begin_drag(_to_board(button.position))
		else:
			drag_to(_to_board(button.position))
			end_drag()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		drag_to(_to_board(motion.position))
		get_viewport().set_input_as_handled()


func open() -> void:
	_dragged = -1
	show()
	set_process_input(true)


func close() -> void:
	_dragged = -1
	hide()
	set_process_input(false)


func begin_drag(point: Vector2) -> void:
	end_drag()
	var index := _piece_at(point)
	if index < 0 or _locked[index]:
		return
	_dragged = index
	_grab_offset = point - _pieces[index].position
	_pieces[index].move_to_front()


func drag_to(point: Vector2) -> void:
	if _dragged < 0:
		return
	var wanted := point - _grab_offset
	_pieces[_dragged].position = wanted.clamp(Vector2.ZERO, BOARD_SIZE - PIECE_SIZE)


func end_drag() -> void:
	if _dragged < 0:
		return
	var index := _dragged
	_dragged = -1
	var piece := _pieces[index]
	if piece.position.distance_to(TARGETS[index]) > SNAP_DISTANCE:
		return
	piece.position = TARGETS[index]
	_locked[index] = true
	# Mảnh đã khóa xuống dưới cùng để không che mất mảnh còn kéo được.
	piece.get_parent().move_child(piece, 0)
	_message.visible = is_complete()
	if is_complete():
		completed.emit()


func piece_position(index: int) -> Vector2:
	return _pieces[index].position


func is_locked(index: int) -> bool:
	return _locked[index]


func is_complete() -> bool:
	return not _locked.has(false)


func _to_board(screen_point: Vector2) -> Vector2:
	return _board.get_global_transform_with_canvas().affine_inverse() * screen_point


func _piece_at(point: Vector2) -> int:
	var stack := _board.get_node(^"Pieces").get_children()
	stack.reverse()
	for node in stack:
		var piece := node as Control
		if Rect2(piece.position, PIECE_SIZE).has_point(point):
			return _pieces.find(piece)
	return -1
