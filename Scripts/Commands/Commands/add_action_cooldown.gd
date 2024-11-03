extends Command
class_name SetActionCooldownCommand

var _subject_action: Action
var _cooldown_amount: int
var _old_cooldown: int

func _init(action: Action, cooldown_amount: int) -> void:
	_subject_action = action
	_cooldown_amount = cooldown_amount
	_old_cooldown = action.remaining_cooldown

func do() -> void:
	_subject_action.remaining_cooldown = _cooldown_amount

func undo() -> void:
	_subject_action.remaining_cooldown = _old_cooldown
