class_name CommandQueue
# poor implementation of a queue
var _queue: Array[Command] = []

# unused for lazy implementation of queue
#var _first_index = 0
#var _last_index: = 0
#var _size = 0

# number of elements in the array
var _count = 0

func remaining_commands() -> int:
	return _count

func get_next_command_() -> Command:
	if _count == 0:
		return null
	_count -= 1
	return _queue.pop_front()
	
func add_command(cmd: Command):
	_queue.append(cmd)
	_count += 1
	
func add_command_queue(cmd_q: CommandQueue):
	_queue.append_array(cmd_q._queue)
	_count += cmd_q._count
