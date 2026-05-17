extends Control

var inventory: Dictionary = {}
signal inventory_update(_inventory: Dictionary)

var item_textures: Dictionary[String, Texture2D] = {
	"Space Rock": preload("res://assets/images/tiles/space_rock.png"),
	"Calaminite": preload("res://assets/images/gems/calaminite.png"),
	"Tenmanite": preload("res://assets/images/gems/pegasus.png"),
	"Chair": preload("res://assets/images/gems/chair.png"),
	"Ground Monster Piece": preload("res://assets/images/monster_pieces/ground_monster_piece.png"),
	"Air Monster Piece": preload("res://assets/images/monster_pieces/air_monster_piece.png"),
	"Star Monster Piece": preload("res://assets/images/monster_pieces/star_monster_piece.png"),
}

func add_item(_name: String, texture: Texture2D) -> void:
	if inventory.has(_name):
		inventory[_name][1] += 1
	else:
		inventory[_name] = [item_textures[_name], 1]
	
	inventory_update.emit(inventory)

func clear_items() -> void:
	inventory.clear()
	inventory_update.emit(inventory)
