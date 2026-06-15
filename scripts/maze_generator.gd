class_name MazeGenerator
extends RefCounted

## Procedural maze generator using the recursive backtracker (randomized DFS)
## algorithm. It produces a perfect maze: every floor cell is reachable from
## every other, with exactly one path between any two cells.
##
## Input is a number of CELLS (cols x rows). Output grid size is
## (cols*2+1) x (rows*2+1): cell nodes live on odd indices, with walls between
## them carved out as the maze is generated.

const WALL := 1
const FLOOR := 0

## Returns a Dictionary describing the maze:
##   width, height : int          grid dimensions
##   cells         : Array[Array] cells[y][x] -> WALL or FLOOR
##   start         : Vector2i     top-left cell node
##   exit          : Vector2i     bottom-right cell node
func generate(cols: int, rows: int, seed_val: int) -> Dictionary:
	cols = max(1, cols)
	rows = max(1, rows)
	var width := cols * 2 + 1
	var height := rows * 2 + 1

	# Start fully walled.
	var cells: Array = []
	for y in range(height):
		var row: Array = []
		row.resize(width)
		row.fill(WALL)
		cells.append(row)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val

	var visited := {}
	var start_cell := Vector2i(0, 0)
	# Iterative DFS with an explicit stack (avoids recursion depth limits).
	var stack: Array[Vector2i] = [start_cell]
	visited[start_cell] = true
	_carve(cells, start_cell)

	while not stack.is_empty():
		var current: Vector2i = stack[-1]
		var neighbors := _unvisited_neighbors(current, cols, rows, visited)
		if neighbors.is_empty():
			stack.pop_back()
			continue
		var next: Vector2i = neighbors[rng.randi() % neighbors.size()]
		visited[next] = true
		_carve_between(cells, current, next)
		_carve(cells, next)
		stack.append(next)

	return {
		"width": width,
		"height": height,
		"cells": cells,
		"start": _cell_to_grid(Vector2i(0, 0)),
		"exit": _cell_to_grid(Vector2i(cols - 1, rows - 1)),
	}

# --- helpers ---------------------------------------------------------------

func _cell_to_grid(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x * 2 + 1, cell.y * 2 + 1)

func _carve(cells: Array, cell: Vector2i) -> void:
	var g := _cell_to_grid(cell)
	cells[g.y][g.x] = FLOOR

func _carve_between(cells: Array, a: Vector2i, b: Vector2i) -> void:
	var ga := _cell_to_grid(a)
	var gb := _cell_to_grid(b)
	cells[(ga.y + gb.y) / 2][(ga.x + gb.x) / 2] = FLOOR

func _unvisited_neighbors(cell: Vector2i, cols: int, rows: int, visited: Dictionary) -> Array:
	var result: Array[Vector2i] = []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = cell + d
		if n.x < 0 or n.y < 0 or n.x >= cols or n.y >= rows:
			continue
		if visited.has(n):
			continue
		result.append(n)
	return result
