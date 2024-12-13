extends Node
class_name CharacterAI

# AI-related properties
var character: Character
var move_action: MoveAction
var basic_attack_action: AttackAction
var end_turn_action: EndTurnAction
var target: Character = null
var goal: String  

# Initialize CharacterAI with the character instance it controls
func initialize_character(character_instance: Character) -> void:
	character = character_instance
	move_action = character.action_list[0]
	basic_attack_action = character.action_list[1]
	end_turn_action = character.action_list[2]

# Set the current goal for the AI 
func set_goal(new_goal: String) -> void:
	goal = new_goal

func decide_action(player_force: Force):
	# Find the closest target (player character)
	target = find_closest_target(player_force)

	# If a target is found, decide the action
	if target:
		if is_in_attack_range(target):
			# Attack if within range
			execute_attack(target)
		else:
			if move_action.can_be_used():
				# Move closer to an adjacent tile around the target
				move_closer_to_adjacent_tile_with_astar(target)
			else:
				_end_turn_early()
	else:
		# No valid target
		print("No valid target for AI to act upon.")
		_end_turn_early()

# Finds the closest player character to the controlled character
func find_closest_target(player_force: Force) -> Character:
	var closest_target = null
	var min_distance = INF
	
	for player_character in player_force.get_characters():
		if player_character.is_alive():
			var distance = character.get_current_tile().distance_to(player_character.get_current_tile())
			if distance < min_distance:
				min_distance = distance
				closest_target = player_character
				
	return closest_target

# Checks if the target is within attack range
func is_in_attack_range(target: Character) -> bool:
	var attack_range = 1  
	return character.get_current_tile().distance_to(target.get_current_tile()) <= attack_range

# Executes an attack action on the target
func execute_attack(target: Character):
	# Find the best attack action (you can extend this for different attack types)
	var attack_action = get_best_attack_action(target)
	if attack_action:
		attack_action.perform_action(target)
		print(character.name, "attacked", target.name)
	else:
		print(character.name, "has no valid attack action against", target.name)
		_end_turn_early()

# set ap to zero so character is no longer considered during ai control
func _end_turn_early():
	end_turn_action.perform_action(character)

# Determines the best attack action\
func get_best_attack_action(target: Character) -> Action:
	if basic_attack_action.can_be_used():
		return basic_attack_action
	return null

func move_closer_to_adjacent_tile_with_astar(target: Character):
	var current_tile_pos = character.get_current_tile()  # Current position of the AI
	var target_tile = target.get_current_tile()  # Target's current position
	
	# Get all adjacent tiles to the target (tiles around the target character)
	var adjacent_tiles = [
		target_tile + Vector2i(0, 1),  # Below
		target_tile + Vector2i(0, -1), # Above
		target_tile + Vector2i(1, 0),  # Right
		target_tile + Vector2i(-1, 0)  # Left
	]
	
	# Filter the adjacent tiles that are walkable and not occupied by obstacles or other characters
	var valid_adjacent_tiles = []
	for tile in adjacent_tiles:
		if MapServices.is_tile_walkable(tile) and MapServices.get_characters_on_tile(tile).size() == 0:
			valid_adjacent_tiles.append(tile)

	# If there are no valid adjacent tiles, return without moving
	if valid_adjacent_tiles.size() == 0:
		print("No valid adjacent tiles to move towards.")
		_end_turn_early()
		return

	# Movement range (maximum distance the AI can move in one turn)
	var movement_range = character.character_data.movement_range 
	var distance_travelled = 0  # Initialize the distance travelled by the AI

	# Go through the valid adjacent tiles and try to find a path to one of them
	var final_tile = null  # The tile the AI will move to
	var current_tile = current_tile_pos  # Starting from the current tile position

	# Loop through the valid adjacent tiles and use A* pathfinding to move towards one
	for tile in valid_adjacent_tiles:
		var path = MapServices.navigation_astar(current_tile, tile)  # Get A* path to the tile
		
		if path.size() > 0:
			# Move as far as the AI's movement range allows
			var distance_to_travel = 0
			var next_tile = current_tile
			for path_tile in path:
				# Calculate the distance to the next tile in the path
				distance_to_travel += next_tile.distance_to(path_tile)
				
				# If the AI has enough movement left, move to the next tile
				if distance_to_travel <= movement_range:
					next_tile = path_tile
				else:
					break

			final_tile = next_tile  # Mark the final tile based on movement range
			break  # Take the first valid path found

	# If we have a valid final tile, move the AI towards it
	if final_tile:
		# Check if the final tile is walkable and not occupied by the player
		if MapServices.is_tile_walkable(final_tile) and MapServices.get_characters_on_tile(final_tile).size() == 0:
			move_action.perform_action(final_tile)
			#var move_command = CommandMove.new(character, final_tile)
			#if move_command.is_valid():
				#var command_queue = CommandQueue.new()
				#command_queue.add_command(move_command)
				#MapServices.execute_command_queue(command_queue)
				#print("AI moved", character.name, "to adjacent tile", final_tile)
		#else:
			#print("Final tile is either occupied or blocked.")
		else:
			_end_turn_early()
	else:
		print("No valid path to an adjacent tile near", target.name)
		_end_turn_early()
