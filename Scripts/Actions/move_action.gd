class_name MoveAction
extends Action

#returns the list of valid tiles the character can move to
func get_valid_targets() -> Array[Variant]:
	var valid_tiles = MapServices.get_valid_tiles_for_character(_character)
	return valid_tiles
	
#moves character to the selected tile
func _perform_sub_action(target: Variant) -> void:
	# Ensure the target is a valid tile just a precaution
	if not target or not MapServices.is_tile_walkable(target):
		return
	MapServices.move_character_to_tile(_character, target)
	_character.spend_action_points(ap_cost)
	MapServices.end_characters_action(_character)
