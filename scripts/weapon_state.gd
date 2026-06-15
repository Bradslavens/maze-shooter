class_name WeaponState
extends RefCounted

## Ammo + fire-rate state for the player's hitscan weapon. Stateless of the
## scene: the player node calls fire()/tick() and reads ammo/cooldown so the
## logic stays unit-testable.

var max_ammo: int
var ammo: int
var fire_interval: float  ## minimum seconds between shots
var damage: float

var _cooldown := 0.0

func _init(max_ammo_ := 12, fire_interval_ := 0.25, damage_ := 25.0) -> void:
	max_ammo = max_ammo_
	ammo = max_ammo_
	fire_interval = fire_interval_
	damage = damage_

func can_fire() -> bool:
	return ammo > 0 and _cooldown <= 0.0

## Attempts to fire. Returns true and spends a round if allowed; false otherwise.
func fire() -> bool:
	if not can_fire():
		return false
	ammo -= 1
	_cooldown = fire_interval
	return true

## Advances the fire-rate cooldown. Call once per frame with delta.
func tick(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)

func reload() -> void:
	ammo = max_ammo

func cooldown_remaining() -> float:
	return _cooldown
