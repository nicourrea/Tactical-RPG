extends Command
class_name CommandKill

var _subject_character: Character

func _init(character: Character):
	_subject_character = character


func do():
	MapServices.kill_character(_subject_character)

	
func undo():
	MapServices.unkill_character(_subject_character)
