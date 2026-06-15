extends GutTest

# The 3D builder is mostly scene construction (verified by running the game),
# but the grid->world coordinate mapping is pure math and worth locking down.

var MazeBuilder = load("res://scripts/maze_builder.gd")

func test_grid_to_world_maps_cell_to_centre_of_tile():
	# Cell (0,0) sits at world origin on the floor plane (y=0).
	assert_eq(MazeBuilder.grid_to_world(Vector2i(0, 0), 2.0), Vector3(0, 0, 0))

func test_grid_to_world_scales_by_cell_size():
	assert_eq(MazeBuilder.grid_to_world(Vector2i(3, 5), 2.0), Vector3(6, 0, 10))
	assert_eq(MazeBuilder.grid_to_world(Vector2i(3, 5), 4.0), Vector3(12, 0, 20))

func test_grid_to_world_x_is_columns_z_is_rows():
	# x grows with grid column, z grows with grid row; y stays on the floor.
	var p = MazeBuilder.grid_to_world(Vector2i(1, 0), 2.0)
	assert_eq(p.x, 2.0)
	assert_eq(p.z, 0.0)
	assert_eq(p.y, 0.0)
