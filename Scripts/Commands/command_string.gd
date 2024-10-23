class_name CommandString

var _command_string: Array[Command] = []

var _current_index = -1
var _command_count: int = 0

var _current_command: Command:
	get:
		return _command_string[_current_index]

func _init() -> void:
	pass
	
func step_forward_() -> Command:
	if _current_index < _command_count - 1:
		_current_index += 1
		return _current_command
	return null

func step_back_() -> Command:
	if _current_index > -1:
		var old_current = _current_command
		_current_index -= 1
		return old_current
	return null
	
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
	
func flush_unbounded_commands():
	_command_count = _current_index + 1

func dump():
	print("dumping contents of command string")
	print("index ", _current_index, " count ", _command_count)
	for x in _command_string:
		if x is CheckpointCommand:
			print("Checkpoint")
		else:
			print("Command")
		
	
