extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if body.first_spawn:
		body.first_spawn = false
		return
		
	if GameData.current_mission_id:
		if MissionManager.check_mission():
			MissionManager.call_deferred("emit_signal", "mission_finish", GameData.current_mission_id)
		else:
			MissionManager.call_deferred("emit_signal", "mission_restart")
