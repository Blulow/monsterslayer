extends Resource
class_name MissionCondition

enum MissionConditionType {
	ITEM,
	TIME,
	HEALTH,
	ORDER
}

@export var type: MissionConditionType
@export var config: MissionConditionConfig
