extends Node2D

@onready var timer: Timer = $Timer

signal mission_start(items: Dictionary, time: float, health: float, order: Array[String])
signal mission_finish(mission_id: int)

var missions: Dictionary[int, Resource] = {
	1: preload("res://assets/resources/missions/mission_01.tres"),
	2: preload("res://assets/resources/missions/mission_02.tres"),
	3: preload("res://assets/resources/missions/mission_03.tres"),
	4: preload("res://assets/resources/missions/mission_04.tres"),
	5: preload("res://assets/resources/missions/mission_05.tres"),
	6: preload("res://assets/resources/missions/mission_06.tres"),
	7: preload("res://assets/resources/missions/mission_07.tres"),
	8: preload("res://assets/resources/missions/mission_08.tres"),
	9: preload("res://assets/resources/missions/mission_09.tres"),
	10: preload("res://assets/resources/missions/mission_10.tres"),
}

func _ready() -> void:
	Dialogue.show_dialogue("mission_dialogue_01")
	await Dialogue.dialogue_finish
	start_mission(1)

func start_mission(mission_id: int) -> void:
	GameData.current_mission_id = mission_id
	
	var mission_data: Array = get_mission()
	
	call_deferred("emit_signal", "mission_start", mission_data[0], mission_data[1], mission_data[2], mission_data[3])

func get_mission() -> Array:
	var mission: Mission = missions[GameData.current_mission_id]
	
	var items: Array[Item]
	var time: float
	var health: float
	var order: Array[String]
	for condition: MissionCondition in mission.conditions:
		match condition.type:
			MissionCondition.MissionConditionType.ITEM:
				items = condition.config.items
			MissionCondition.MissionConditionType.TIME:
				time = condition.config.time
			MissionCondition.MissionConditionType.HEALTH:
				health = condition.config.health
			MissionCondition.MissionConditionType.ORDER:
				order = condition.config.item_order
	
	return [items, time, health, order]

func check_mission() -> bool:
	var mission: Mission = missions[GameData.current_mission_id]
	var met: Array[bool]
	met.resize(len(mission.conditions))
	met.fill(false)
	
	var i: int = 0
	for condition: MissionCondition in mission.conditions:
		match condition.type:
			MissionCondition.MissionConditionType.ITEM:
				met[i] = check_item(condition.config)
			MissionCondition.MissionConditionType.TIME:
				met[i] = check_time(condition.config)
			MissionCondition.MissionConditionType.HEALTH:
				met[i] = check_health(condition.config)
			MissionCondition.MissionConditionType.ORDER:
				met[i] = check_order(condition.config)
		i += 1
	
	var valid: bool = met.all(func(e): return e == true)
	if valid:
		call_deferred("emit_signal", "mission_finish", GameData.current_mission_id)
	return valid

func check_item(config: ItemConditionConfig, order: bool = false) -> bool:
	for item: Item in config.items:
		if not Inventory.inventory.has(item.name):
			return false
		if Inventory.inventory[item.name][1] < item.count:
			return false
	
	return true

func check_time(config: TimeConditionConfig):
	if GameData.time > config.time:
		return false
	return true
	
func check_health(config: HealthConditionConfig):
	if GameData.MAX_HEALTH - GameData.health > config.health:
		return false
	return true

func check_order(config: OrderConditionConfig) -> bool:
	var j: int = 0
	for i in Inventory.inventory:
		if j < len(config.item_order):
			if i == config.item_order[j]:
				j += 1
	return j == len(config.item_order)

func _on_mission_finish(mission_id: int) -> void:
	if missions.has(mission_id + 1):
		Dialogue.show_dialogue("mission_dialogue_01")
		await Dialogue.dialogue_finish
		start_mission(1)
