extends CharacterBody3D

## First-person controller + hitscan weapon. Movement/look math lives in
## InputMath, weapon state in WeaponState, health in Health (all unit-tested);
## this node wires them to physics, input, the ray, and the HUD.

@export var move_speed := 5.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0025
@export var stick_look_speed := 3.0
@export var look_deadzone := 0.15
@export var max_health := 100.0
@export var reload_seconds := 1.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/ShootRay
@onready var muzzle: OmniLight3D = $Head/Camera3D/Muzzle

const SHOOT_SFX := preload("res://audio/shoot.wav")
const HURT_SFX := preload("res://audio/player_hurt.wav")
const STEP_SFX := preload("res://audio/footstep.wav")
const STEP_INTERVAL := 0.45

var weapon := WeaponState.new(12, 0.16, 34.0)
var health: Health
var hud: CanvasLayer = null

var _pitch := 0.0
var _reloading := false
var _step_time := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var _sfx_shoot: AudioStreamPlayer
var _sfx_hurt: AudioStreamPlayer
var _sfx_step: AudioStreamPlayer

signal died

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	health = Health.new(max_health)
	health.died.connect(func(): died.emit())
	muzzle.visible = false
	_sfx_shoot = _make_sfx(SHOOT_SFX, -4.0)
	_sfx_hurt = _make_sfx(HURT_SFX, -2.0)
	_sfx_step = _make_sfx(STEP_SFX, -10.0)

func _make_sfx(stream: AudioStream, volume_db := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	add_child(p)
	return p

func set_hud(h: CanvasLayer) -> void:
	hud = h
	_refresh_hud()

func take_damage(amount: float) -> void:
	health.take_damage(amount)
	_sfx_hurt.play()
	_refresh_hud()

func _refresh_hud() -> void:
	if hud == null:
		return
	hud.set_health(health.current, health.max_health)
	hud.set_ammo(weapon.ammo, weapon.max_ammo)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_apply_pitch(-event.relative.y * mouse_sensitivity)

func _physics_process(delta: float) -> void:
	_handle_gamepad_look(delta)

	weapon.tick(delta)
	if Input.is_action_pressed("shoot"):
		_try_shoot()
	_maybe_reload()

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
	_handle_footsteps(delta)

func _handle_footsteps(delta: float) -> void:
	var moving := is_on_floor() and Vector2(velocity.x, velocity.z).length() > 0.6
	if not moving:
		_step_time = 0.0
		return
	_step_time -= delta
	if _step_time <= 0.0:
		_sfx_step.play()
		_step_time = STEP_INTERVAL

func _try_shoot() -> void:
	if not weapon.fire():
		return
	_sfx_shoot.play()
	_muzzle_flash()
	if ray.is_colliding():
		var c := ray.get_collider()
		if c and c.has_method("take_damage"):
			c.take_damage(weapon.damage)
	if hud:
		hud.set_ammo(weapon.ammo, weapon.max_ammo)

func _maybe_reload() -> void:
	if weapon.ammo == 0 and not _reloading:
		_reload()

func _reload() -> void:
	_reloading = true
	if hud:
		hud.show_reloading()
	await get_tree().create_timer(reload_seconds).timeout
	weapon.reload()
	_reloading = false
	if hud:
		hud.set_ammo(weapon.ammo, weapon.max_ammo)

func _muzzle_flash() -> void:
	muzzle.visible = true
	await get_tree().create_timer(0.04).timeout
	if is_instance_valid(muzzle):
		muzzle.visible = false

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
