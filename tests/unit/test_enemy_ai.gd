extends GutTest

# Enemy AI is a pure decision function: given the distance to the player and
# whether the enemy can see them, pick a behaviour state. The node uses this to
# drive navigation; keeping it pure makes the thresholds easy to lock down.

var EnemyAI = load("res://scripts/enemy_ai.gd")

func test_wanders_when_player_not_seen():
	assert_eq(EnemyAI.next_state(5.0, false), EnemyAI.State.WANDER, "no line of sight -> wander")

func test_wanders_when_player_seen_but_out_of_range():
	assert_eq(EnemyAI.next_state(100.0, true), EnemyAI.State.WANDER, "seen but too far -> wander")

func test_chases_when_player_seen_within_sight_range():
	assert_eq(EnemyAI.next_state(8.0, true), EnemyAI.State.CHASE)

func test_attacks_when_player_seen_within_attack_range():
	assert_eq(EnemyAI.next_state(1.0, true), EnemyAI.State.ATTACK)

func test_does_not_attack_without_line_of_sight():
	assert_eq(EnemyAI.next_state(1.0, false), EnemyAI.State.WANDER, "no LOS -> never attack")

func test_sight_range_boundary_is_inclusive():
	assert_eq(EnemyAI.next_state(12.0, true, 12.0, 1.8), EnemyAI.State.CHASE, "at sight range -> chase")

func test_attack_range_boundary_is_inclusive():
	assert_eq(EnemyAI.next_state(1.8, true, 12.0, 1.8), EnemyAI.State.ATTACK, "at attack range -> attack")
