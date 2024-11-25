extends Node

var _level_node: Node



# loads the level node script into this sigleton
func load_level_node(node: Node):
	_level_node = node

# exposes these functions to everywhere

func load_tile_selector(tiles: Array[Vector2i], callback: Callable, _unused, color_highlight: Color):
	# starts the tile selector so the player can select a tile target for their actions
	_level_node.load_tile_selector(tiles, callback, color_highlight)
	
func load_character_selector(tiles: Array[Character], callback: Callable, in_range_tiles: Array[Vector2i], color_highlight: Color):
	# starts the character selector so the player can select a character target for their actions
	_level_node.load_character_selector(tiles, callback, in_range_tiles, color_highlight)
	
func navigation_astar(start_tile: Vector2i, end_tile: Vector2i) -> Array[Vector2i]:
	if _level_node.navigation != null:
		return _level_node.navigation.navigation_astar(start_tile, end_tile)
	else:
		print("Error: Navigation node not loaded or accessible.")
		return []


func navigation_get_furthest_point_in_path(move_range: Array[Vector2i], path: Array[Vector2i]) -> Array[Vector2i]:
	if _level_node.navigation != null:
		# Make sure to call the function from the correct navigation instance
		return _level_node.navigation.navigation_get_furthest_point_in_path(move_range, path)
	else:
		print("Error: Navigation node not loaded or accessible.")
		return []



#func get_tiles_in_range(character: Character) -> Array[Vector2i]:
	## returns the list of tiles the character can move to
	#assert(false)
	#return _level_node.move_tiles(character)
	
func is_tile_walkable(tile: Vector2i) -> bool:
	var tile_data = _level_node.map.get_cell_tile_data(tile)
	
	# Ensure tile data is valid
	if tile_data != null:
		# Check if the custom data contains the "Walkable" key
		return tile_data.get_custom_data("Walkable") == true
	
	return false




func get_characters_on_tile(tile: Vector2i) -> Array[Character]:
	var characters: Array[Character] = []	# Explicitly initialize as an Array of Character
	for force in _level_node.forces:
		for character in force.get_characters():
			if character.get_current_tile() == tile:
				characters.append(character)
	return characters	# Ensures a value is always returned



	
func end_characters_action(character: Character) -> void:
	# is called at the very end of the characters action
	_level_node.end_character_action(character)
	
# Move a character to a specific tile
func move_character_to_tile(character: Character, tile_index: Vector2i):
	_level_node.move_character_to_tile(character, tile_index)



func character_movement_tiles(character: Character, movement_range: int) -> Array[Vector2i]:
	# Use flood fill to calculate all valid movement tiles
	if _level_node.navigation != null:
		return _level_node.navigation.navigation_character_movement(character, movement_range)
	else:
		print("Error: Navigation node not loaded or accessible.")
		return []


func get_adjacent_tiles(tile: Vector2i) -> Array[Vector2i]:
	return [
		tile + Vector2i(0, 1),  # Below
		tile + Vector2i(0, -1), # Above
		tile + Vector2i(1, 0),  # Right
		tile + Vector2i(-1, 0)  # Left
	]

	


func get_valid_targets_in_range(character: Character, in_range_tiles: Array[Vector2i]) -> Array[Character]:
	var all_enemy_characters = _level_node.get_opposing_characters(character)
	return _level_node.characters_in_range(all_enemy_characters, in_range_tiles)

func execute_command_queue(cmd_queue: CommandQueue):
	_level_node.execute_command_queue(cmd_queue)


func set_active_force(force: Force):
	_level_node.set_active_force(force)

func kill_character(character: Character):
	_level_node.kill_character(character)

func unkill_character(character: Character):
	_level_node.unkill_character(character)
