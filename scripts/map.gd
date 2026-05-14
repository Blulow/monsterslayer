extends Node2D

@export var world: Node2D
@export var player: Node2D
@export var inventory: Control

const MAP_WIDTH: int = 64
const MAP_HEIGHT: int = 64
const NOISE_THRESHOLD: float = 0.1
const TILE_SIZE: int = 64
const CHUNK_SIZE: int = 16
const CHUNK_LOAD_DISTANCE: float = CHUNK_SIZE * TILE_SIZE * 2

var tile_scene: PackedScene = preload("res://scenes/tiles/calaminite_ore.tscn")
var ores: Dictionary[String, PackedScene] = {
	"calaminite_ore": preload("res://scenes/tiles/calaminite_ore.tscn"),
	"tenmanite_ore": preload("res://scenes/tiles/tenmanite_ore.tscn"),
	"chair_ore": preload("res://scenes/tiles/chair_ore.tscn"),
}
var monsters: Dictionary[String, PackedScene] = {
	"ground_monster": preload("res://scenes/monsters/ground_monster.tscn"),
	"air_monster": preload("res://scenes/monsters/air_monster.tscn"),
	"star_monster": preload("res://scenes/monsters/star_monster.tscn"),
}

var noise: FastNoiseLite = FastNoiseLite.new()
var map: Array
var loaded_chunks: Dictionary = {}
var unloaded_entities: Dictionary = {}

func _ready() -> void:
	noise.seed = randi()
	noise.frequency = 0.1
	
	map = generate_map()
	
	spawn_tile_border()
	#spawn_tiles(tile_scene, MAP_WIDTH, MAP_HEIGHT)
	spawn_monster(monsters["star_monster"], 5, 5, 20, 20)

func _process(delta: float) -> void:
	for y in range(MAP_HEIGHT / CHUNK_SIZE):
		for x in range(MAP_WIDTH / CHUNK_SIZE):
			var chunk_pos = Vector2(x, y) * CHUNK_SIZE
			var chunk_center_pos: Vector2 = Vector2(x + 0.5, y + 0.5) * CHUNK_SIZE * TILE_SIZE
			if chunk_center_pos.distance_to(player.position) < CHUNK_LOAD_DISTANCE:
				if not loaded_chunks.has(chunk_pos):
					spawn_chunk(get_chunk_tiles(map[y][x]), chunk_pos)
			else:
				if loaded_chunks.has(chunk_pos):
					unload_chunk(chunk_pos)
	
	var viewport: Rect2 = Rect2(player.position - get_viewport_rect().size / 2, get_viewport_rect().size)
	for entity: Node2D in world.get_children():
		if entity.is_in_group("entity"):
			if not viewport.has_point(entity.position):
				if not unloaded_entities.has(entity.id):
					unloaded_entities[entity.id] = get_entity_data(entity)
					entity.queue_free()

	for id: String in unloaded_entities:
		if viewport.has_point(unloaded_entities[id]["data"]["position"]):
			load_entity_from_data(unloaded_entities[id])
			unloaded_entities.erase(id)

func generate_map() -> Array:
	var map: Array
	for y in range(MAP_HEIGHT / CHUNK_SIZE):
		var map_row: Array
		for x in range(MAP_WIDTH / CHUNK_SIZE):
			var chunk: Array = generate_map_chunk(Vector2(x, y))
			map_row.append(chunk)
		map.append(map_row)
	
	return map

func generate_map_chunk(pos: Vector2) -> Array:
	var chunk: Array
	var _tiles: Array
	for y in range(CHUNK_SIZE):
		var chunk_row: Array[bool]
		for x in range(CHUNK_SIZE):
			chunk_row.append(noise.get_noise_2d(pos.x * CHUNK_SIZE + x, pos.y * CHUNK_SIZE + y) > NOISE_THRESHOLD)
		chunk.append(chunk_row)
	
	return chunk

func spawn_tile_border() -> void:
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(get_tile(tile_scene), Vector2(i, -1) * TILE_SIZE)
	for i in range(-1, MAP_WIDTH + 1):
		spawn_tile(get_tile(tile_scene), Vector2(i, MAP_HEIGHT) * TILE_SIZE)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(get_tile(tile_scene), Vector2(-1, i) * TILE_SIZE)
	for i in range(0, MAP_HEIGHT):
		spawn_tile(get_tile(tile_scene), Vector2(MAP_WIDTH, i) * TILE_SIZE)

func spawn_chunk(chunk: Array, pos: Vector2) -> void:
	for y in len(chunk):
		for x in len(chunk[y]):
			if chunk[y][x]:
				spawn_tile(chunk[y][x], Vector2(x + pos.x, y + pos.y) * TILE_SIZE)
	loaded_chunks[pos] = chunk

func get_chunk_tiles(chunk: Array) -> Array:
	var chunk_tiles: Array
	for y in len(chunk):
		var chunk_tiles_row: Array
		for x in len(chunk[y]):
			if chunk[y][x]:
				var tile: Node2D = get_tile(tile_scene)
				chunk_tiles_row.append(tile)
			else:
				chunk_tiles_row.append(null)
		chunk_tiles.append(chunk_tiles_row)
	
	return chunk_tiles

func unload_chunk(pos: Vector2) -> void:
	var chunk: Array = loaded_chunks[pos]
	for y in len(chunk):
		for x in len(chunk[y]):
			if chunk[y][x]:
				unload_tile(chunk[y][x])
	loaded_chunks.erase(pos)

func get_tile(tile: PackedScene) -> Node2D:
	var t: Node2D = tile.instantiate()
	return tile.instantiate()

func spawn_tile(tile: Node2D, pos: Vector2) -> void:
	world.add_child(tile)
	tile.position = pos
	tile.world = world
	tile.inventory = inventory

func unload_tile(tile: Node2D) -> void:
	tile.queue_free()

func get_entity_data(entity: Node2D) -> Dictionary:
	var entity_data: Dictionary

	var entity_scene: PackedScene = get_packed_scene_from_node(entity)
	entity_data["scene"] = entity_scene
	entity_data["data"] = entity.get_data()
	
	return entity_data

func load_entity_from_data(data: Dictionary):
	var entity_scene: PackedScene = data["scene"]
	var entity: Node2D = entity_scene.instantiate()
	if entity.has_method("load_data"):
		entity.load_data(data["data"])
	world.add_child(entity)

func get_packed_scene_from_node(root_node: Node) -> PackedScene:
	for child in root_node.get_children():
		child.owner = root_node
		
	var new_scene = PackedScene.new()
	var result = new_scene.pack(root_node)
	
	if result == OK:
		return new_scene
	return null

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
		m.position = pos * TILE_SIZE
		m.world = world
		m.player = player
		world.add_child(m)
