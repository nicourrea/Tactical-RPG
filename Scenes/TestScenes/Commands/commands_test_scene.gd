extends Node2D

var _cmd_exec: CommandExecutor = CommandExecutor.new()

# takes in two strings, gets executed if first string doesnt start with 'fail'
# adds test command two with the second string if first string contains 'again'
class TestCommand1 extends Command:
	var _message: String
	var _sub_message: String
	
	func _init(m1: String, m2: String):
		_message = m1
		_sub_message = m2
		
	func do():
		print("1 ", _message, " doing")
		
	func undo():
		print("1 ", _message, " undoing")
		
	func is_valid():
		print("1 Checking if valid ", _message, " ", _sub_message)
		if _message.begins_with("fail"):
			print("1 Not valid")
			return false
		print("1 is valid")
		return true
		
	func resolved_commands() -> CommandQueue:
		print("1 resolving command ", _message, " ", _sub_message)
		var cmd_queue = CommandQueue.new()
		if _message.contains("again"):
			print("1 Adding test command 2")
			cmd_queue.add_command(TestCommand2.new(_sub_message))
		return cmd_queue

# takes in one string, gets executed if string starts with 'pass'
class TestCommand2 extends Command:
	var _the_message: String
	func _init(m1: String) -> void:
		_the_message = m1
		
	func do():
		print("2 ", _the_message, " doing")
		
	func undo():
		print("2 ", _the_message, " undoing")
	
	func is_valid():
		print("2 Testing if ", _the_message, " contains pass: ", _the_message.begins_with("pass"))
		return _the_message.begins_with("pass")
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var cmd1 = TestCommand1.new("first", "second")
	var cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd1)
	_cmd_exec.exec_command_queue(cmd_queue)
	# expected output:
	#1 Checking if valid first second
	#1 is valid
	#1 first doing
	#1 resolving command first second
	print("\n New Test 2\n")
	
	var cmd2 = TestCommand1.new("fail first", "second")
	cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd2)
	_cmd_exec.exec_command_queue(cmd_queue)
	# expected output:
	#1 Checking if valid fail first second
	#1 Not valid
	
	print("\n New Test 3\n")
	
	var cmd3 = TestCommand1.new("first again", "second")
	cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd3)
	_cmd_exec.exec_command_queue(cmd_queue)
	# expected output:
	#1 Checking if valid first again second
	#1 is valid
	#1 first again doing
	#1 resolving command first again second
	#1 Adding test command 2
	#2 Testing if second contains pass: false
	
	print("\n New Test 4\n")
	
	var cmd4 = TestCommand1.new("first again", "pass second")
	cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd4)
	_cmd_exec.exec_command_queue(cmd_queue)
	# expected output:
	#1 Checking if valid first again pass second
	#1 is valid
	#1 first again doing
	#1 resolving command first again pass second
	#1 Adding test command 2
	#2 Testing if pass second contains pass: true
	#2 pass second doing
	
	print("\n New Test 5\n")
	
	var cmd5 = TestCommand1.new("fail first again", "pass second")
	cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd5)
	_cmd_exec.exec_command_queue(cmd_queue)
	# expected output:
	#1 Checking if valid fail first again pass second
	#1 Not valid
	
	print("\n New Test Undo\n")
	
	_cmd_exec.dump()
	# Current executed Commands, 
	# | used to indicate checkpoints, which is used for undoing and redoing blocks
	# ^ is used to indicated current location
	
	#  first | | first again | first again, pass second | | ^
	
	print("undo 1")
	_cmd_exec.undo_action()
	#  first | | first again | first again, pass second | ^ |
	
	print("undo 2")
	_cmd_exec.undo_action()
	#  first | | first again | ^ first again, pass second | |
	
	print("undo 3")
	_cmd_exec.undo_action()
	# first | | ^ first again | first again, pass second | |
	
	print("undo 4")
	_cmd_exec.undo_action()
	# first | ^ | first again | first again, pass second | |
	
	print("undo 5")
	_cmd_exec.undo_action()
	# ^ first | | first again | first again, pass second | |
	
	print("undo 6")
	_cmd_exec.undo_action()
	# ^ first | | first again | first again, pass second | |
	
	# expected output:
	#undo 1
	#undo 2
	#2 pass second undoing
	#1 first again undoing
	#undo 3
	#1 first again undoing
	#undo 4
	#undo 5
	#1 first undoing
	#undo 6
	
	print("redo 1")
	_cmd_exec.redo_action()
	# first | ^ | first again | first again, pass second | |
	
	print("redo 2")
	_cmd_exec.redo_action()
	# first | ^ | first again | first again, pass second | |
	
	print("redo 3")
	_cmd_exec.redo_action()
	# first | | first again | ^ first again, pass second | |
	
	print("rewriting first again, pass second")
	var cmd6 = TestCommand1.new("rewrite1 again", "pass rewrite2")
	cmd_queue = CommandQueue.new()
	cmd_queue.add_command(cmd6)
	_cmd_exec.exec_command_queue(cmd_queue)
	# first | | first again | rewrite1, rewrite2 | ^
	
	print("redo 4")
	_cmd_exec.redo_action()
	# first | | first again | rewrite1, rewrite2 | ^
	
	print("undo 6")
	_cmd_exec.undo_action()
	# first | | first again | ^ rewrite1, rewrite2 | 
	
	print("redo 5")
	_cmd_exec.redo_action()
	# first | | first again | rewrite1, rewrite2 | ^
	
	print("redo 6")
	_cmd_exec.redo_action()
	# first | | first again | rewrite1, rewrite2 | ^
	_cmd_exec.dump()
	pass # Replace with function body.
	
