extends Area2D
class_name Bullet

const IMPACT_FORCE: float = 1000.0
const PLAYER_IMPACT_FORCE: float = 100.0

@export var speed: float
var direction: Vector2

var id: String = generate_uuid()
var data: Dictionary[String, Variant] = {}

func _ready() -> void:
	add_to_group("entity")

func _process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		fade()
	elif body.is_in_group("player") and not self.is_in_group("player_bullet"):
		body.hit(1)
		body.velocity += direction * IMPACT_FORCE
		fade()
	elif self.is_in_group("player_bullet") and body.is_in_group("monster"):
		body.hit(1)
		body.velocity = direction * PLAYER_IMPACT_FORCE
		fade()

func fade() -> void:
	$CollisionShape2D.disabled = true
	speed = 0
	$AnimatedSprite2D.play("fade")
	await $AnimatedSprite2D.animation_finished
	queue_free()

func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var id = ""
	for i in range(16):
		id += "%02x" % rng.randi_range(0, 255)
	return id

func save_data(..._data: Array) -> void:
	for i: String in _data:
		if i in self:
			data[i] = get(i)

func get_data() -> Dictionary:
	save_data("position", "rotation", "direction")
	return data

func load_data(_data: Dictionary) -> void:
	for i: String in _data:
		data[i] = _data[i]
		if i in self:
			set(i, _data[i])
