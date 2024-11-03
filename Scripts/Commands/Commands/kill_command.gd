extends Command
class_name KillCommand

var _subject_character: Character

func _init(character: Character):
	_subject_character = character
