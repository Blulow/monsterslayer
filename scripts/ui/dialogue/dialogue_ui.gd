extends Control

@onready var label = $NinePatchRect/Label

const TYPING_SPEED: float = 20.0

var typing: bool = false
var typed: bool = false
var skip_dialogue: bool = false
signal next_dialogue
var last: bool = false

func _ready() -> void:
	visible = false
	Dialogue.dialogue_show.connect(_on_dialogue_show)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("skip_dialogue"):
		if typing:
			skip_dialogue = true
		if typed:
			if last:
				Dialogue.dialogue_finish.emit()
				visible = false
			next_dialogue.emit()

func _on_dialogue_show(dialogue: DialogueResource):
	var dialogues: Array[String] = dialogue.dialogue
	get_tree().paused = true
	
	var index: int = 0
	for d in dialogues:
		if not index == 0: await next_dialogue
		visible = true
		typing = false
		typed = false
		skip_dialogue = false
		change_label(d, index == len(dialogues) - 1)
		index += 1

func change_label(text: String, _last: bool = false) -> void:
	label.text = text
	label.visible_characters = 0

	var total: int = text.length()

	while label.visible_characters < total:
		if skip_dialogue and typing: 
			label.visible_ratio = 1
			break
		
		if not typing: typing = true
		label.visible_characters += 1
		var char: String = text[label.visible_characters - 1]
		var delay: float = get_char_delay(char)
		await get_tree().create_timer(delay).timeout
	typed = true
	last = _last
	get_tree().paused = false

func get_char_delay(char: String) -> float:
	match char:
		" ":
			return 0.01
		".", "!", "?":
			return 0.35
		",":
			return 0.2
		"\n":
			return 0.1
		_:
			return 1.0 / TYPING_SPEED
