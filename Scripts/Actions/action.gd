extends Node
class_name Action

var _character: Character
var ap_cost: int = 1
var sprite
var highlight_color: Color = Color(1,1,1)

# cooldown variables
var turn_cooldown: int = 1
var remaining_cooldown: int  # how many turns left untill can be used again

# chargers variables
var limited_uses: bool = false
var max_charges: int = 1
var remaining_charges: int

var selector_function: Callable = Callable(MapServices, "load_tile_selector")


func _init(character: Character) -> void:
	_character = character
	remaining_cooldown = 0
	if limited_uses:
		remaining_charges = max_charges

func activate() -> void:
	assert(can_be_used())
	load_target_selector()

func get_valid_targets() -> Array[Variant]:
	# return array of valid targets. ONe of the targets from this list will be passed int0
	# perform_action, which is called in the selector or ai controller
	var empty_list: Array[Variant]
	return empty_list


func get_in_range_targets() -> Array[Variant]:
	# return the list of targets that is in range, but cannot be targetable
	# like we do not want to allow attacking friendly units, or attacking nothing
	var empty_list: Array[Variant]
	return empty_list


func perform_action(target: Variant) -> void:
	var command_execution_command = CommandQueue.new()
	# wrapper function for the actual action execution, Shouldnt override
	command_execution_command.add_command_queue(_perform_sub_action(target))
	
	# remaining_charges -= 1
	command_execution_command.add_command(CommandSetActionCharge.new(self, remaining_charges - 1))
	
	# remaining_cooldown = turn_cooldown
	command_execution_command.add_command(CommandSetActionCooldown.new(self, turn_cooldown))
	
	#_character.set_action_points(_character.get_action_points() - ap_cost)
	var new_ap_amount = _character.get_action_points() - ap_cost
	command_execution_command.add_command(CommandSetAp.new(_character, new_ap_amount))
	
	# 
	MapServices.execute_command_queue(command_execution_command)
	MapServices.end_characters_action(_character)
	

func _perform_sub_action(_target: Variant) -> CommandQueue:
	# override this function to perform action
	return CommandQueue.new()


func load_target_selector() -> void:
	# activate the selector for user to perform action, Shouldnt override
	selector_function.call(get_valid_targets(), Callable(self, "perform_action"), get_in_range_targets(), highlight_color)
	
	
func can_be_used() -> bool:
	# we may want to return reason why it cant be used with enum or something
	if limited_uses and remaining_charges <= 0:
		return false
	if remaining_cooldown > 0:
		return false
	if ap_cost > _character.get_action_points():
		return false
	if len(get_valid_targets()) == 0:
		# todo this is true so it doesnt crash when selecting an action, this should be set to false
		# once we add a way of removing the ability to select these actions that have no target
		return true
	return true
	
