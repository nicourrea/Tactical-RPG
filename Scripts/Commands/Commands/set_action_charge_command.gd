extends Command
class_name CommandSetActionCharge

var _subject_action: Action
var _subject_charge_amount: int
var _object_charge_amount: int

func _init(action: Action, charge_amt: int) -> void:
	_subject_action = action
	_subject_charge_amount = _subject_action.remaining_charges
	_object_charge_amount = charge_amt
	
func do() -> void:
	_subject_action.remaining_charges = _object_charge_amount
	
func undo() -> void:
	_subject_action.remaining_charges = _subject_charge_amount
