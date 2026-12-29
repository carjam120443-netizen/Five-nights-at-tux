extends Node3D

@export var bob_amount: float = 0.025
@export var bob_speed: float = 1.15

var moving := false
var _base_y := 0.0
var _phase := 0.0
var _limbs: Array[Dictionary] = []
var _walk_clock := 0.0

func _ready() -> void:
	_base_y = position.y
	_phase = float(get_instance_id() % 1000) / 1000.0 * TAU
	for part in find_children("*", "Node3D", true, false):
		var part_name := part.name.to_lower()
		if "leg" in part_name or "foot" in part_name or "flipper" in part_name or "ear" in part_name:
			_limbs.append({"node":part,"base":part.rotation})

func _process(delta: float) -> void:
	var clock := float(Time.get_ticks_msec()) / 1000.0
	if moving:
		_walk_clock += delta * 8.0
		position.y = _base_y + absf(sin(_walk_clock)) * 0.045
		for i in range(_limbs.size()):
			var limb: Dictionary = _limbs[i]
			var part: Node3D = limb.node
			var base: Vector3 = limb.base
			var swing := sin(_walk_clock + (PI if i % 2 == 0 else 0.0)) * 0.48
			if "ear" in part.name.to_lower() or "flipper" in part.name.to_lower():
				part.rotation = base + Vector3(0,0,swing * 0.35)
			else:
				part.rotation = base + Vector3(swing,0,0)
	else:
		position.y = _base_y + sin(clock * bob_speed + _phase) * bob_amount
		rotation.y += sin(clock * 0.45 + _phase) * 0.018 * delta
		for limb in _limbs:
			var part: Node3D = limb.node
			part.rotation = limb.base
