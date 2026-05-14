extends Control

@onready var ui = $NinePatchRect
@onready var container = $NinePatchRect/ScrollContainer/VBoxContainer

var inventory: Dictionary = {}
var item_ui_scene: PackedScene = preload("res://scenes/item_ui.tscn")

func _ready() -> void:
	container.size.x = $NinePatchRect/ScrollContainer.size.x
	ui.visible = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory"):
		ui.visible = not ui.visible

func add_item(_name: String, texture: Texture2D) -> void:
	if inventory.has(_name):
		inventory[_name][1] += 1
		for item_ui: Control in container.get_children():
			if item_ui.item_name == _name:
				item_ui.set_count(inventory[_name][1])
	else:
		inventory[_name] = [texture, 1]
		var item_ui: Control = item_ui_scene.instantiate()
		item_ui.set_item_name(_name)
		item_ui.set_texture(texture)
		container.add_child(item_ui)
		item_ui.size.x = container.size.x
