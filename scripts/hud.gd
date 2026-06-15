extends CanvasLayer

## Minimal heads-up display: crosshair, health, ammo, and a big centre message
## (used for reloading now; reused for win/lose in Phase 6).

@onready var _health: Label = $Health
@onready var _ammo: Label = $Ammo
@onready var _enemies: Label = $Enemies
@onready var _message: Label = $Message

func set_health(current: float, _max_health: float) -> void:
	_health.text = "HP %d" % int(round(current))

func set_enemies(count: int) -> void:
	_enemies.text = "ENEMIES %d" % count

func set_ammo(current: int, max_ammo: int) -> void:
	_ammo.text = "AMMO %d / %d" % [current, max_ammo]

func show_reloading() -> void:
	_ammo.text = "RELOADING…"

func show_message(text: String) -> void:
	_message.text = text
	_message.visible = true

func hide_message() -> void:
	_message.visible = false
