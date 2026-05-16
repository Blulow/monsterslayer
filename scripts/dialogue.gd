extends Control

var dialogues: Dialogues = preload("res://assets/resources/dialogues.tres")

signal dialogue_show(dialogue_id)
signal dialogue_finish

func show_dialogue(dialogue_id: String):
	call_deferred("emit_signal", "dialogue_show", dialogues.dialogues[dialogue_id])
