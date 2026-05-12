extends Area2D

@export var world: Node2D

const SHOOT_COOLDOWN: float = 1.0

var bullet_scene: PackedScene = preload("res://scenes/monster_bullet.tscn")
var shoot_timer: float = 0.0

func _process(delta: float) -> void:
	if shoot_timer < SHOOT_COOLDOWN:
		shoot_timer += delta
	else:
		shoot_timer = 0.0
		shoot()

func shoot() -> void:
	var count: int = randi_range(3, 6)
	for i in range(count):
		var bullet: Bullet = bullet_scene.instantiate()
		bullet.position = position
		bullet.rotation = TAU / count * i
		bullet.direction = Vector2.RIGHT.rotated(bullet.rotation)
		world.add_child(bullet)
