class_name EnemyAI
extends RefCounted

## Pure behaviour-selection for roaming enemies. The enemy node feeds in the
## distance to the player and whether it currently has line of sight; this
## returns the state that drives navigation. Kept static + side-effect-free so
## the thresholds are easy to test.

enum State { WANDER, CHASE, ATTACK }

const DEFAULT_SIGHT_RANGE := 12.0
const DEFAULT_ATTACK_RANGE := 1.8

static func next_state(
	distance: float,
	has_line_of_sight: bool,
	sight_range := DEFAULT_SIGHT_RANGE,
	attack_range := DEFAULT_ATTACK_RANGE
) -> State:
	if not has_line_of_sight:
		return State.WANDER
	if distance <= attack_range:
		return State.ATTACK
	if distance <= sight_range:
		return State.CHASE
	return State.WANDER
