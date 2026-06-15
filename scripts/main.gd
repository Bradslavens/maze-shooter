extends Node3D

## Game root: generates a fresh maze, builds the 3D level, spawns the player at
## the start cell and roaming enemies through the halls, and runs the win/lose
## round loop. Re-runs produce a different maze (random seed).

@export var maze_cols := 8
@export var maze_rows := 8
@export var cell_size := 3.0
@export var wall_height := 3.0
@export var enemy_count := 6
@export var min_enemy_distance_cells := 4

const PlayerScene := preload("res://scenes/player.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const HudScene := preload("res://scenes/hud.tscn")
const WIN_SFX := preload("res://audio/win.wav")
const LOSE_SFX := preload("res://audio/lose.wav")

var _maze: Dictionary
var _player: CharacterBody3D
var _hud: CanvasLayer
var _game: GameState
var _paused_by_menu := false
var _sfx: AudioStreamPlayer

func _ready() -> void:
	# Keep processing input while the tree is paused so we can restart / resume.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sfx = AudioStreamPlayer.new()
	_sfx.process_mode = Node.PROCESS_MODE_ALWAYS  # play even while paused
	add_child(_sfx)
	_setup_environment()

	_maze = MazeGenerator.new().generate(maze_cols, maze_rows, randi())
	var maze_node := MazeBuilder.new().build(_maze, cell_size, wall_height)
	add_child(maze_node)

	var start: Vector3 = maze_node.get_meta("start_world")

	_player = PlayerScene.instantiate()
	_player.position = start + Vector3(0.0, 1.0, 0.0)
	add_child(_player)
	_player.died.connect(_on_player_died)

	_hud = HudScene.instantiate()
	add_child(_hud)
	_player.set_hud(_hud)

	var spawned := _spawn_enemies()

	_game = GameState.new(spawned)
	_game.won.connect(_on_won)
	_game.lost.connect(_on_lost)
	_hud.set_enemies(_game.enemies_remaining)

	var exit_area := maze_node.get_node("Exit") as Area3D
	exit_area.body_entered.connect(_on_exit_entered)

func _process(_delta: float) -> void:
	if _game == null:
		return
	if _game.is_over():
		if Input.is_action_just_pressed("jump"):
			get_tree().paused = false
			get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("pause"):
		_toggle_pause()

func _toggle_pause() -> void:
	_paused_by_menu = not _paused_by_menu
	get_tree().paused = _paused_by_menu
	if _paused_by_menu:
		_hud.show_message("PAUSED\n\nPress Start / Esc to resume")
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		_hud.hide_message()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _spawn_enemies() -> int:
	var spawn_cells := _candidate_spawn_cells()
	spawn_cells.shuffle()
	var count: int = min(enemy_count, spawn_cells.size())
	for i in range(count):
		var cell: Vector2i = spawn_cells[i]
		var enemy := EnemyScene.instantiate()
		enemy.position = MazeBuilder.grid_to_world(cell, cell_size) + Vector3(0.0, 1.0, 0.0)
		add_child(enemy)
		enemy.setup(_player, _maze.cells, cell_size)
		enemy.died.connect(_on_enemy_killed)
	return count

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

func _on_enemy_killed() -> void:
	_game.enemy_killed()
	_hud.set_enemies(_game.enemies_remaining)

func _on_exit_entered(body: Node3D) -> void:
	if body == _player:
		_game.reach_exit()

func _on_player_died() -> void:
	_game.player_died()

func _on_won() -> void:
	_sfx.stream = WIN_SFX
	_sfx.play()
	_end_round("YOU REACHED THE EXIT!\n\nPress Jump / A to play again")

func _on_lost() -> void:
	_sfx.stream = LOSE_SFX
	_sfx.play()
	_end_round("YOU DIED\n\nPress Jump / A to play again")

func _end_round(message: String) -> void:
	_hud.show_message(message)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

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
