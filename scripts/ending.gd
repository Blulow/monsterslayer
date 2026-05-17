extends Node2D

const TRANSITION_SPEED: float = 0.01
var progress: float = 0.5

func _ready() -> void:
	$CanvasLayer/MapTransition.progress = 0.5
	$CanvasLayer/MapTransition.visible = true

func _process(delta: float) -> void:
	if progress < 1.0:
		print($CanvasLayer/MapTransition.get_instance_shader_parameter("progress"))
		$CanvasLayer/MapTransition.set_instance_shader_parameter("progress", progress)
		progress += TRANSITION_SPEED
	else:
		$CanvasLayer/MapTransition.visible = false
