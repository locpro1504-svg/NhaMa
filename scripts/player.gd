extends CharacterBody3D

@export var walk_speed := 3.0
@export var sprint_speed := 5.0
@export var mouse_sensitivity := 0.002
@export var pitch_limit_degrees := 89.0

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _held_item: Node3D
var _reading := false
var _patch_ui: CanvasLayer

@onready var _head: Node3D = $Head
@onready var _ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var _hold_point: Node3D = $Head/Camera3D/HoldPoint
@onready var _prompt: Label = $HUD/Prompt
@onready var _note_panel: Panel = $HUD/NotePanel
@onready var _note_label: Label = $HUD/NotePanel/NoteText


func _ready() -> void:
	_ray.add_exception(self)
	if DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if _reading or is_patching():
		if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"interact"):
			if _reading:
				close_note()
			else:
				stop_patching()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"interact"):
		try_interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var motion := event as InputEventMouseMotion
			apply_mouse_look(motion.screen_relative)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input := Vector2.ZERO
	if not _reading and not is_patching():
		input = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	var speed := sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
	_update_prompt()


func apply_mouse_look(relative: Vector2) -> void:
	if _reading or is_patching():
		return
	rotate_y(-relative.x * mouse_sensitivity)
	var limit := deg_to_rad(pitch_limit_degrees)
	var pitch := _head.rotation.x - relative.y * mouse_sensitivity
	_head.rotation.x = clampf(pitch, -limit, limit)


func interact_target() -> Node:
	_ray.force_raycast_update()
	var collider := _ray.get_collider() as Node
	if collider == null or not collider.is_in_group(&"interactable"):
		return null
	var text: String = collider.call(&"prompt_text", self)
	if text.is_empty():
		return null
	return collider


func try_interact() -> void:
	if _reading:
		close_note()
		return
	if is_patching():
		stop_patching()
		return
	var target := interact_target()
	if target != null:
		target.call(&"interact", self)
	_update_prompt()


func get_held_item() -> Node3D:
	return _held_item


func hold_item(item: Node3D) -> void:
	if _held_item != null:
		return
	_held_item = item
	item.call(&"pick_up", _hold_point)


func release_item() -> Node3D:
	var item := _held_item
	_held_item = null
	return item


func is_reading() -> bool:
	return _reading


func show_note(text: String) -> void:
	if is_patching():
		return
	_reading = true
	velocity.x = 0.0
	velocity.z = 0.0
	_note_label.text = text
	_note_panel.show()
	_update_prompt()


func close_note() -> void:
	_reading = false
	_note_panel.hide()
	_update_prompt()


func is_patching() -> bool:
	return _patch_ui != null


func start_patching(ui: CanvasLayer) -> void:
	if ui == null or _reading or is_patching():
		return
	_patch_ui = ui
	velocity.x = 0.0
	velocity.z = 0.0
	ui.call(&"open")
	if DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_update_prompt()


func stop_patching() -> void:
	if not is_patching():
		return
	var ui := _patch_ui
	_patch_ui = null
	ui.call(&"close")
	if DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_prompt()


func _update_prompt() -> void:
	var target: Node = null
	if not _reading and not is_patching():
		target = interact_target()
	_prompt.visible = target != null
	if target != null:
		_prompt.text = target.call(&"prompt_text", self)
