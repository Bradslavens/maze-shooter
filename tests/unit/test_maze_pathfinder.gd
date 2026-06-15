extends GutTest

# BFS shortest-path over maze floor cells. Enemies use this to chase the player
# through the corridors. Pure logic over the grid -> easy to test.

var MazePathfinder = load("res://scripts/maze_pathfinder.gd")
var MazeGenerator = load("res://scripts/maze_generator.gd")

# A tiny hand-made grid: 1 = wall, 0 = floor.
#   row0: 1 1 1 1 1
#   row1: 1 0 0 0 1
#   row2: 1 1 1 0 1
#   row3: 1 0 0 0 1
#   row4: 1 1 1 1 1
func _grid():
	return [
		[1, 1, 1, 1, 1],
		[1, 0, 0, 0, 1],
		[1, 1, 1, 0, 1],
		[1, 0, 0, 0, 1],
		[1, 1, 1, 1, 1],
	]

func test_path_from_start_to_goal_is_contiguous():
	var path = MazePathfinder.find_path(_grid(), Vector2i(1, 1), Vector2i(1, 3))
	assert_false(path.is_empty(), "a path exists")
	assert_eq(path[0], Vector2i(1, 1), "path starts at start")
	assert_eq(path[-1], Vector2i(1, 3), "path ends at goal")
	# Every step is orthogonally adjacent and on a floor cell.
	var grid = _grid()
	for i in range(path.size()):
		assert_eq(grid[path[i].y][path[i].x], 0, "step %d is floor" % i)
		if i > 0:
			var d: Vector2i = path[i] - path[i - 1]
			assert_eq(abs(d.x) + abs(d.y), 1, "step %d is a single orthogonal move" % i)

func test_shortest_path_length_is_minimal():
	# (1,1) -> (3,1): around the U is the only route: down the right column.
	var path = MazePathfinder.find_path(_grid(), Vector2i(1, 1), Vector2i(1, 3))
	# Manhattan-around path: (1,1)(2,1)(3,1)(3,2)(3,3)(2,3)(1,3) = 7 cells.
	assert_eq(path.size(), 7, "BFS returns the shortest route")

func test_returns_empty_when_goal_is_a_wall():
	var path = MazePathfinder.find_path(_grid(), Vector2i(1, 1), Vector2i(0, 0))
	assert_true(path.is_empty(), "goal in a wall -> no path")

func test_returns_empty_when_start_equals_goal_is_handled():
	var path = MazePathfinder.find_path(_grid(), Vector2i(1, 1), Vector2i(1, 1))
	assert_eq(path, [Vector2i(1, 1)], "trivial path is just the start cell")

func test_works_on_a_generated_maze():
	var m = MazeGenerator.new().generate(6, 6, 13)
	var path = MazePathfinder.find_path(m.cells, m.start, m.exit)
	assert_false(path.is_empty(), "generated maze is solvable start->exit")
	assert_eq(path[0], m.start)
	assert_eq(path[-1], m.exit)
