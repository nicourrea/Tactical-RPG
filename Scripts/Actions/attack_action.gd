class_name AttackAction
extends Action


# Attack action logic for characters using the CharacterSelectorService

# This method returns the list of valid targets (enemies) the character can attack.
func get_valid_targets() -> Array[Variant]:
	# Call a method from CharacterSelectorService to get valid attackable targets
	var valid_targets = MapServices.get_valid_targets_in_range(_character)
	return valid_targets

#returns the list of tiles that are in range but have no valid target.
func get_in_range_targets() -> Array[Variant]:
	# Get tiles that are within attack range but without valid targets
	var in_range_tiles = MapServices.get_in_range_tiles(_character)
	return in_range_tiles

#performs the attack action on the selected target.
func _perform_sub_action(target: Variant) -> void:
	# Ensure the target is a valid enemy character
	if not target or not target.is_instance_valid() or not MapServices.is_enemy(_character, target):
		return
	_character.attack(target)
	_character.spend_action_points(ap_cost)
	MapServices.end_characters_action(_character)
