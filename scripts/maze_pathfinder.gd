class_name MazePathfinder
extends RefCounted

## Breadth-first shortest path over maze floor cells (4-connected). Returns the
## list of cells from start to goal inclusive, or an empty array if the goal is
## a wall / unreachable. Enemies use this to chase the player through corridors.

const FLOOR := 0

static func find_path(cells: Array, start: Vector2i, goal: Vector2i) -> Array:
	if not _is_floor(cells, start) or not _is_floor(cells, goal):
		return []
	if start == goal:
		return [start]

	var came_from := {start: start}
	var queue: Array[Vector2i] = [start]
	var found := false

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == goal:
			found = true
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = current + d
			if came_from.has(n) or not _is_floor(cells, n):
				continue
			came_from[n] = current
			queue.append(n)

	if not found:
		return []

	# Reconstruct from goal back to start.
	var path: Array[Vector2i] = [goal]
	var step := goal
	while step != start:
		step = came_from[step]
		path.append(step)
	path.reverse()
	return path

static func _is_floor(cells: Array, c: Vector2i) -> bool:
	if c.y < 0 or c.y >= cells.size():
		return false
	if c.x < 0 or c.x >= cells[c.y].size():
		return false
	return cells[c.y][c.x] == FLOOR
