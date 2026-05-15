extends Monster

@onready var ground_check = $GroundCheck
@onready var stair_check = $StairCheck
@onready var wall_check = $WallCheck

const SHOOT_COOLDOWN: float = 0.5
const SPEED: float = 400.0
const GRAVITY: float = 980.0
const JUMP_VELOCITY: float = -400.0
const MIN_AGRO_DIST: float = 800.0

var bullet_scene: PackedScene = preload("res://scenes/bullets/monster_bullet.tscn")
var shoot_timer: float = 0.0

var move_cooldown: float = randf_range(0, 2)
var move_timer: float = 0.0
var moving: bool = false
var dir: float = 0.0
var last_pos: Vector2
var move_dist: float
var left: bool = false

func _ready() -> void:
	damage = 10

func _process(delta: float) -> void:
	if position.distance_to(player.position) > MIN_AGRO_DIST:
		return
	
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
	super(delta)
	
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if not moving:
		if move_timer < move_cooldown:
			move_timer += delta
			dir = 0.0
		else:
			move_dist = randf_range(3, 7) * 64
			last_pos = position
			move_timer = 0.0
			move_cooldown = randf_range(0, 2)
			dir = -1.0 if randf() > 0.5 else 1.0
			moving = true
	
	if dir:
		velocity.x = dir * SPEED
		left = dir < 0
		$Sprite2D.flip_h = left
		ground_check.position.x = -33 if left else 33
		stair_check.target_position.x = -30 if left else 30
		wall_check.target_position.x = -30 if left else 30
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if not ground_check.is_colliding() or stair_check.is_colliding():
		moving = false
	
	if wall_check.is_colliding() and not stair_check.is_colliding() and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	if last_pos.distance_to(position) > move_dist:
		moving = false
	
	move_and_slide()

func get_data() -> Dictionary:
	save_data("world", "player", "position", "rotation", "shoot_timer",
	"move_cooldown", "move_timer", "moving", "dir", "last_pos", "left")
	return data
