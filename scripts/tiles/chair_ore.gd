extends Tile

var chair_scene: PackedScene = preload("res://scenes/misc/chair.tscn")

func _on_broke(is_broken_by_player: bool) -> void:
	var chair: RigidBody2D = chair_scene.instantiate()
	chair.position = position + Vector2(0, -128)
	world.add_child(chair)
