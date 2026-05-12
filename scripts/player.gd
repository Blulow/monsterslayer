extends CharacterBody2D

const SPEED: float = 400.0
const JUMP_VELOCITY: float = -600.0
const GRAVITY: float = 980
const COYOTE_TIME: float = 0.2

var coyote_timer: float = 0.0
var jumped: bool = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += Vector2.ONE * GRAVITY * delta
		coyote_timer += delta
	else:
		jumped = false
		coyote_timer = 0

	if Input.is_action_just_pressed("ui_up") and not jumped:
		if is_on_floor() or coyote_timer < COYOTE_TIME:
			velocity.y = JUMP_VELOCITY
			jumped = true
	
	if Input.is_action_just_released("ui_up") and velocity.y < 0:
		velocity.y = 0

	var direction: float = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
