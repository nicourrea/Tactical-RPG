extends Command
class_name CommandSetAp

var _subject_character: Character
var _ap_amount: int
var _old_ap_amount: int

func _init(character: Character, ap_amount: int):
	_subject_character = character
	_ap_amount = ap_amount
	_old_ap_amount = _subject_character.get_action_points()

func do() -> void:
	_subject_character.set_action_points(_ap_amount)
	print("setting character ap to ", _ap_amount)
	
func undo() -> void:
	var current_ap = _subject_character.get_action_points()
	_subject_character.set_action_points(_old_ap_amount)
	
