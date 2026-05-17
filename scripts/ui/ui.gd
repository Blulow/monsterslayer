extends CanvasLayer

@onready var inventory_ui = $InventoryUI
@onready var gather_list = $GatherList
@onready var health = $Health
@onready var time = $Time

var first_spawn: bool = true
var progress: float = 0.5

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
	
	if first_spawn:
		if progress < 1:
			$MapTransition.set_instance_shader_parameter("progress", progress)
			progress += 0.01
		else:
			$MapTransition.visible = false
			first_spawn = false
