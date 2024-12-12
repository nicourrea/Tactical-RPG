class_name MoveAction
extends Action

var movement_range = 6

func _init(character: Character) -> void:
	super._init(character)
	# Attack action logic for characters using the CharacterSelectorService
	highlight_color = Color(0,0,1, 0.5)

#returns the list of valid tiles the character can move to
func get_valid_targets() -> Array[Variant]:
	var valid_tiles = MapServices.character_movement_tiles(_character, _character.character_data.movement_range)
	return valid_tiles
	
#moves character to the selected tile
func _perform_sub_action(target: Variant) -> CommandQueue:
	var cmd_q = CommandQueue.new()
	# MapServices.move_character_to_tile(_character, target)
	cmd_q.add_command(CommandMove.new(_character, target))
	return cmd_q
	
"res://Scripts/Actions/move_action.gd"
