extends Command
class_name CommandKill

var _subject_character: Character

func _init(character: Character):
	_subject_character = character
