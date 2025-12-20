extends Node2D

@export var complexity: float = 0.75
@export var density: float = 0.75
@export var size: Vector2i = Vector2i(10, 10)

@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var teleport = $Teleport

var map: Array = []

func _place_character(character: CharacterBody2D):
	while true:
		var x = randi_range(0, size.x)
		var y = randi_range(0, size.y)
		var pos = Vector2i(x, y)
		var tile = ground.get_cell_atlas_coords(pos)
		if tile != Vector2i(-1, -1):
			character.global_position = ground.map_to_local(pos)
			break


func _place_teleport(teleport: Node2D):
	while true:
		var x = randi_range(0, size.x)
		var y = randi_range(0, size.y)
		var pos = Vector2i(x, y)
		var tile = ground.get_cell_atlas_coords(pos)
		
		var pos_under = Vector2i(x, y - 1)
		var tile_under = ground.get_cell_atlas_coords(pos_under)
		
		if tile != Vector2i(-1, -1) and tile_under != Vector2i(-1, -1):
			teleport.global_position = ground.map_to_local(pos)
			break


func _ready() -> void:
	if size.x % 2 == 0:
		size.x += 1
		
	if size.y % 2 == 0:
		size.y += 1
		
	map = _gen_map()
	_draw_map(map)
	_place_teleport(teleport)
	
	
func _draw_map(map) -> void:
	for y in size.y:
		for x in size.x:
			if map[y][x] == 0:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(1, 1))
			else:
				water.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	
	
func _gen_map():
	var map: Array[Array]
	
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x] = 0
			
	
	var scaled_density = floor(density * floor(size.x / 2) * floor(size.y / 2))
	var scaled_complexity = floor(complexity * 5 * (size.x + size.y))
	
	for i in scaled_density:
		var x = randi_range(0, floor(size.x / 2)) * 2 + 1
		var y = randi_range(0, floor(size.y / 2)) * 2 + 1
		
		if x < size.x and y < size.y:
			map[y][x] = 1
		
			for j in scaled_complexity:
				var neighbours = []
				
				if x > 2:
					neighbours.append([y, x-2])
				if x < size.x - 2:
					neighbours.append([y, x+2])
				if y > 2:
					neighbours.append([y - 2, x])
				if y < size.y - 2:
					neighbours.append([y + 2, x])
				if neighbours.size() > 0:
					var yx = neighbours[randi_range(0, neighbours.size() - 1)]
					var yn = yx[0]
					var xn = yx[1]
					
					if map[yn][xn] == 0:
						map[yn][xn] = 1
						map[yn + floor((y - yn) /2)][xn + floor((x-xn) / 2)] = 1
						x = xn
						y = yn
	
	return map
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_LEFT:
			var mouse_position = get_global_mouse_position()
			var tile_pos = ground.local_to_map(mouse_position)
			var tile = ground.get_cell_atlas_coords(tile_pos)
			
			if tile != Vector2i(-1, -1):
				var nav = get_world_2d().navigation_map
				var character_position = GameWorld.player.global_position
				var path = NavigationServer2D.map_get_path(
					nav, 
					character_position, 
					mouse_position, 
					false)
				
				var new_path = []
				
				
				for p in path:
					new_path.append(ground.map_to_local(ground.local_to_map(p)))
				
				GameWorld.player.set_path(new_path)
			#print(tile)
