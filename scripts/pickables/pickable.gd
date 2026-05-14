extends Area2D
class_name Pickable

@export var texture: Texture2D
@export var item_name: String = "Item"

signal picked(texture: Texture2D, name: String)

func _ready() -> void:
	if texture:
		$Sprite2D.texture = texture

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		picked.emit(texture, name)
		queue_free()
