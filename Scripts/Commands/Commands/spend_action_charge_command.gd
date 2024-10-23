extends Command
class_name SpendActionChargeCommand

var _subject_action: Action
var _remove_charge_amount: int

func _init(action: Action, reduce_amt: int = 1) -> void:
	_subject_action = action
	_remove_charge_amount = reduce_amt
	
func do() -> void:
	_subject_action.remaining_charges -= _remove_charge_amount
	
func undo() -> void:
	_subject_action.remaining_charges += _remove_charge_amount
