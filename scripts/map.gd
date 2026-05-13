extends Node2D

@export var world: Node2D
@export var player: Node2D

const MAP_WIDTH: int = 100
const MAP_HEIGHT: int = 100
const NOISE_THRESHOLD: float = 0.1
const TILE_STEP: int = 64

var noise: FastNoiseLite = FastNoiseLite.new()

var tile_scene: PackedScene = preload("res://scenes/tiles/space_rock.tscn")

var monsters: Dictionary[String, PackedScene] = {
	"ground_monster": preload("res://scenes/monsters/ground_monster.tscn"),
	"air_monster": preload("res://scenes/monsters/air_monster.tscn"),
	"star_monster": preload("res://scenes/monsters/star_monster.tscn"),
}

func _ready() -> void:
	noise.seed = randi()
	noise.frequency = 0.1
	
	spawn_tile_border()
	spawn_tiles(tile_scene, MAP_WIDTH, MAP_HEIGHT)
	spawn_monster(monsters["star_monster"], 5, 5, 0, 0)

func spawn_tile_border() -> void:
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(tile_scene, Vector2(i, -1) * TILE_STEP)
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(tile_scene, Vector2(i, MAP_HEIGHT) * TILE_STEP)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(tile_scene, Vector2(-1, i) * TILE_STEP)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(tile_scene, Vector2(MAP_WIDTH, i) * TILE_STEP)

func spawn_tiles(tile: PackedScene, width: int, height: int) -> void:
	for x in range(width):
		for y in range(height):
			if noise.get_noise_2d(x, y) > NOISE_THRESHOLD:
				spawn_tile(tile_scene, Vector2(x, y) * TILE_STEP)

func spawn_tile(tile: PackedScene, pos: Vector2) -> void:
	var t: Node2D = tile.instantiate()
	world.add_child(t)
	t.position = pos

func spawn_monster(monster: PackedScene, width: int, height: int, x: int, y: int) -> void:
	var pos: Vector2 = Vector2(randi_range(x, width), randi_range(y, height))
	var atts: int = 0
	while noise.get_noise_2d(pos.x, pos.y) > NOISE_THRESHOLD and atts <= 1000:
		pos = Vector2(randi_range(x, width), randi_range(y, height))
		atts += 1
	if atts > 1000:
		print("No available space, cannot spawn monster!")
	else:
		#while noise.get_noise_2d(pos.x, pos.y + 1) <= NOISE_THRESHOLD:
			#pos.y += 1
		var m: Node2D = monster.instantiate()
		m.position = pos * TILE_STEP
		m.world = world
		m.player = player
		world.add_child(m)
