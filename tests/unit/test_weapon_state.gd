extends GutTest

# TDD for the weapon's ammo + fire-rate state machine. Pure logic, no nodes:
# the scene layer just calls fire()/tick() and reads ammo.

var WeaponState = load("res://scripts/weapon_state.gd")

func _weapon(max_ammo := 12, fire_interval := 0.25, damage := 25.0):
	return WeaponState.new(max_ammo, fire_interval, damage)

func test_starts_full():
	var w = _weapon(8)
	assert_eq(w.ammo, 8, "starts at max ammo")
	assert_true(w.can_fire(), "can fire when loaded and cool")

func test_fire_consumes_one_round_and_succeeds():
	var w = _weapon(8)
	assert_true(w.fire(), "fire returns true when allowed")
	assert_eq(w.ammo, 7, "one round consumed")

func test_cannot_fire_again_during_cooldown():
	var w = _weapon(8, 0.25)
	assert_true(w.fire())
	assert_false(w.can_fire(), "still cooling down")
	assert_false(w.fire(), "second fire blocked by cooldown")
	assert_eq(w.ammo, 7, "no ammo spent on blocked shot")

func test_can_fire_again_after_cooldown_elapses():
	var w = _weapon(8, 0.25)
	assert_true(w.fire())
	w.tick(0.1)
	assert_false(w.can_fire(), "not enough time yet")
	w.tick(0.2)  # total 0.3 >= 0.25
	assert_true(w.can_fire(), "cooldown elapsed")
	assert_true(w.fire())
	assert_eq(w.ammo, 6)

func test_cannot_fire_when_empty():
	var w = _weapon(1, 0.0)
	assert_true(w.fire())
	assert_eq(w.ammo, 0)
	assert_false(w.can_fire(), "no ammo -> cannot fire")
	assert_false(w.fire(), "empty fire returns false")

func test_reload_refills_to_max():
	var w = _weapon(5, 0.0)
	w.fire(); w.fire()
	assert_eq(w.ammo, 3)
	w.reload()
	assert_eq(w.ammo, 5, "reload refills to max")

func test_cooldown_remaining_never_negative():
	var w = _weapon(5, 0.25)
	w.fire()
	w.tick(10.0)
	assert_eq(w.cooldown_remaining(), 0.0, "cooldown clamps at zero")
