extends CharacterBody3D

## First-person controller. Movement and look work with either a gamepad
## (left stick move, right stick look) or keyboard + mouse. Movement/look math
## lives in InputMath (unit-tested); this node handles physics and input wiring.

@export var move_speed := 5.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0025
@export var stick_look_speed := 3.0
@export var look_deadzone := 0.15

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _pitch := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_apply_pitch(-event.relative.y * mouse_sensitivity)
	if event.is_action_pressed("pause"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

func _physics_process(delta: float) -> void:
	_handle_gamepad_look(delta)

	if not is_on_floor():
		velocity.y -= _gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := InputMath.move_vector(input, rotation.y)
	if dir.length() > 0.01:
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()

func _handle_gamepad_look(delta: float) -> void:
	var look := Vector2(
		Input.get_joy_axis(0, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	)
	look = InputMath.apply_deadzone(look, look_deadzone)
	if look == Vector2.ZERO:
		return
	rotate_y(-look.x * stick_look_speed * delta)
	_apply_pitch(-look.y * stick_look_speed * delta)

func _apply_pitch(amount: float) -> void:
	_pitch = clampf(_pitch + amount, -1.4, 1.4)
	head.rotation.x = _pitch
