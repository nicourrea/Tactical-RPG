extends Command
class_name DamamgeCommand

var _subject_character: Character
var _dmg_amount: int

func _init(character: Character, dmg_amount: int) -> void:
	_subject_character = character
	_dmg_amount = dmg_amount
	
func do() -> void:
	_subject_character.change_hp(-_dmg_amount)

func undo() -> void:
	_subject_character.change_hp(_dmg_amount)

func is_valid() -> bool:
	return _subject_character.is_alive()

func resolved_commands() -> CommandQueue:
	var cmd_queue: CommandQueue = CommandQueue.new()
	if _subject_character.get_hp() <= 0:
		cmd_queue.add_command(KillCommand.new(_subject_character))
	return cmd_queue
