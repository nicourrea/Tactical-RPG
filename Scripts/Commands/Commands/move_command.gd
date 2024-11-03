extends Command
class_name MoveCommand

var _subject_character: Character
var _object_tile: Vector2i
var _subject_tile: Vector2i

func _init(character: Character, tile: Vector2i) -> void:
	_subject_character = character
	_object_tile = tile
	_subject_tile = character.get_current_tile()
	
func do() -> void:
	MapServices.move_character_to_tile(_subject_character, _object_tile)
	
func undo() -> void:
	MapServices.move_character_to_tile(_subject_character, _subject_tile)

func is_valid() -> bool:
	if not _subject_character.is_alive():
		return false
	# todo add check to see if tile is valid using mapservices
	return true
	
	
