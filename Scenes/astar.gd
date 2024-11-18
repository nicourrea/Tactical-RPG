extends Node

var _tile_map_layer: TileMapLayer
var astar: AStarGrid2DWeighted

func load_navigation(tile_map_layer: TileMapLayer):
	_tile_map_layer = tile_map_layer
	astar = AStarGrid2DWeighted.new().load_astar_parameters(_tile_map_layer)
	
func navigation_astar(start_tile: Vector2i, end_tile: Vector2i) -> Array[Vector2i]:
	return astar.get_id_path(start_tile, end_tile)
