extends CanvasLayer

@onready var inventory_ui = $InventoryUI
@onready var gather_list = $GatherList
@onready var health = $Health
@onready var time = $Time

func _ready() -> void:
	health.text = "Health: " + str(int(GameData.health))
	inventory_ui.visible = false
	gather_list.visible = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory"):
		inventory_ui.visible = not inventory_ui.visible
	if Input.is_action_just_pressed("gather"):
		gather_list.visible = not gather_list.visible
	
	time.text = "Elapsed Time: " + str(int(GameData.time))
