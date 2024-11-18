class_name HeavyAttackAction
extends Action
var _relative_attack_range = [[1, 0], [0, 1], [-1, 0], [0, -1]]
var _knockback_amnt = 2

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

func get_target_movement_position(character: Character, target: Variant) -> Vector2i:
	#@TODO simplify
	#@TODO check state of target movement tile, move as far as able
	var deltaX = target.get_current_tile().x - character.get_current_tile().x
	var deltaY = target.get_current_tile().y - character.get_current_tile().y
	var target_movement_pos = Vector2i(0,0)
	if(deltaX >= 0):
		if(deltaY >=0):
			#down and to the right
			target_movement_pos.x = target.get_current_tile().x + _knockback_amnt
			target_movement_pos.y = target.get_current_tile().y + _knockback_amnt
		else:
			#up and to the right
			target_movement_pos.x = target.get_current_tile().x + _knockback_amnt
			target_movement_pos.y = target.get_current_tile().y - _knockback_amnt
	elif(deltaX < 0):
		if(deltaY >=0):
			#down and to the left
			target_movement_pos.x = target.get_current_tile().x - _knockback_amnt
			target_movement_pos.y = target.get_current_tile().y + _knockback_amnt
		else:
			#up and to the left
			target_movement_pos.x = target.get_current_tile().x - _knockback_amnt
			target_movement_pos.y = target.get_current_tile().y - _knockback_amnt
	
	if(deltaX == 0):
		target_movement_pos.x = target.get_current_tile().x
	if(deltaY == 0):
		target_movement_pos.y = target.get_current_tile().y
	return target_movement_pos


#performs the attack action on the selected target.
func _perform_sub_action(target: Variant) -> CommandQueue:
	# todo, overhaul attack alogrthim by making a strike class
	var cmd_q = CommandQueue.new()
	var damage_amount = _character.calculate_damage(target)
	var knockback_pos = get_target_movement_position(_character, target)

	# target.change_hp(-damage_amount)
	cmd_q.add_command(CommandDamamge.new(target, damage_amount))
	cmd_q.add_command(CommandMove.new(target, knockback_pos))
	return cmd_q
