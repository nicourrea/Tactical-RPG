extends Node

class TileCostPair:
	var tile: Vector2i
	var cost: int
	
	func _init(traveled_to_tile: Vector2i, cost_to_travel: int):
		tile = traveled_to_tile
		cost = cost_to_travel
		
const directions: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]

var _current_tile_map: TileMapLayer
var _current_forces: Array[Force]

func load_navigation(tile_map_layer: TileMapLayer, all_forces: Array[Force]):
	_current_tile_map = tile_map_layer
	_current_forces = all_forces

func is_tile_walkable(tile: Vector2i) -> bool:
	var tile_object = _current_tile_map.get_cell_tile_data(tile)
	if tile_object != null:
		return tile_object.get_custom_data("Walkable")
	return false
	
	
func get_tile_movement_cost(tile: Vector2i) -> int:
	var tile_object = _current_tile_map.get_cell_tile_data(tile)
	if tile_object != null:
		return tile_object.get_custom_data("movement_cost")
	print("get_tile_movement_cost got null tile")
	return 10

func get_character_occupied_tiles() -> Array[Vector2i]:
	var occupied_tiles: Array[Vector2i]
	for f in _current_forces:
		occupied_tiles.append_array(f.get_occupied_tiles())
	return occupied_tiles

func navigation_character_movement(moving_character: Character, movement_range: int) -> Array[Vector2i]:
	var visited_tiles: Array[TileCostPair]
	var first_non_evaluated_index = 0
	
	var starting_pose = TileCostPair.new(moving_character.get_current_tile(), movement_range)
	var character_occupied_tiles: Array[Vector2i] = get_character_occupied_tiles()
	
	# evaluate players location as first calculation
	visited_tiles = _calc_single_step(starting_pose, character_occupied_tiles)
	
	while first_non_evaluated_index != len(visited_tiles):
		var potential_moves = _calc_single_step(visited_tiles[first_non_evaluated_index], character_occupied_tiles)
		first_non_evaluated_index += 1
		# update visited_tiles, also updating first_non_evaluated_index
		first_non_evaluated_index = min(first_non_evaluated_index, update_visited_tiles(visited_tiles, potential_moves))
	return get_just_tiles(visited_tiles)
	
func navigation_tile_movement(tile_of_moving_character: Vector2i, movement_range: int) -> Array[Vector2i]:
	var visited_tiles: Array[TileCostPair]
	var first_non_evaluated_index = 0
	
	var starting_pose = TileCostPair.new(tile_of_moving_character, movement_range)
	var character_occupied_tiles: Array[Vector2i] = get_character_occupied_tiles()
	
	# evaluate players location as first calculation
	visited_tiles = _calc_single_step(starting_pose, character_occupied_tiles)
	
	while first_non_evaluated_index != len(visited_tiles):
		var potential_moves = _calc_single_step(visited_tiles[first_non_evaluated_index], character_occupied_tiles)
		first_non_evaluated_index += 1
		# update visited_tiles, also updating first_non_evaluated_index
		first_non_evaluated_index = min(first_non_evaluated_index, update_visited_tiles(visited_tiles, potential_moves))
	return get_just_tiles(visited_tiles)

func get_just_tiles(tile_cost_pair_array: Array[TileCostPair]) -> Array[Vector2i]:
	var just_tile_array: Array[Vector2i]
	for tc in tile_cost_pair_array:
		just_tile_array.append(tc.tile)
	return just_tile_array
		
func _calc_single_step(start_tile: TileCostPair, character_occupied_tiles: Array[Vector2i]) -> Array[TileCostPair]:
	var can_move_to_tiles: Array[TileCostPair]
	if start_tile.cost == 0:
		return can_move_to_tiles
	
	for direction in directions:
		# get one of the nearby tiles
		var potential_move_to_tile: Vector2i = direction + start_tile.tile
		if is_tile_walkable(potential_move_to_tile) and not potential_move_to_tile in character_occupied_tiles:
			# tile is able to be traveled to
			var tile_cost: int = get_tile_movement_cost(potential_move_to_tile)
			var remaining_movement = max(0, start_tile.cost - tile_cost)
			can_move_to_tiles.append(TileCostPair.new(potential_move_to_tile, remaining_movement))
			
	return can_move_to_tiles
	

func update_visited_tiles(visited_tiles: Array[TileCostPair], update_tiles: Array[TileCostPair]):
	var lowest_replaced_index: int = len(visited_tiles) + 4
	for utc in update_tiles:
		var index: int = get_index_of_tilecostpair(visited_tiles, utc)
		if index == -1:
			# not in list already
			visited_tiles.append(utc)
		else:
			# we need to compare cost
			if visited_tiles[index].cost < utc.cost:
				# utc is a more efficent path
				visited_tiles[index] = utc
				lowest_replaced_index = min(lowest_replaced_index, index)
	return lowest_replaced_index
		

func get_index_of_tilecostpair(tilecost_array: Array[TileCostPair], tilecost: TileCostPair) -> int:
	# matches only tile, cost can be different
	var index: int = 0
	for tc in tilecost_array:
		if tc.tile == tilecost.tile:
			return index
		index += 1
	return -1
