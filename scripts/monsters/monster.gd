extends CharacterBody2D
class_name Monster

@export var world: Node2D
@export var player: Node2D
@export var health: float
@export var damage: float
@export var monster_piece_scene: PackedScene

const IMPACT_FORCE: float = 2000.0

var id: String = generate_uuid()
var data: Dictionary[String, Variant] = {}

func _ready() -> void:
	add_to_group("entity")
	add_to_group("monster")

func _physics_process(delta: float) -> void:
	move(delta)

func move(delta: float) -> void:
	pass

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
	return data

func load_data(_data: Dictionary) -> void:
	for i: String in _data:
		data[i] = _data[i]
		if i in self:
			set(i, _data[i])

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.hit(damage)
		body.velocity += (body.position - position).normalized() * IMPACT_FORCE

func hit(amount: float):
	health -= amount
	if health < 0:
		var monster_piece: Pickable = monster_piece_scene.instantiate()
		world.add_child(monster_piece)
		monster_piece.position = position
		queue_free()
