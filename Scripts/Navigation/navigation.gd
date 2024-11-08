extends Node

@onready var flood_fill: Node = $FloodFill
@onready var astar_pathfinder: Node = $AstarPathfinder


func load_navigation(tile_map_layer: TileMapLayer, all_forces: Array[Force]):
	flood_fill.load_navigation(tile_map_layer, all_forces)
	astar_pathfinder.load_navigation(tile_map_layer)


func navigation_character_movement(moving_character: Character, movement_range: int) -> Array[Vector2i]:
	return flood_fill.navigation_character_movement(moving_character, movement_range)

func navigation_astar(start_tile: Vector2i, end_tile: Vector2i) -> Array[Vector2i]:
	return astar_pathfinder.navigation_astar(start_tile, end_tile)
