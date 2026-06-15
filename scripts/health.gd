class_name Health
extends RefCounted

## Simple health/damage pool shared by the player and enemies. Emits `died`
## exactly once when health first reaches zero.

signal died

var max_health: float
var current: float

func _init(max_health_ := 100.0) -> void:
	max_health = max_health_
	current = max_health_

func take_damage(amount: float) -> void:
	if is_dead():
		return
	current = maxf(0.0, current - amount)
	if current == 0.0:
		died.emit()

func heal(amount: float) -> void:
	current = minf(max_health, current + amount)

func is_dead() -> bool:
	return current <= 0.0
