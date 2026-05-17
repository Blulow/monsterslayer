extends CharacterBody2D

@export var world: Node2D
@export var health_label: Label

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var hand: Sprite2D = $Hand
@onready var gun_tip: Node2D = $Hand/GunTip
@onready var push_area: Area2D = $PushArea

const SPEED: float = 400.0
const JUMP_VELOCITY: float = -600.0
const GRAVITY: float = 980
const COYOTE_TIME: float = 0.2
const SHOOT_COOLDOWN: float = 0.2
const PUSH_FORCE: float = 100.0

var coyote_timer: float = 0.0
var jumped: bool = false

var walking: bool = false
var shooting: bool = false
var climbing: bool = false
var moving: bool = false
var jumping: bool = false
var left: bool = false

var bullet_scene: PackedScene = preload("res://scenes/bullets/player_bullet.tscn")
var shoot_timer: float = 0.0

var bonk: bool = false

signal died
var first_spawn: bool = true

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
		velocity.y += GRAVITY * delta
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
		left = velocity.x < 0
		sprite.flip_h = left
		hand.flip_h = left
		hand.offset.x = -6 if left else 6
		gun_tip.position.x = -13 if left else 13
		walking = true
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		walking = false

	move_and_slide()
	
	for body in push_area.get_overlapping_bodies():
		if body is RigidBody2D and body.is_in_group("chair"):
			var push_dir: Vector2 = (body.position - position).normalized()
			var push_angle: float = atan2(push_dir.y, push_dir.x)
			if push_angle > -PI/2 - PI/8 and push_angle < -PI/2 + PI/8:
				if not bonk:
					hit(10)
					bonk = true
			body.apply_impulse(push_dir * PUSH_FORCE)

func shoot() -> void:
	var bullet: Node2D = bullet_scene.instantiate()
	world.add_child(bullet)
	bullet.position = gun_tip.global_position
	bullet.rotation = hand.rotation + (PI if left else 0)
	bullet.direction = Vector2.RIGHT.rotated(bullet.rotation)

func _on_push_area_body_exited(body: Node2D) -> void:
	bonk = false

func hit(amount: float):
	GameData.health -= amount
	
	if GameData.health <= 0:
		first_spawn = true
		call_deferred("emit_signal", "died")
		GameData.health = GameData.MAX_HEALTH
		GameData.death_count += 1
	
	health_label.text = "Health: " + str(int(GameData.health))
