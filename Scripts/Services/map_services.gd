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

#func get_tiles_in_range(character: Character) -> Array[Vector2i]:
	## returns the list of tiles the character can move to
	#assert(false)
	#return _level_node.move_tiles(character)
	
func end_characters_action(character: Character) -> void:
	# is called at the very end of the characters action
	_level_node.end_character_action(character)
	
func move_character_to_tile(character: Character, tile_index: Vector2i):
	# moves the character to the tile, should only be called by commands
	_level_node.move_character_to_tile(character, tile_index)

# todo rename these to be more concise on what they are doing
func character_movement_tiles(character: Character, movement_range: int) -> Array[Vector2i]:
	# returns the list of tiles the character can move to
	return _level_node.navigation_flood_fill(character, movement_range)

func get_valid_targets_in_range(character: Character, in_range_tiles: Array[Vector2i]) -> Array[Character]:
	# returns all of the characters that are in the in_range_tiles, that the chracter can target
	# which is always hostiles right now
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
