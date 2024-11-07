class_name Force

# Properties
var _characters: Array[Character] # an array of Character objects
var _death_list: Array[Character] #array for dead characters
var name: String # name of the force

func _init(n: String, c: Array[Character] = []) -> void:
	name = n
	_characters = c	#shallow copy, references Character objects directly
	
# Adds a Character to the _characters array, returns added Character
func add_character(c: Character) -> Character:
	_characters.append(c)
	return c
	
# Removes a Character from the force, returns removed Character. 
# *Assumes always valid input*
func remove_character(c: Character) -> Character:
	if c in _characters: # search for the character
		_characters.erase(c)	# remove the character
	return c
	
func add_to_death_list(c: Character) -> Character:
	_death_list.append(c)
	_characters.erase(c)
	return c

func remove_from_death_list(c: Character) -> Character:
	_death_list.erase(c)
	_characters.append(c)
	return c
	
# If the passed character is in the array, return true
func has_character(c: Character) -> bool:
	if c in _characters:
		return true
	return false
	
func has_dead_character(c: Character) -> bool:
	if c in _death_list:
		return true
	return false
	
# If there is a Character in the force with unspent points, return true
func has_character_with_ap() -> bool:
	for c in _characters:
		if c.get_action_points() > 0:
			return true
	return false
	
# Sets every Character's AP to 1
func refresh_action_points() -> void:
	for c in _characters:
		c.refresh_action_points()
		
func get_characters() -> Array[Character]:
	return _characters

# this command is called in the resolve section of end fore command
func end_force_turn_resolve_commands() -> CommandQueue:
	var turn_end_commands_queue = CommandQueue.new()
	for c in _characters:
		turn_end_commands_queue.add_command_queue(c.end_character_turn_resolve_commands())
	return turn_end_commands_queue
	

func get_occupied_tiles() -> Array[Vector2i]:
	# returns an array of all the tiles that the living characters occupy
	var occupied_tiles: Array[Vector2i]
	for c in _characters:
		occupied_tiles.append(c.get_current_tile())
	return occupied_tiles
