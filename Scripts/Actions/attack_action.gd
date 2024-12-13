class_name AttackAction
extends Action
var _relative_attack_range = [[1, 0], [0, 1], [-1, 0], [0, -1]]

func _init(character: Character) -> void:
	super._init(character)
	# Attack action logic for characters using the CharacterSelectorService
	selector_function = Callable(MapServices, "load_character_selector")
	highlight_color = Color(1,0.2,0,0.7)


# This method returns the list of valid targets (enemies) the character can attack.
func get_valid_targets() -> Array[Variant]:
	# Call a method from CharacterSelectorService to get valid attackable targets
	var valid_targets = MapServices.get_valid_targets_in_range(_character, get_in_range_targets())
	return valid_targets

#returns the list of tiles that are in range but have no valid target.
func get_in_range_targets() -> Array[Variant]:
	# Get tiles that are within attack range but without valid targets
	var all_tiles: Array[Vector2i]
	var character_x = _character.get_current_tile().x
	var character_y = _character.get_current_tile().y
	for tile in _relative_attack_range:
		all_tiles.append(Vector2i(tile[0] + character_x, tile[1] + character_y))

	return all_tiles

#performs the attack action on the selected target.
func _perform_sub_action(target: Variant) -> CommandQueue:
	# todo, overhaul attack alogrthim by making a strike class
	var cmd_q = CommandQueue.new()
	var damage_amount = _character.calculate_damage(target)
	
	# target.change_hp(-damage_amount)
	cmd_q.add_command(CommandDamamge.new(target, damage_amount))
	return cmd_q

# func get_relative_range_from_displacement(_displacement: int) -> Array[Variant]:
# @TODO produce relative range from offset value
# problem: Constant offset produces square, diamond shape needs less on the diagonals	
