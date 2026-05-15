extends Node2D

@onready var timer: Timer = $Timer

var missions: Dictionary[int, Resource] = {
	1: preload("res://assets/resources/missions/mission_01.tres")
}

func _ready() -> void:
	start_mission(1)

func start_mission(mission_id: int) -> void:
	GameData.current_mission_id = mission_id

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
		i += 1
	
	return met.all(func(e): return e == true)

func check_item(config: ItemConditionConfig) -> bool:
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
