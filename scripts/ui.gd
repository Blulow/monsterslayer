extends CanvasLayer

@onready var inventory_ui = $InventoryUI
@onready var health = $Health
@onready var time = $Time

func _ready() -> void:
	health.text = "Health: " + str(int(GameData.health))
	inventory_ui.visible = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory"):
		inventory_ui.visible = not inventory_ui.visible
	
	time.text = "Elapsed Time: " + str(int(GameData.time))
