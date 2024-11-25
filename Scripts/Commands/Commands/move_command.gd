extends Command
class_name CommandMove

var _subject_character: Character
var _object_tile: Vector2i
var _subject_tile: Vector2i

func _init(character: Character, tile: Vector2i) -> void:
	_subject_character = character
	_object_tile = tile
	_subject_tile = character.get_current_tile()

func do() -> void:
	if MapServices.is_tile_walkable(_object_tile):
		MapServices.move_character_to_tile(_subject_character, _object_tile)
		print("Character", _subject_character.name, "moved to", _object_tile)
	else:
		print("Tile", _object_tile, "is not walkable.")

func undo() -> void:
	MapServices.move_character_to_tile(_subject_character, _subject_tile)
	print("Undo move for", _subject_character.name, "to", _subject_tile)

func is_valid() -> bool:
	return _subject_character.is_alive() and MapServices.is_tile_walkable(_object_tile)

func resolved_commands() -> CommandQueue:
	return CommandQueue.new()
