extends Area2D

const IMPACT_FORCE: float = 5000.0
const SPEED: float = 700.0

var direction: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	if direction.x < 0:
		$Sprite2D.rotation = PI
		$Sprite2D.flip_h = true
	position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hit(10)
		body.velocity += (body.position - position).normalized() * IMPACT_FORCE
