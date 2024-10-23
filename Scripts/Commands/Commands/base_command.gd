class_name Command

func _init() -> void:
	pass

func do() -> void:
	pass
	
func undo() -> void:
	pass
	
func is_valid() -> bool:
	return true

func resolved_commands() -> CommandQueue:
	return CommandQueue.new()
