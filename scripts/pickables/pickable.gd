extends Area2D
class_name Pickable

@export var inventory: Control
@export var texture: Texture2D
@export var item_name: String = "Item"

func _ready() -> void:
	if texture:
		$Sprite2D.texture = texture

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		inventory.add_item(item_name, texture)
		queue_free()
