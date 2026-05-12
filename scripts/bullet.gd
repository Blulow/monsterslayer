extends Area2D

var speed: float = 1200.0
var direction: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	position += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		$CollisionShape2D.disabled = true
		speed = 100
		$AnimatedSprite2D.play("fade")
		await $AnimatedSprite2D.animation_finished
		queue_free()
