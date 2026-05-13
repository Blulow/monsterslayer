extends StaticBody2D
class_name Tile

#func _on_mouse_detector_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	#print(event)
	#if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		#if event.pressed:
			#print("click")
