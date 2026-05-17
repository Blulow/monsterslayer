extends Node2D

var fade: bool = false
var progress: float = 0

func _ready() -> void:
	Dialogue.show_dialogue("intro")
	await Dialogue.dialogue_finish
	fade = true

func _process(delta: float) -> void:
	if not fade: return
	
	if progress < 0.5:
		$CanvasLayer/MapTransition.set_instance_shader_parameter("progress", progress)
		progress += 0.01
	else:
		get_tree().change_scene_to_file("res://scenes/game.tscn")
