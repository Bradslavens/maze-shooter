extends GutTest

# TDD for the procedural maze generator (recursive backtracker).
# The generator takes a number of CELLS (cols x rows) and produces a grid of
# size (cols*2+1) x (rows*2+1) where 1 = wall, 0 = floor. Cells sit on odd
# indices; walls between connected cells are carved out.

var MazeGenerator = load("res://scripts/maze_generator.gd")

func _gen(cols := 5, rows := 5, seed_val := 42):
	return MazeGenerator.new().generate(cols, rows, seed_val)

func test_grid_has_expected_dimensions():
	var m = _gen(5, 4, 1)
	assert_eq(m.width, 11, "width = cols*2+1")
	assert_eq(m.height, 9, "height = rows*2+1")
	assert_eq(m.cells.size(), 9, "cells has 'height' rows")
	assert_eq(m.cells[0].size(), 11, "each row has 'width' columns")

func test_border_is_solid_wall():
	var m = _gen(6, 6, 7)
	for x in range(m.width):
		assert_eq(m.cells[0][x], 1, "top border wall at x=%d" % x)
		assert_eq(m.cells[m.height - 1][x], 1, "bottom border wall at x=%d" % x)
	for y in range(m.height):
		assert_eq(m.cells[y][0], 1, "left border wall at y=%d" % y)
		assert_eq(m.cells[y][m.width - 1], 1, "right border wall at y=%d" % y)

func test_start_and_exit_are_floor_and_distinct():
	var m = _gen(5, 5, 3)
	assert_eq(m.cells[m.start.y][m.start.x], 0, "start is floor")
	assert_eq(m.cells[m.exit.y][m.exit.x], 0, "exit is floor")
	assert_ne(m.start, m.exit, "start and exit differ")

func test_is_deterministic_for_same_seed():
	var a = _gen(7, 7, 99)
	var b = _gen(7, 7, 99)
	assert_eq(a.cells, b.cells, "same seed -> identical maze")
	assert_eq(a.start, b.start)
	assert_eq(a.exit, b.exit)

func test_different_seeds_produce_different_mazes():
	var a = _gen(8, 8, 1)
	var b = _gen(8, 8, 2)
	assert_ne(a.cells, b.cells, "different seeds -> different maze")

func test_every_floor_cell_is_reachable_from_start():
	# Flood-fill from start over floor cells; must cover ALL floor cells,
	# which proves the maze is fully connected (and the exit is reachable).
	var m = _gen(6, 6, 21)
	var total_floor := 0
	for y in range(m.height):
		for x in range(m.width):
			if m.cells[y][x] == 0:
				total_floor += 1

	var visited := {}
	var stack := [m.start]
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		if visited.has(c):
			continue
		if c.x < 0 or c.y < 0 or c.x >= m.width or c.y >= m.height:
			continue
		if m.cells[c.y][c.x] != 0:
			continue
		visited[c] = true
		stack.append(Vector2i(c.x + 1, c.y))
		stack.append(Vector2i(c.x - 1, c.y))
		stack.append(Vector2i(c.x, c.y + 1))
		stack.append(Vector2i(c.x, c.y - 1))

	assert_eq(visited.size(), total_floor, "flood-fill reaches every floor cell")
	assert_true(visited.has(m.exit), "exit is reachable from start")

func test_all_interior_cell_nodes_are_floor():
	# Every cell node (odd, odd) must be carved floor.
	var cols := 5
	var rows := 5
	var m = _gen(cols, rows, 55)
	for cy in range(rows):
		for cx in range(cols):
			var gx := cx * 2 + 1
			var gy := cy * 2 + 1
			assert_eq(m.cells[gy][gx], 0, "cell node (%d,%d) is floor" % [cx, cy])
