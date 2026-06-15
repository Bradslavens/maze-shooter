class_name GameState
extends RefCounted

## Tracks the outcome of a single round: PLAYING until the player reaches the
## exit (WON) or dies (LOST). Whichever happens first latches; the other is
## then ignored. Also tracks enemies remaining for the HUD.

signal won
signal lost

enum Status { PLAYING, WON, LOST }

var status: Status
var enemies_remaining: int

func _init(enemy_count := 0) -> void:
	reset(enemy_count)

func reset(enemy_count: int) -> void:
	status = Status.PLAYING
	enemies_remaining = enemy_count

func is_over() -> bool:
	return status != Status.PLAYING

func enemy_killed() -> void:
	enemies_remaining = maxi(0, enemies_remaining - 1)

func reach_exit() -> void:
	if status != Status.PLAYING:
		return
	status = Status.WON
	won.emit()

func player_died() -> void:
	if status != Status.PLAYING:
		return
	status = Status.LOST
	lost.emit()
