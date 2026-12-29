extends Node3D

@export var bob_amount: float = 0.025
@export var bob_speed: float = 1.15

var _base_y := 0.0
var _phase := 0.0

func _ready() -> void:
	_base_y = position.y
	_phase = float(get_instance_id() % 1000) / 1000.0 * TAU

func _process(delta: float) -> void:
	var clock := float(Time.get_ticks_msec()) / 1000.0
	position.y = _base_y + sin(clock * bob_speed + _phase) * bob_amount
	rotation.y += sin(clock * 0.45 + _phase) * 0.018 * delta
