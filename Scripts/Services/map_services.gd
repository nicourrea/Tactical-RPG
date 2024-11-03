extends Node

var _level_node: Node

# loads the level node script into this sigleton
func load_level_node(node: Node):
	_level_node = node

# exposes these functions to everywhere
func load_tile_selector(tiles: Array[Vector2i], callback: Callable, _unused, color_highlight: Color):
	_level_node.load_tile_selector(tiles, callback, color_highlight)
	
func load_character_selector(tiles: Array[Character], callback: Callable, in_range_tiles: Array[Vector2i], color_highlight: Color):
	_level_node.load_character_selector(tiles, callback, in_range_tiles, color_highlight)

func get_tiles_in_range(character: Character) -> Array[Vector2i]:
	return _level_node.move_tiles(character)
	
func end_characters_action(character: Character) -> void:
	_level_node.end_character_turn(character)
	
func move_character_to_tile(character: Character, tile_index: Vector2i):
	_level_node.move_character_to_tile(character, tile_index)
	
func get_valid_tiles_for_character(character: Character) -> Array[Vector2i]:
	return _level_node.move_tiles(character)

func get_valid_targets_in_range(character: Character, in_range_tiles: Array[Vector2i]) -> Array[Character]:
	var all_enemy_characters = _level_node.get_opposing_characters(character)
	return _level_node.characters_in_range(all_enemy_characters, in_range_tiles)

func execute_command_queue(cmd_queue: CommandQueue):
	_level_node.execute_command_queue(cmd_queue)

func set_active_force(force: Force):
	_level_node.set_active_force(force)
