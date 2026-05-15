extends StaticBody2D
class_name Tile

@export var world: Node2D
@export var player: Node2D
@export var break_time: float = 1.0
@export var pickable_scene: PackedScene = preload("res://scenes/pickables/pickable.tscn")

@onready var tile_break = $TileBreak

var chunk_pos: Vector2
var hit: bool = false
var hover: bool = false

var break_timer: float = 0.0
var broken: bool = false
signal broke(is_broken_by_player: bool)

func _ready() -> void:
	tile_break.speed_scale = 1 / break_time
	tile_break.visible = false

func _process(delta: float) -> void:
	if broken:
		break_block()
		return
	
	if hit:
		if break_timer < break_time:
			break_timer += delta
		else:
			broken = true
	else:
		break_timer = 0.0
	
	if hit:
		modulate = Color(1.0, 0.635, 0.579, 1.0)
	elif hover:
		modulate = Color(1.0, 1.0, 0.6, 1.0)
	else:
		modulate = Color(1, 1, 1)

func break_block() -> void:
	spawn_pickable(pickable_scene)
	if broken: broke.emit(true)
	else: broke.emit(false)
	queue_free()

func spawn_pickable(_pickable_scene: PackedScene):
	var pickable: Node2D = _pickable_scene.instantiate()
	pickable.position = position
	world.add_child(pickable)

func _on_mouse_detector_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if is_in_group("border_tile"): return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			tile_break.play("default")
			tile_break.visible = true
			hit = true
		else:
			tile_break.stop()
			tile_break.visible = false
			hit = false

func _on_mouse_detector_mouse_entered() -> void:
	if is_in_group("border_tile"): return
	hover = true

func _on_mouse_detector_mouse_exited() -> void:
	if is_in_group("border_tile"): return
	hover = false
	tile_break.stop()
	tile_break.visible = false
	hit = false
