extends GutTest

# Shared health/damage component used by the player and enemies.

var Health = load("res://scripts/health.gd")

func test_starts_full():
	var h = Health.new(100.0)
	assert_eq(h.current, 100.0)
	assert_false(h.is_dead())

func test_take_damage_reduces_current():
	var h = Health.new(100.0)
	h.take_damage(30.0)
	assert_eq(h.current, 70.0)

func test_damage_clamps_at_zero_and_marks_dead():
	var h = Health.new(50.0)
	h.take_damage(80.0)
	assert_eq(h.current, 0.0, "never goes below zero")
	assert_true(h.is_dead())

func test_heal_clamps_at_max():
	var h = Health.new(100.0)
	h.take_damage(40.0)
	h.heal(100.0)
	assert_eq(h.current, 100.0, "heal cannot exceed max")

func test_emits_died_once_when_reaching_zero():
	var h = Health.new(20.0)
	watch_signals(h)
	h.take_damage(10.0)
	assert_signal_emit_count(h, "died", 0, "alive -> no signal yet")
	h.take_damage(10.0)
	assert_signal_emit_count(h, "died", 1, "died emitted on reaching zero")
	h.take_damage(10.0)
	assert_signal_emit_count(h, "died", 1, "does not re-emit when already dead")
