extends Control

@onready var ui = $NinePatchRect
@onready var container = $NinePatchRect/ScrollContainer/VBoxContainer

var item_ui_scene: PackedScene = preload("res://scenes/item_ui.tscn")

func _ready() -> void:
	Inventory.inventory_update.connect(_on_inventory_update)

func _on_inventory_update(inventory: Dictionary) -> void:
	for e in container.get_children():
		e.queue_free()
	
	for _name in inventory:
		print(container.get_children())
		var texture = inventory[_name][0]
		var count = inventory[_name][1]
		
		var item_ui: Control = item_ui_scene.instantiate()
		item_ui.set_item_name(_name)
		item_ui.set_texture(texture)
		item_ui.set_count(count)
		container.add_child(item_ui)
		container.custom_minimum_size.y = (item_ui.size.y + 5) * len(inventory)
