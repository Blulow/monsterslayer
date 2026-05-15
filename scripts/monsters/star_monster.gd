extends Monster

const SHOOT_COOLDOWN: float = 1.0
const BULLET_SPEED: float = 300.0
const MIN_AGRO_DIST: float = 800.0

var bullet_scene: PackedScene = preload("res://scenes/bullets/star_bullet.tscn")
var shoot_timer: float = 0.0

func _ready() -> void:
	damage = 10

func _process(delta: float) -> void:
	if position.distance_to(player.position) > MIN_AGRO_DIST:
		return
	
	if shoot_timer < SHOOT_COOLDOWN:
		shoot_timer += delta
	else:
		shoot_timer = 0.0
		var axis_and_dir: Array = get_spawn_axis_and_dir()
		var count: int = randi_range(3, 7)
		for i in range(count):
			var pos: Vector2 = position + axis_and_dir[0] * randf_range(axis_and_dir[1], axis_and_dir[2])
			shoot(pos, axis_and_dir[3])

func shoot(pos: Vector2, dir: Vector2) -> void:
	var bullet: Bullet = bullet_scene.instantiate()
	bullet.position = pos
	bullet.rotation = atan2(dir.y, dir.x)
	bullet.direction = dir
	world.add_child(bullet)

func get_spawn_axis_and_dir() -> Array:
	$RayCast2D.rotation = get_angle_to(player.position)
	var left_dist: float = 640
	var right_dist: float = -640
	if $RayCast2D.is_colliding():
		left_dist = position.distance_to($RayCast2D.get_collision_point())
	$RayCast2D2.rotation = get_angle_to(player.position) + PI
	if $RayCast2D2.is_colliding():
		right_dist = -position.distance_to($RayCast2D2.get_collision_point())
	
	var axis: Vector2 = Vector2.from_angle($RayCast2D.rotation + PI/2)
	var min_dist: float = move_toward(left_dist, 0, 10)
	var max_dist: float = move_toward(right_dist, 0, 10)
	
	var dir: Vector2 = axis.rotated(-PI/2)
	
	return [axis, min_dist, max_dist, dir]
	
func get_data() -> Dictionary:
	save_data("world", "player", "position", "rotation", "shoot_timer")
	return data
	
