extends Monster

const SHOOT_COOLDOWN: float = 1.0
const SPEED = 300.0

var bullet_scene: PackedScene = preload("res://scenes/bullets/monster_bullet.tscn")
var shoot_timer: float = 0.0

var rot_dir: float = 1.0
var first_collided: bool = false

func _ready() -> void:
	damage = 5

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

func move(delta: float) -> void:
	if not first_collided:
		velocity += Vector2(randf(), randf()) * SPEED * delta
	rotation += rot_dir * delta

	var collision = move_and_collide(velocity * delta)
	if collision:
		first_collided = true
		rot_dir = -1.0 if randf() > 0.5 else 1.0
		velocity = velocity.bounce(collision.get_normal())

func get_data() -> Dictionary:
	save_data("world", "player", "position", "rotation", "shoot_timer", "rot_dir", "first_collided")
	return data
