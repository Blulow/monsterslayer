extends Tile

var pegasus_scene: PackedScene = preload("res://scenes/misc/pegasus.tscn")

func _on_broke(is_broken_by_player: bool) -> void:
	var pegasus: Area2D = pegasus_scene.instantiate()
	world.add_child(pegasus)
	pegasus.position = position
	pegasus.direction = (player.position - position).normalized()
	pegasus.rotation = atan2(pegasus.direction.y, pegasus.direction.x)
