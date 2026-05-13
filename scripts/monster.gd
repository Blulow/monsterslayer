extends CharacterBody2D
class_name Monster

@export var world: Node2D
@export var player: Node2D

func _physics_process(delta: float) -> void:
	move(delta)

func move(delta: float) -> void:
	pass
