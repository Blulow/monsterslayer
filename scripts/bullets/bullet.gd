extends Area2D
class_name Bullet

var speed: float
var direction: Vector2

func _process(delta: float) -> void:
	position += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		fade()

func fade() -> void:
	$CollisionShape2D.disabled = true
	speed = 0
	$AnimatedSprite2D.play("fade")
	await $AnimatedSprite2D.animation_finished
	queue_free()
