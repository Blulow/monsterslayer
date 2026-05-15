extends Control

var inventory: Dictionary = {}
signal inventory_update(_inventory: Dictionary)

func add_item(_name: String, texture: Texture2D) -> void:
	if inventory.has(_name):
		inventory[_name][1] += 1
	else:
		inventory[_name] = [texture, 1]
	
	inventory_update.emit(inventory)
