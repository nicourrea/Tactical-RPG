extends AStarGrid2D
class_name AStarGrid2DWeighted

var _tile_map_layer: TileMapLayer

func load_astar_parameters(tile_map_layer: TileMapLayer) -> AStarGrid2DWeighted:
	_tile_map_layer = tile_map_layer
	region = _tile_map_layer.get_used_rect()
	print(region)
	cell_size = Vector2(32, 32)
	diagonal_mode = 1
	update()
	build_walls()
	
	return self
	
func _compute_cost(from_id: Vector2i, to_id: Vector2i) -> float:
	return get_tile_movement_cost(to_id)

func get_tile_movement_cost(tile: Vector2i) -> int:
	var tile_object = _tile_map_layer.get_cell_tile_data(tile)
	if tile_object != null:
		return tile_object.get_custom_data("movement_cost")
	print("get_tile_movement_cost got null tile")
	return 10

func is_tile_walkable(tile: Vector2i) -> bool:
	var tile_object = _tile_map_layer.get_cell_tile_data(tile)
	if tile_object != null:
		return tile_object.get_custom_data("Walkable")
	return false

func build_walls():
	var row = region.position.y
	var min_row = row
	var max_row = row + region.size.y
	var col = region.position.x
	var max_col = col + region.size.x
	while col <= max_col:
		while row <= max_row:
			set_point_solid(Vector2i(col, row), not is_tile_walkable(Vector2i(col, row)))
			row += 1
		row = min_row
		col += 1
