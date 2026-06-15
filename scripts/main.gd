extends Node3D

## Game root: generates a fresh maze, builds the 3D level, spawns the player at
## the start cell and a handful of roaming enemies through the halls. Re-runs
## produce a different maze (random seed).

@export var maze_cols := 8
@export var maze_rows := 8
@export var cell_size := 3.0
@export var wall_height := 3.0
@export var enemy_count := 6
@export var min_enemy_distance_cells := 4

const PlayerScene := preload("res://scenes/player.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const HudScene := preload("res://scenes/hud.tscn")

var _maze: Dictionary
var _player: CharacterBody3D

func _ready() -> void:
	_setup_environment()

	_maze = MazeGenerator.new().generate(maze_cols, maze_rows, randi())
	var maze_node := MazeBuilder.new().build(_maze, cell_size, wall_height)
	add_child(maze_node)

	var start: Vector3 = maze_node.get_meta("start_world")

	_player = PlayerScene.instantiate()
	_player.position = start + Vector3(0.0, 1.0, 0.0)
	add_child(_player)

	var hud := HudScene.instantiate()
	add_child(hud)
	_player.set_hud(hud)

	_spawn_enemies()

func _spawn_enemies() -> void:
	var spawn_cells := _candidate_spawn_cells()
	spawn_cells.shuffle()
	var count: int = min(enemy_count, spawn_cells.size())
	for i in range(count):
		var cell: Vector2i = spawn_cells[i]
		var enemy := EnemyScene.instantiate()
		enemy.position = MazeBuilder.grid_to_world(cell, cell_size) + Vector3(0.0, 1.0, 0.0)
		add_child(enemy)
		enemy.setup(_player, _maze.cells, cell_size)

## Cell-node positions (odd, odd) that are floor and far enough from the start.
func _candidate_spawn_cells() -> Array:
	var start: Vector2i = _maze.start
	var result: Array[Vector2i] = []
	for cy in range(maze_rows):
		for cx in range(maze_cols):
			var cell := Vector2i(cx * 2 + 1, cy * 2 + 1)
			if _maze.cells[cell.y][cell.x] != 0:
				continue
			var manhattan: int = absi(cell.x - start.x) + absi(cell.y - start.y)
			if manhattan >= min_enemy_distance_cells * 2:
				result.append(cell)
	return result

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.57, 0.62)
	env.ambient_light_energy = 0.7

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
