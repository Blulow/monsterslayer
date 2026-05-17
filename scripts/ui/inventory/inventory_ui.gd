extends Control

@export var player_inventory: bool = false
@export var gather_inventory: bool = false

@onready var ui = $NinePatchRect
@onready var container = $NinePatchRect/ScrollContainer/VBoxContainer
@onready var gather_ui = $GatherUI
@onready var time_label = $GatherUI/Time
@onready var health_label = $GatherUI/Health
@onready var order_label = $GatherUI/Order

var item_ui_scene: PackedScene = preload("res://scenes/item_ui.tscn")

func _ready() -> void:
	time_label.visible = false
	health_label.visible = false
	order_label.visible = false
	
	if player_inventory:
		Inventory.inventory_update.connect(_on_inventory_update)
	elif gather_inventory:
		MissionManager.mission_start.connect(_on_mission_start)

func _on_mission_start(items: Array[Item], time: float, health: float, item_order: Array[String]):
	time_label.visible = false
	health_label.visible = false
	order_label.visible = false
	
	var _items: Dictionary[String, Array] = {}
	
	if item_order:
		var index: int = 0
		for i in item_order:
			var texture: Texture2D = Inventory.item_textures[i]
			_items[i] = [texture, items[index].count]
			index += 1
	else:
		for i: Item in items:
			var texture: Texture2D = Inventory.item_textures[i.name]
			_items[i.name] = [texture, i.count]
	rerender_inventory(_items)
	
	if time:
		time_label.text = "UNDER " + str(int(time)) + " SECONDS"
		time_label.visible = true
	if health:
		health_label.text = "UNDER " + str(int(health)) + " DAMAGE"
		health_label.visible = true
	if item_order:
		order_label.visible = true

func _on_inventory_update(inventory: Dictionary) -> void:
	rerender_inventory(inventory)

func rerender_inventory(inventory: Dictionary) -> void:
	for e in container.get_children():
		e.queue_free()
	
	for _name in inventory:
		var texture = inventory[_name][0]
		var count = inventory[_name][1]
		
		var item_ui: Control = item_ui_scene.instantiate()
		item_ui.set_item_name(_name)
		item_ui.set_texture(texture)
		item_ui.set_count(count)
		container.add_child(item_ui)
		container.custom_minimum_size.y = (item_ui.size.y + 5) * len(inventory)
