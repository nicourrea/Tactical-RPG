class_name CommandExecutor

var _cmd_timeline: CommandString = CommandString.new()

func exec_command_queue(cmds: CommandQueue) -> void:
	# Executes the passed in commands, once each command has been executed
	# add a Checkpoint Command to indicate a spot to undo/redo to
	# we do not want to undo half way between an action
	print(cmds)
	_cmd_timeline.flush_unbounded_commands()
	while cmds.remaining_commands():
		exec_command(cmds.get_next_command_())
	exec_command(CommandCheckpoint.new())
		

func exec_command(cmd: Command):
	# execute single command if valid
	# any commands that is caused by the execution of the commands
	# is called recursivly 
	if not cmd.is_valid():
		return
	# execute command
	cmd.do()
	_cmd_timeline.add_executed_command(cmd)
	
	# execute commands caused by passed in command execution
	var resolve_cmds: CommandQueue = cmd.resolved_commands()
	while resolve_cmds.remaining_commands():
		exec_command(resolve_cmds.get_next_command_())
		


func _undo_command() -> bool:
	var last_command: Command = _cmd_timeline.step_back_()
	if last_command == null:
		return false
	last_command.undo()
	return true


# returns true of the last action is undoable by the player
# the player is not allowed to undo past an end of tun action
# the implementation of this is regretable
func can_undo() -> bool:
	# the end turn command results in a lot more commands, so the only way to check if we are undoing
	# a end turn command is to go to the last check point and check the first command after that checkpoint
	# since the command timeline is needless restricitve on reading - we can only read the current element
	# we need to 'unwind' the command timeline, then 'rewind'
	var last_command = _cmd_timeline.step_back_()
	if last_command == null:
		return false
	last_command = _cmd_timeline.step_back_()
	var step_backs = 2
	
	while not _cmd_timeline.current_command is CommandCheckpoint:
		last_command = _cmd_timeline.step_back_()
		if last_command == null:
			break
		step_backs += 1	
	_cmd_timeline.step_forward_()
	step_backs -=1 
		
	if _cmd_timeline.current_command is CommandEndTurn:
		for i in range(step_backs):
			_cmd_timeline.step_forward_()
		return false
	
	for i in range(step_backs):
			_cmd_timeline.step_forward_()
	return true


func undo_action() -> bool:
	if not can_undo():
		return false
	# undo last command which may be a checkpoint
	var last_command: Command = _cmd_timeline.step_back_()
	
	if last_command == null:
		return false
	#print("DEBUG init undo, is checkpoint ", last_command is CheckpointCommand)
	last_command.undo()

	# undo untill checkpoint
	last_command = _cmd_timeline.step_back_()
	while last_command != null:
		#print("DEBUG loop undo, is checkpoint ", last_command is CheckpointCommand)
		if last_command is CommandCheckpoint:
			_cmd_timeline.step_forward_()
			break
		last_command.undo()
		last_command = _cmd_timeline.step_back_()
	return true

func redo_action() -> bool:
	# false either there was nothing to redo, or action command string was unbounded by checkpoint
	# redo until null or checkpoint
	var next_command: Command = _cmd_timeline.step_forward_()
	while next_command != null and next_command is not CommandCheckpoint:
		next_command.do()
		next_command = _cmd_timeline.step_forward_()
	if next_command == null:
		return false
	return true
	
func dump():
	_cmd_timeline.dump()
