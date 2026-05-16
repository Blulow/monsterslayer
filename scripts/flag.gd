extends Area2D

var first_time: bool = true

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if first_time: 
		first_time = false 
		return
		
	if GameData.current_mission_id:
		MissionManager.check_mission()
