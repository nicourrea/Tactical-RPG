extends Command
class_name CommandEndTurn

var _subject_force: Force
var _object_force: Force

func _init(subject_force: Force, object_force: Force) -> void:
	_subject_force = subject_force
	_object_force = object_force
	

func do():
	MapServices.set_active_force(_object_force)
	pass
	
func undo():
	MapServices.set_active_force(_subject_force)
	pass

func resolved_commands() -> CommandQueue:
	var resolved_commands_queue: CommandQueue = CommandQueue.new()
	resolved_commands_queue.add_command_queue(_subject_force.end_force_turn_resolve_commands())
	return resolved_commands_queue
	
