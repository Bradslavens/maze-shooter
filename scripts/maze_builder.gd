class_name MazeBuilder
extends RefCounted

## Turns a maze Dictionary (from MazeGenerator) into 3D geometry: a floor,
## solid walls with collision, and an exit marker. Visuals are deliberately
## minimal (flat-shaded boxes) to keep things light.

const WALL := 1

## Pure coordinate mapping: grid cell -> world position on the floor plane.
## x follows the grid column, z follows the grid row, y stays at floor level.
static func grid_to_world(cell: Vector2i, cell_size: float) -> Vector3:
	return Vector3(cell.x * cell_size, 0.0, cell.y * cell_size)

## Inverse of grid_to_world: snaps a world position to its nearest grid cell.
static func world_to_grid(world: Vector3, cell_size: float) -> Vector2i:
	return Vector2i(roundi(world.x / cell_size), roundi(world.z / cell_size))

## Builds the maze under a fresh Node3D and returns it. The returned root has
## metadata "start_world" and "exit_world" (Vector3) for spawn/goal placement.
func build(maze: Dictionary, cell_size := 3.0, wall_height := 3.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Maze"

	var width: int = maze.width
	var height: int = maze.height

	_add_floor(root, width, height, cell_size)
	_add_ceiling_light(root, width, height, cell_size, wall_height)

	# Materials shared across all walls (cheap, flat).
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.45, 0.47, 0.52)

	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(cell_size, wall_height, cell_size)
	wall_mesh.material = wall_mat

	var walls_body := StaticBody3D.new()
	walls_body.name = "Walls"
	root.add_child(walls_body)

	for y in range(height):
		for x in range(width):
			if maze.cells[y][x] != WALL:
				continue
			var pos := grid_to_world(Vector2i(x, y), cell_size)
			pos.y = wall_height * 0.5

			var mi := MeshInstance3D.new()
			mi.mesh = wall_mesh
			mi.position = pos
			walls_body.add_child(mi)

			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(cell_size, wall_height, cell_size)
			shape.shape = box
			shape.position = pos
			walls_body.add_child(shape)

	var start_world := grid_to_world(maze.start, cell_size)
	var exit_world := grid_to_world(maze.exit, cell_size)
	root.add_child(_make_exit_marker(exit_world, cell_size, wall_height))

	root.set_meta("start_world", start_world)
	root.set_meta("exit_world", exit_world)
	return root

# --- helpers ---------------------------------------------------------------

func _add_floor(root: Node3D, width: int, height: int, cell_size: float) -> void:
	var span_x := width * cell_size
	var span_z := height * cell_size

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.19, 0.22)

	var mesh := BoxMesh.new()
	mesh.size = Vector3(span_x, 0.5, span_z)
	mesh.material = mat

	var body := StaticBody3D.new()
	body.name = "Floor"
	var center := Vector3((width - 1) * cell_size * 0.5, -0.25, (height - 1) * cell_size * 0.5)

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = center
	body.add_child(mi)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(span_x, 0.5, span_z)
	shape.shape = box
	shape.position = center
	body.add_child(shape)

	root.add_child(body)

func _add_ceiling_light(root: Node3D, width: int, height: int, cell_size: float, wall_height: float) -> void:
	# A single broad omni-ish fill via a directional light so halls are readable.
	var light := DirectionalLight3D.new()
	light.name = "SunFill"
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_energy = 1.1
	root.add_child(light)

func _make_exit_marker(exit_world: Vector3, cell_size: float, wall_height: float) -> Area3D:
	var area := Area3D.new()
	area.name = "Exit"
	area.collision_mask = 2  # detect the player (collision layer 2)
	area.position = Vector3(exit_world.x, wall_height * 0.5, exit_world.z)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.9, 0.4)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.9, 0.4)
	mat.emission_energy_multiplier = 1.5

	var mesh := BoxMesh.new()
	mesh.size = Vector3(cell_size * 0.6, wall_height * 0.9, cell_size * 0.6)
	mesh.material = mat

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	area.add_child(mi)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(cell_size * 0.8, wall_height, cell_size * 0.8)
	shape.shape = box
	area.add_child(shape)
	return area
