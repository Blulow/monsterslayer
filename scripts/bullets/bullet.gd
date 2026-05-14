extends Area2D
class_name Bullet

var speed: float
var direction: Vector2

var id: String = generate_uuid()
var data: Dictionary[String, Variant] = {}

func _ready() -> void:
	add_to_group("entity")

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
