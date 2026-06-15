extends GutTest

# Pure input math used by the player controller. Keeping it out of the node
# lets us test deadzone handling and stick->world-direction without a scene.

func _v3_approx(a: Vector3, b: Vector3) -> bool:
	return a.is_equal_approx(b)

func test_deadzone_zeros_small_input():
	assert_eq(InputMath.apply_deadzone(Vector2(0.1, 0.0), 0.2), Vector2.ZERO)
	assert_eq(InputMath.apply_deadzone(Vector2(-0.05, 0.1), 0.2), Vector2.ZERO)

func test_deadzone_passes_full_input_unchanged_in_length():
	# A fully-deflected stick stays at length ~1.
	var out := InputMath.apply_deadzone(Vector2(1, 0), 0.2)
	assert_almost_eq(out.length(), 1.0, 0.001)

func test_deadzone_rescales_so_just_past_threshold_is_near_zero():
	var out := InputMath.apply_deadzone(Vector2(0.2001, 0.0), 0.2)
	assert_true(out.length() < 0.01, "just past deadzone -> near zero magnitude")

func test_move_vector_forward_with_zero_yaw_is_negative_z():
	# input.y = -1 means "push stick up" = forward = -Z in Godot.
	var dir := InputMath.move_vector(Vector2(0, -1), 0.0)
	assert_true(_v3_approx(dir, Vector3(0, 0, -1)), "forward is -Z, got %s" % dir)

func test_move_vector_right_with_zero_yaw_is_positive_x():
	var dir := InputMath.move_vector(Vector2(1, 0), 0.0)
	assert_true(_v3_approx(dir, Vector3(1, 0, 0)), "right is +X, got %s" % dir)

func test_move_vector_respects_yaw():
	# Facing rotated 90 degrees, "forward" should point along -X.
	var dir := InputMath.move_vector(Vector2(0, -1), PI / 2.0)
	assert_true(dir.is_equal_approx(Vector3(-1, 0, 0)), "yaw-rotated forward, got %s" % dir)

func test_move_vector_has_no_vertical_component():
	var dir := InputMath.move_vector(Vector2(0.7, -0.7), 1.2)
	assert_almost_eq(dir.y, 0.0, 0.0001)
