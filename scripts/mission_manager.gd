extends Node2D

@onready var timer: Timer = $Timer

signal mission_start(items: Dictionary, time: float, health: float, order: Array[String])
signal mission_finish(mission_id: int)
signal mission_restart
signal map_transition(mission_id: int)
signal map_closed(mission_id: int)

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

var dialogues: Dictionary[int, String] = {
	1: "mission_dialogue_01",
	2: "mission_dialogue_02",
	3: "mission_dialogue_03",
	4: "mission_dialogue_04",
	5: "mission_dialogue_05",
	6: "mission_dialogue_06",
	7: "mission_dialogue_07",
	8: "mission_dialogue_07",
	9: "mission_dialogue_09",
	10: "mission_dialogue_09",
}

func init() -> void:
	mission_finish.connect(_on_mission_finish)
	mission_restart.connect(_on_mission_restart)
	Dialogue.show_dialogue(dialogues[1])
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
	var next_mission_id: int = mission_id + 1
	call_deferred("emit_signal", "map_transition", next_mission_id)
	await MissionManager.map_closed
	
	if next_mission_id > 10:
		get_tree().change_scene_to_file("res://scenes/ending.tscn")
		return
	
	if missions.has(next_mission_id):
		Dialogue.show_dialogue(dialogues[next_mission_id])
		await Dialogue.dialogue_finish
		start_mission(next_mission_id)

func _on_mission_restart() -> void:
	call_deferred("emit_signal", "map_transition", GameData.current_mission_id)
	
	Dialogue.show_dialogue("restart")
	await Dialogue.dialogue_finish
	
	await MissionManager.map_closed
	start_mission(GameData.current_mission_id)
