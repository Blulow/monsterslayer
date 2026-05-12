extends CharacterBody2D

@export var world: Node2D

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var hand: Sprite2D = $Hand
@onready var gun_tip: Node2D = $Hand/GunTip

const SPEED: float = 400.0
const JUMP_VELOCITY: float = -600.0
const GRAVITY: float = 980
const COYOTE_TIME: float = 0.2
const SHOOT_COOLDOWN: float = 0.2

var coyote_timer: float = 0.0
var jumped: bool = false

var walking: bool = false
var shooting: bool = false
var climbing: bool = false
var moving: bool = false
var jumping: bool = false
var left: bool = false

var bullet_scene: PackedScene = preload("res://scenes/player_bullet.tscn")
var shoot_timer: float = 0.0

func _process(delta: float) -> void:
	var relVec = get_global_mouse_position() - hand.global_position
	hand.rotation = atan2(relVec.y, relVec.x) + (PI if left else 0)
	
	shooting = false
	if Input.is_action_pressed("shoot"):
		if shoot_timer < SHOOT_COOLDOWN:
			shoot_timer += delta
		else:
			shoot_timer = 0.0
			shoot()
		shooting = true
	
	if climbing:
		if velocity:
			sprite.play("climb")
		else: sprite.pause()
	elif jumping:
		sprite.play("jump")
	elif walking:
		sprite.play("walk")
	else: 
		sprite.play("idle")

func _physics_process(delta: float) -> void:
	if not is_on_floor() and not is_on_wall():
		coyote_timer += delta
		velocity += Vector2.ONE * GRAVITY * delta
		jumping = true
	else:
		jumped = false
		coyote_timer = 0
		jumping = false

	if Input.is_action_just_pressed("jump") and not jumped:
		if is_on_floor() or is_on_wall() or coyote_timer < COYOTE_TIME:
			velocity.y = JUMP_VELOCITY
			jumped = true
	
	if Input.is_action_pressed("down") and is_on_wall():
		velocity.y = SPEED * 0.4
	
	if is_on_wall():
		climbing = true
	else: climbing = false
	
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y = 0

	var direction: float = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		left = true if velocity.x < 0 else false
		sprite.flip_h = left
		hand.flip_h = left
		hand.offset.x = -6 if left else 6
		gun_tip.position.x = -13 if left else 13
		walking = true
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		walking = false

	move_and_slide()

func shoot() -> void:
	var bullet: Node2D = bullet_scene.instantiate()
	world.add_child(bullet)
	bullet.position = gun_tip.global_position
	bullet.rotation = hand.rotation + (PI if left else 0)
	bullet.direction = Vector2.RIGHT.rotated(bullet.rotation)
