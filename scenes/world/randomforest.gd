extends Node2D


@export var size: Vector2i = Vector2i(10, 10)

@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var trees: TileMapLayer = $Trees

var ground_tiles = {
	"ground": Vector2i(1, 1)
}

var tree_tiles = {
	"small_tree": Vector2i(0, 0),
	"big_tree": Vector2i(1, 0),
	"apple_tree": Vector2i(3, 0)
}


func _ready() -> void:
	for x in range(-1, size.x + 2, 1):
		water.set_cell(Vector2i(x, -1), 0, Vector2i(0, 0))
		water.set_cell(Vector2i(x, size.y+1), 0, Vector2i(0, 0))
	for y in range(-1, size.x + 2, 1):
		water.set_cell(Vector2i(-1, y), 0, Vector2i(0, 0))
		water.set_cell(Vector2i(size.x+1, y), 0, Vector2i(0, 0))
		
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
