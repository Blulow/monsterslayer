extends Control

@export var item_name: String
@export var texture: Texture2D
@export var count: int

func set_texture(_texture: Texture2D) -> void:
	texture = _texture
	$Control/Texture.texture = _texture

func set_count(_count: int) -> void:
	count = _count
	$Control/Count.text = str(_count)

func set_item_name(_name: String) -> void:
	item_name = _name
	$Name.text = _name
