extends Node2D

@export var world: Node2D
var coin_scene: PackedScene = preload("res://scenes/coin.tscn")

var time: float = 0

func _process(delta: float) -> void:
	if time < 0.1:
		time += delta
	else:
		var coin: RigidBody2D = coin_scene.instantiate()
		coin.position = position
		var dir: Vector2 = Vector2.RIGHT.rotated(rotation)
		coin.apply_force(dir * 1000)
		world.add_child(coin)
		time = 0
	
