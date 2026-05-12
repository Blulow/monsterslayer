extends Node2D

@export var world: Node2D

const MAP_WIDTH: int = 100
const MAP_HEIGHT: int = 100
const NOISE_THRESHOLD: float = 0.1
const TILE_STEP: int = 64

var noise: FastNoiseLite = FastNoiseLite.new()

var tile_scene: PackedScene = preload("res://scenes/tiles/tile.tscn")

func _ready() -> void:
	noise.seed = randi()
	noise.frequency = 0.1
	
	spawn_tile_border()
	spawn_tiles(tile_scene, MAP_WIDTH, MAP_HEIGHT)

func spawn_tile_border() -> void:
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(tile_scene, Vector2(i, -1) * TILE_STEP)
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(tile_scene, Vector2(i, MAP_HEIGHT + 1) * TILE_STEP)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(tile_scene, Vector2(-1, i) * TILE_STEP)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(tile_scene, Vector2(MAP_WIDTH + 1, i) * TILE_STEP)

func spawn_tiles(tile: PackedScene, width: int, height: int) -> void:
	for x in range(width):
		for y in range(height):
			if noise.get_noise_2d(x, y) > NOISE_THRESHOLD:
				spawn_tile(tile_scene, Vector2(x, y) * TILE_STEP)

func spawn_tile(tile: PackedScene, pos: Vector2) -> void:
	var t: Node2D = tile.instantiate()
	world.add_child(t)
	t.position = pos
