extends Node3D

## Game root: generates a fresh maze, builds the 3D level, and spawns the
## player at the maze's start cell. Re-runs produce a different maze (random
## seed), per the design (procedural, different each playthrough).

@export var maze_cols := 8
@export var maze_rows := 8
@export var cell_size := 3.0
@export var wall_height := 3.0

const PlayerScene := preload("res://scenes/player.tscn")

func _ready() -> void:
	_setup_environment()

	var seed_val := randi()
	var maze := MazeGenerator.new().generate(maze_cols, maze_rows, seed_val)
	var maze_node := MazeBuilder.new().build(maze, cell_size, wall_height)
	add_child(maze_node)

	var start: Vector3 = maze_node.get_meta("start_world")
	var player := PlayerScene.instantiate()
	player.position = start + Vector3(0.0, 1.0, 0.0)
	add_child(player)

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
