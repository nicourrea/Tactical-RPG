class_name EndTurnAction
extends Action

func _init(character: Character) -> void:
	super._init(character)
	ap_cost = 0

# this action is special, as the ap cost is effectivly the remaining ap the character has
func get_valid_targets() -> Array[Variant]:
	return [_character]

func perform_action(target: Variant) -> void:
	var command_execution_command = CommandQueue.new()
	# wrapper function for the actual action execution, Shouldnt override
	command_execution_command.add_command_queue(_perform_sub_action(target))
	
	# remaining_charges -= 1
	command_execution_command.add_command(CommandSetActionCharge.new(self, remaining_charges - 1))
	
	# remaining_cooldown = turn_cooldown
	command_execution_command.add_command(CommandSetActionCooldown.new(self, turn_cooldown))
	
	#_character.set_action_points(_character.get_action_points() - ap_cost)
	var new_ap_amount = 0
	command_execution_command.add_command(CommandSetAp.new(_character, new_ap_amount))
	
	MapServices.execute_command_queue(command_execution_command)
	MapServices.end_characters_action(_character)
	
