extends Node

const MAX_HEALTH: float = 50.0

var current_mission_id: int
var time: float = 0.0
var health: float = MAX_HEALTH

func _process(delta: float) -> void:
	time += delta
