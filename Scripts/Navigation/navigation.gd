extends Node

@onready var flood_fill: Node = $FloodFill
@onready var astar_pathfinder: Node = $AstarPathfinder


func load_navigation(tile_map_layer: TileMapLayer, all_forces: Array[Force]):
	flood_fill.load_navigation(tile_map_layer, all_forces)
	astar_pathfinder.load_navigation(tile_map_layer)

# flood fill, start at character
func navigation_character_movement(moving_character: Character, movement_range: int) -> Array[Vector2i]:
	return flood_fill.navigation_character_movement(moving_character, movement_range)

# flood fill, start at tile
func navigation_tile_movement(moving_tile: Vector2i, movement_range: int) -> Array[Vector2i]:
	return flood_fill.navigation_tile_movement(moving_tile, movement_range)

# astar, generate path
func navigation_astar(start_tile: Vector2i, end_tile: Vector2i) -> Array[Vector2i]:
	return astar_pathfinder.navigation_astar(start_tile, end_tile)

# given a path from astar and range of tiles from flood fill
func navigation_get_furthest_point_in_path(move_range: Array[Vector2i], path: Array[Vector2i]) -> Array[Vector2i]:
	# naive solution to find what square in the move_range is furthest
	path = path.duplicate()
	path.reverse()
	for path_tile in path:
		if path_tile in move_range:
			return [path_tile]
	print("No move overlaps with path")
	return []
	
func navigation_flood_fill(character: Character, movement_range: int) -> Array[Vector2i]:
	return flood_fill.navigation_character_movement(character, movement_range)
