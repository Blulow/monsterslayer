extends StaticBody2D
class_name Tile

var chunk_pos: Vector2
var hit: bool = false
var hover: bool = false

func _process(delta: float) -> void:
	if hit:
		modulate = Color(1, 0, 0)
	elif hover:
		modulate = Color(1, 1, 0)
	else:
		modulate = Color(1, 1, 1)

func _on_mouse_detector_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			hit = true
		else:
			hit = false

func _on_mouse_detector_mouse_entered() -> void:
	hover = true

func _on_mouse_detector_mouse_exited() -> void:
	hover = false
	hit = false
