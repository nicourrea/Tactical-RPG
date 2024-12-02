extends Node
class_name CommanderAI

var enemy_force: Force
var player_force: Force

# Initialize the CommanderAI with enemy and player forces
func set_forces(enemy_force_instance: Force, player_force_instance: Force) -> void:
	enemy_force = enemy_force_instance
	player_force = player_force_instance

# Take turn for the enemy force by assigning goals and letting characters act
func take_turn():
	# Assign goals and take actions for each character
	assign_goals()
	for character in enemy_force.get_characters():
		if character.is_alive() and character.get_action_points() > 0:
			print("AI deciding action for", character.name)
			character.character_ai.decide_action(player_force)
			

func take_single_turn():
	assign_goals()
	for character in enemy_force.get_characters():
		if character.is_alive() and character.get_action_points() > 0:
			print("AI deciding action for", character.name, " ",character.get_action_points())
			character.character_ai.decide_action(player_force)
			return true
	return false

# Analyze the battlefield and assign goals to each character
func assign_goals():
	for character in enemy_force.get_characters():
		if character.is_alive():
			var closest_target = find_closest_target(character, player_force)
			if closest_target:
				if character.get_current_tile().distance_to(closest_target.get_current_tile()) > 1:
					character.character_ai.set_goal("move")
				else:
					character.character_ai.set_goal("attack")

# Finds the closest player character to the enemy character
func find_closest_target(enemy_character: Character, player_force: Force) -> Character:
	var closest_target = null
	var min_distance = INF
	
	for player_character in player_force.get_characters():
		if player_character.is_alive():
			var distance = enemy_character.get_current_tile().distance_to(player_character.get_current_tile())
			if distance < min_distance:
				min_distance = distance
				closest_target = player_character
				
	return closest_target
