class_name CommandString
# Stores an array of executed commands
# capable of undoing and redoing
# adding commands will rewrite commands that has been previously undoned
# think of this structure as a stack with lazy deletion
var _command_string: Array[Command] = []

var _current_index = -1
var _command_count: int = 0

var _current_command: Command:
	get:
		return _command_string[_current_index]

func _init() -> void:
	pass

# redo commands, if there are any
func step_forward_() -> Command:
	if _current_index < _command_count - 1:
		_current_index += 1
		return _current_command
	return null

# undo commands, if there are any
func step_back_() -> Command:
	if _current_index > -1:
		var old_current = _current_command
		_current_index -= 1
		return old_current
	return null

# add command to CommandString, rewriting any command that has been flushed
func add_executed_command(cmd: Command) -> void:
	# add command to array
	# we want to rewrite any commands that are after current index
	# but we got to make sure not to go out of bounds our underlaying data structure array
	_command_count += 1
	_current_index += 1
	if _current_index < len(_command_string):
		_command_string[_current_index] = cmd
	else:
		_command_string.append(cmd)
	
#func add_command_array(cmds: Array[Command]) -> void:
	#_command_string.append_array(cmds)
	#_command_count += cmds.size()

# flush any command that has been undoned, and has not been redone
func flush_unbounded_commands():
	# lazy delete
	_command_count = _current_index + 1

func dump():
	# debug
	print("dumping contents of command string")
	print("index ", _current_index, " count ", _command_count)
	for x: Command in _command_string:
		if x is CommandCheckpoint:
			print("Checkpoint")
		else:
			print("Command")
		
	
