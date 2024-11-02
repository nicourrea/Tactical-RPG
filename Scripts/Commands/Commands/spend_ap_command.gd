extends Command
class_name SpendApCommand

var _subject_character: Character
var _ap_amount: int

func _init(character: Character, ap_loss: int):
	_subject_character = character
	_ap_amount = ap_loss

func do() -> void:
	var current_ap = _subject_character.get_action_points()
	_subject_character.set_action_points(current_ap - _ap_amount)
	print("setting character ap to ", current_ap - _ap_amount)
	
func undo() -> void:
	var current_ap = _subject_character.get_action_points()
	_subject_character.set_action_points(current_ap + _ap_amount)
	
