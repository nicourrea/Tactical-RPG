extends Node

var _level_node: Node

# loads the level node script into this sigleton
func load_level_node(node: Node):
	_level_node = node

# exposes these functions to everywhere
func load_tile_selector(tiles: Array[Vector2i], callback: Callable, _unused):
	_level_node.load_tile_selector(tiles, callback)
	
func get_tiles_in_range(character: Character) -> Array[Vector2i]:
	return _level_node.move_tiles(character)
	
func end_characters_action(character: Character) -> void:
	_level_node.end_character_turn(character)
	
func move_character_to_tile(character: Character, tile_index: Vector2i):
	_level_node.move_character_to_tile(character, tile_index)
	
func get_valid_tiles_for_character(character: Character) -> Array[Vector2i]:
	return _level_node.move_tiles(character)
