extends CharacterBody3D

## Roaming enemy. Behaviour state comes from EnemyAI (unit-tested); navigation
## uses BFS paths over the maze grid (MazePathfinder, unit-tested). It wanders
## the halls, chases the player on sight, and damages them in melee range.

@export var move_speed := 3.0
@export var damage_per_hit := 12.0
@export var attack_interval := 1.0
@export var max_health := 60.0
@export var sight_range := 16.0
@export var attack_range := 1.8

var target: Node3D = null
var maze_cells: Array = []
var cell_size := 3.0

var _health: Health
var _state := EnemyAI.State.WANDER
var _path: Array = []
var _path_index := 0
var _repath_timer := 0.0
var _attack_timer := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

const HIT_SFX := preload("res://audio/enemy_hit.wav")
const DIE_SFX := preload("res://audio/enemy_die.wav")

@onready var _mesh: MeshInstance3D = $Mesh

var _sfx_hit: AudioStreamPlayer3D

signal died

func _ready() -> void:
	_health = Health.new(max_health)
	_health.died.connect(_on_died)
	_sfx_hit = AudioStreamPlayer3D.new()
	_sfx_hit.stream = HIT_SFX
	add_child(_sfx_hit)

## Called by the spawner with the player target, maze grid and cell size.
func setup(player: Node3D, cells: Array, cs: float) -> void:
	target = player
	maze_cells = cells
	cell_size = cs

func take_damage(amount: float) -> void:
	if _health.is_dead():
		return
	_health.take_damage(amount)
	_sfx_hit.play()
	_flash()

func _on_died() -> void:
	died.emit()
	# Play the death sound from a detached node so it outlives this enemy.
	_play_detached(DIE_SFX, global_position)
	queue_free()

func _play_detached(stream: AudioStream, pos: Vector3) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.position = pos
	p.autoplay = true
	p.finished.connect(p.queue_free)
	get_parent().add_child(p)

func _physics_process(delta: float) -> void:
	if target == null:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta

	var to_player := target.global_position - global_position
	var dist := to_player.length()
	var has_los := _has_line_of_sight()
	_state = EnemyAI.next_state(dist, has_los, sight_range, attack_range)
	_attack_timer = maxf(0.0, _attack_timer - delta)

	match _state:
		EnemyAI.State.ATTACK:
			velocity.x = 0.0
			velocity.z = 0.0
			if _attack_timer <= 0.0 and target.has_method("take_damage"):
				target.take_damage(damage_per_hit)
				_attack_timer = attack_interval
		EnemyAI.State.CHASE:
			_repath_timer -= delta
			if _repath_timer <= 0.0:
				_recompute_path(target.global_position)
				_repath_timer = 0.4
			_follow_path()
		_:
			_wander(delta)

	move_and_slide()

func _wander(delta: float) -> void:
	_repath_timer -= delta
	if _path.is_empty() or _path_index >= _path.size() or _repath_timer <= 0.0:
		_pick_wander_target()
		_repath_timer = 2.5
	_follow_path()

func _pick_wander_target() -> void:
	var here := MazeBuilder.world_to_grid(global_position, cell_size)
	var candidates: Array[Vector2i] = []
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var c := here + Vector2i(dx, dy)
			if _is_floor(c) and c != here:
				candidates.append(c)
	if candidates.is_empty():
		_path = []
		return
	var goal: Vector2i = candidates[randi() % candidates.size()]
	_recompute_path(MazeBuilder.grid_to_world(goal, cell_size))

func _recompute_path(world_goal: Vector3) -> void:
	var from := MazeBuilder.world_to_grid(global_position, cell_size)
	var to := MazeBuilder.world_to_grid(world_goal, cell_size)
	_path = MazePathfinder.find_path(maze_cells, from, to)
	_path_index = 1  # 0 is the cell we're already in

func _follow_path() -> void:
	if _path.is_empty() or _path_index >= _path.size():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var wp := MazeBuilder.grid_to_world(_path[_path_index], cell_size)
	var dir := Vector3(wp.x - global_position.x, 0.0, wp.z - global_position.z)
	if dir.length() < 0.35:
		_path_index += 1
		return
	dir = dir.normalized()
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed

func _has_line_of_sight() -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0, 1.0, 0)
	var to := target.global_position + Vector3(0, 1.0, 0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 0b0011)  # walls + player
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	return hit.collider == target

func _is_floor(c: Vector2i) -> bool:
	if c.y < 0 or c.y >= maze_cells.size():
		return false
	if c.x < 0 or c.x >= maze_cells[c.y].size():
		return false
	return maze_cells[c.y][c.x] == 0

func _flash() -> void:
	if _mesh == null:
		return
	var mat := _mesh.get_active_material(0)
	if mat is StandardMaterial3D:
		var original: Color = mat.albedo_color
		mat = mat.duplicate()
		mat.albedo_color = Color(1, 1, 1)
		_mesh.material_override = mat
		await get_tree().create_timer(0.06).timeout
		_mesh.material_override = null
