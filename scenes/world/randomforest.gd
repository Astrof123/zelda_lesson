extends Node2D

enum RandomType {Random, Perlin}

@export var size: Vector2i = Vector2i(10, 10)
@export var random_type: RandomType = RandomType.Random
@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var trees: TileMapLayer = $Trees

@export var threshold = 6;

var ground_tiles = {
	"ground": Vector2i(1, 1)
}

var tree_tiles = {
	"small_tree": Vector2i(0, 0),
	"big_tree": Vector2i(1, 0),
	"apple_tree": Vector2i(3, 0)
}


func _place_character(character: CharacterBody2D):
	while true:
		var x = randi_range(0, size.x)
		var y = randi_range(0, size.y)
		var pos = Vector2i(x, y)
		var tile = ground.get_cell_atlas_coords(pos)
		
		if tile != Vector2i(-1, -1):
			character.global_position = ground.map_to_local(pos)
			break

func _ready() -> void:
	for x in range(-1, size.x + 2, 1):
		water.set_cell(Vector2i(x, -1), 0, Vector2i(0, 0))
		water.set_cell(Vector2i(x, size.y+1), 0, Vector2i(0, 0))
	for y in range(-1, size.x + 2, 1):
		water.set_cell(Vector2i(-1, y), 0, Vector2i(0, 0))
		water.set_cell(Vector2i(size.x+1, y), 0, Vector2i(0, 0))
		
	match random_type:
		RandomType.Random:
			_random()
		RandomType.Perlin:
			_perlin()


func _random():
	for x in size.x + 1:
		for y in size.y + 1:
			var tile: Vector2i = Vector2i(-1, -1)
			var tile_pos = Vector2i(x, y)
			if randf() < 0.8:
				tile = ground_tiles["ground"]
			
			if tile != Vector2i(-1, -1):
				ground.set_cell(tile_pos, 0, tile)
				if randf() < 0.1:
					var tree_types: Array = tree_tiles.keys()
					var tree_type = randi_range(0, tree_tiles.size()-1)
					var tree = tree_tiles[tree_types[tree_type]]
					trees.set_cell(tile_pos, 0, tree)
			else:
				water.set_cell(tile_pos, 0, Vector2i(0, 0))


func flood_fill_with_size(map, directions, pos: Vector2i, label: int) -> int:
	if pos.x < 0 or pos.x >= map[0].size() or pos.y < 0 or pos.y >= map.size():
		return 0
	
	if map[pos.y][pos.x] != -1:
		return 0
	
	map[pos.y][pos.x] = label
	var size = 1
	
	for direction in directions:
		var neighbor_pos = pos + direction
		size += flood_fill_with_size(map, directions, neighbor_pos, label)
	
	return size

func _perlin():
	var noise = FastNoiseLite.new()
	
	noise.frequency = 0.05
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 3
	noise.fractal_lacunarity = 2
	noise.fractal_gain = 1
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	
	var map: Array[Array]
	for y in size.y + 1:
		map.append([])
		map[y].resize(size.x + 1)
		
		for x in size.x + 1:
			map[y][x] = 0
	
	for x in size.x + 1:
		for y in size.y + 1:
			var val = noise.get_noise_2d(x, y)
			
			if val > 0:
				map[y][x] = 1
	
	for x in size.x + 1:
		for y in size.y + 1:
			if map[y][x] == 1:
				map[y][x] = -1
	
	var current_label = 0
	
	var directions = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1) 
	]
	
	var object_sizes = {}
	
	for y in range(map.size()):
		for x in range(map[y].size()):
			if map[y][x] == -1:
				current_label += 1
				var object_size = flood_fill_with_size(map, directions, Vector2i(x, y), current_label)
				object_sizes[current_label] = object_size
	
	print("Найдено объектов: ", current_label)
	
	var small_islands_count = 0
	for label in object_sizes.keys():
		if object_sizes[label] < threshold:
			small_islands_count += 1
			for y in range(map.size()):
				for x in range(map[y].size()):
					if map[y][x] == label:
						map[y][x] = 0
	
	print("Удалено маленьких островов (<6 клеток): ", small_islands_count)
	print("Осталось объектов: ", current_label - small_islands_count)
	
	for x in size.x + 1:
		for y in size.y + 1:
			var tile_pos = Vector2i(x, y)
			if map[y][x] > 0:
				ground.set_cell(tile_pos, 0, ground_tiles["ground"])
			else:
				water.set_cell(tile_pos, 0, Vector2i(0, 0))
				
				
