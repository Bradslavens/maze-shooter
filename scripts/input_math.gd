class_name InputMath
extends RefCounted

## Stateless input helpers for the first-person controller. Pure functions so
## they can be unit-tested without a scene tree or live gamepad.

## Radial deadzone: ignores tiny stick drift, then rescales the remaining range
## so output magnitude runs smoothly from 0 (at the threshold) up to 1 (full
## deflection). Returns Vector2.ZERO inside the deadzone.
static func apply_deadzone(vec: Vector2, deadzone: float) -> Vector2:
	var len := vec.length()
	if len < deadzone:
		return Vector2.ZERO
	var scaled := (len - deadzone) / (1.0 - deadzone)
	scaled = clampf(scaled, 0.0, 1.0)
	return vec.normalized() * scaled

## Converts a 2D movement input (x = strafe right, y = forward where up/-1 is
## forward) into a world-space direction, rotated by the player's yaw (radians
## about the Y axis). y component of the result is always 0.
static func move_vector(input: Vector2, yaw: float) -> Vector3:
	var dir := Vector3(input.x, 0.0, input.y)
	return dir.rotated(Vector3.UP, yaw)
