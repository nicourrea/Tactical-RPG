extends Node2D

# var characters: Array[Character]
var map: TileMapLayer

# animations to give the characters
@export var bluedude: SpriteFrames
@export var redguy: SpriteFrames

# number of characters we want
@export var amt_characters: int
@onready var selection_area: Node2D = $Services/SelectionArea
@onready var character_selector: Node2D = $Services/CharacterSelector
@onready var navigation: Node = $Services/Navigation
@onready var action_gui: Node = $ActionGui  # Reference to the Action GUI node


# Stores the currently selected character, null if no character is selected
var selected_character_: Character

# list of forces, as well as index of active force
var forces: Array[Force]
var _index_of_active_force: int = 0
var active_force: Force :
	get:
		return forces[_index_of_active_force]

# stores the node of the selector which is currently active, i.e. the player is 
# picking a target for one of their actions
var active_selector_ = null

# handles command execution and control the command timeline
var _command_executor: CommandExecutor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.selected_character_ = null
	
	# create two forces, the 'player' force is blue, while the 'enemy' is red
	# the player controls both atm
	var player_force: Force = Force.new("Player")
	var enemy_force: Force = Force.new("Enemy")
	forces = [player_force, enemy_force]  # the order of this array dictacts turn order of the forces
	
	# spawn in the number of characters we want, 
	# the npc characters will eventually be spawned by the map
	# while the player force will be dependent on the party they bring
	for i in range(amt_characters):
		# load character data
		
		# split into teams
		if i % 2 == 0:
			var character_data: CharacterData = CharacterData.new(bluedude)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			player_force.add_character(c)
			c.character_data.force = "player"
		else:
			var character_data: CharacterData = CharacterData.new(redguy)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			enemy_force.add_character(c)
			c.character_data.force = "enemy"
	
	self.map = %map_01
  	# give starting positions to the characters
	var x: int = 0
	var y: int = 0
	
	# move characters onto the map, the tiles alignment is weakly enforced
	# so its important to be careful when moving them
	for f in forces:
		for c in f.get_characters():
			self.move_character_to_clicked_tile(c, Vector2i(100+y, 100+x))
			x += 32
		x = 0
		y += 64
		
	MapServices.load_level_node(self)
	
	_command_executor = CommandExecutor.new()
	
	navigation.load_navigation(map, forces)
	
	# Connect ActionGUI signals to handle button presses
	action_gui.connect("move_action_selected", Callable(self, "_on_move_action"))
	action_gui.connect("attack_action_selected", Callable(self, "_on_attack_action"))

	
	# Hide the ActionGUI initially
	action_gui.hide_gui()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			$CharacterGui.hide()
			var mouse_location: Vector2i = get_global_mouse_position()
			# if there is a active selector, pass on this click to it
			if active_selector_ != null:
				active_selector_.process_click(mouse_location)
				active_selector_ = null
				return
			# check to see if any characters got clicked, then store it in clicked_character_
			var clicked_character_ = self.check_character_clicked_(mouse_location)
			
			# if the character that was clicked can be selected, make it selected
			if clicked_character_ != null:
				if is_selectable(clicked_character_):
					set_selected_character_(clicked_character_)
					
		# same as above, but for right clicks
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			var mouse_location: Vector2i = get_global_mouse_position()
			# if there is a active selector, pass on this click to it
			if active_selector_ != null:
				active_selector_.process_click(mouse_location)
				active_selector_ = null
				return
			# check to see if any characters got clicked, then store it in clicked_character_
			var clicked_character_ = self.check_character_clicked_(mouse_location)
			
			# if the character that was clicked can be selected, make it selected
			# Also show the character GUI and fill in the data
			if clicked_character_ != null:
				if is_selectable(clicked_character_):
					set_selected_character_(clicked_character_)
					if clicked_character_.character_data.force == "enemy":
						var texture_gui = get_node("CharacterGui/TextureRect")
						var enemy_gui = load("res://Assets/Sprites/Characters/Character GUIs/Enemy Character Info Gui.png")
						texture_gui.texture = enemy_gui
					else:
						var texture_gui = get_node("CharacterGui/TextureRect")
						var player_gui = load("res://Assets/Sprites/Characters/Character GUIs/Player Character Info Gui.png")
						texture_gui.texture = player_gui
					$CharacterGui.show()
					$CharacterGui/CharName.text = clicked_character_.get_char_name()
					$CharacterGui/HP.text = str(clicked_character_.get_hp(), " / ", clicked_character_.character_data.max_hp)
					$CharacterGui/FORCE.text = clicked_character_.character_data.force
	
	# procces nonclick events, 
	# the action keybinds will be expected to move to the action gui when that is created
	elif event.is_action_pressed("basic_move") and selected_character_ != null and active_selector_ == null:
		print("load Move action")
		selected_character_.start_move_action()
	elif event.is_action_pressed("basic_attack") and selected_character_ != null and active_selector_ == null:
		selected_character_.start_basic_attack_action()
		print("load attack action")
	elif event.is_action_pressed("undo_action", true) and active_selector_ == null:
		set_selected_character_(null)
		_command_executor.undo_action()
	elif event.is_action_pressed("redo_action", true) and active_selector_ == null:
		set_selected_character_(null)
		_command_executor.redo_action()
	elif event.is_action_pressed("end_turn", true) and active_selector_ == null:
		print("ending forces turn")
		set_selected_character_(null)
		end_active_force_turn()


func check_character_clicked_(global_pose: Vector2i) -> Character:
	# returns the character that overlaps with the position given
	# returns null if no character is clicked
	for f in forces:
		for c in f.get_characters():
			if(c.global_point_in_hitbox(global_pose)):
				return c
	return null


func end_character_action(character: Character) -> void:
	# This gets called at the very end of the action when the command queue gets sent to the 
	# command executer. the commands would have already been executed
	# todo we should get rid of the set_selected_character_(null) when we allow a character
	# with no actions points to be selected
	set_selected_character_(null)
	return


# checks for character death and manages it
func kill_character(character: Character) -> void:
	# Remove from map, but don't free the node
	character.hide()
	var character_force = get_character_force(character)
	character_force.add_to_death_list(character)
	print(character.name, " has died.")

# this function allows you to re-add the character later if needed, possibly?
func unkill_character(character: Character) -> void:
	character.show()
	var character_force = get_dead_character_force(character)
	character_force.remove_from_death_list(character)
	print(character.name, " has been revived.")


func end_turn() -> void:
	# call when all forces finished their turn
	# good time to increment turn counters and stuff
	pass


func get_character_force(character: Character) -> Force:
	# returns the force the character is part of
	for f in forces:
		if f.has_character(character):
			return f
	print("ERROR, character is not in a force")
	assert(false)
	return forces[0]

func get_dead_character_force(character: Character) -> Force:
	# returns the force the character is part of
	for f in forces:
		if f.has_dead_character(character):
			return f
	print("ERROR, character is not in a force")
	assert(false)
	return forces[0]


func is_selectable(character_: Character) -> bool:
	# returns whether or not a character can be selected and controlled
	if character_ == null:
		return false
	
	if not active_force.has_character(character_):
		return false
		
	if character_.get_action_points() == 0:
		return false
		
	return true


func set_selected_character_(character_: Character):
	# Check if the passed-in character is null or the same as the current selection
	if character_ != selected_character_:
		# If there was a previously selected character, unselect it
		if selected_character_ != null:
			selected_character_.unselect()
		
		# Set the new selected character and highlight it
		selected_character_ = character_
		if selected_character_ != null:
			selected_character_.select()
			
			# Show action buttons for the selected character
			action_gui.show_actions([
				{"name": "Move"},    # Define actions with a "name" key for display
				{"name": "Attack"},
				{"name": "Use Item"}
			])
		else:
			# If the new selection is null, hide the action GUI
			action_gui.hide_gui()
	else:
		# Unselect the character and hide the action GUI
		if selected_character_ != null:
			selected_character_.unselect()
		selected_character_ = null
		action_gui.hide_gui()




	# Print the selected character's name for debugging
	print("Selected Character:", selected_character_.name if selected_character_ else "None")



func move_character(character: Character, xy: Vector2i) -> void:
	# move the passed character to the x and y coordinate, global_coordinate, 
	# this function does not update the internal character's tracked current tile
	# nor does this function ensure that the character moves to the center of the tile
	# instead, call move_character_to_clicked_tile, or move_character_to_tile
	character.position.x = xy.x
	character.position.y = xy.y


func move_character_to_clicked_tile(character: Character, clicked_pose: Vector2i) -> void:
	# moves the character passed in to the tile corresponding to the clicked_pose
	# use this function to move a character to the center of the clicked tile
	
	# get index of the cell clicked
	var clicked_cell_index: Vector2i = self.map.get_icell_from_global_coordinate(clicked_pose)
	move_character_to_tile(character, clicked_cell_index)


func move_character_to_tile(character: Character, tile_index: Vector2i) -> void:
	# get global position of the point we want to move to
	var global_center_tile_pose: Vector2i = self.map.get_global_center_from_index(tile_index)
	if(self.map.get_cell_tile_data(tile_index).get_custom_data("Walkable")):
		character.move_to_tile(tile_index)
		# move the character to that position
		move_character(character, global_center_tile_pose)

# tempory array indicating what tiles a character can move to, relative to the character
# this is a stand in for a flood file algorithm 
var valid_tiles = [[0, 0], [1, 0], [0, 1], [-1, 0], [0, -1], [2, 0], [1, 1], [0, 2], [-1, 1], [-2, 0], [-1, -1], [0, -2], [1, -1], [3, 0], [2, 1], [1, 2], [0, 3], [-1, 2], [-2, 1], [-3, 0], [-2, -1], [-1, -2], [0, -3], [1, -2], [2, -1], [4, 0], [3, 1], [2, 2], [1, 3], [0, 4], [-1, 3], [-2, 2], [-3, 1], [-4, 0], [-3, -1], [-2, -2], [-1, -3], [0, -4], [1, -3], [2, -2], [3, -1]]

func navigation_flood_fill(character: Character, movement: int) -> Array[Vector2i]:
	return navigation.navigation_character_movement(character, movement)


# starts the tile selector, should only be called by the actions
func load_tile_selector(tiles: Array[Vector2i], action_callback: Callable, color_highlight: Color):
	selection_area.load_tile_selector(tiles, action_callback, tiles, color_highlight)
	active_selector_ = selection_area


# starts the character selector, should only be called by the actions
func load_character_selector(characters: Array[Character], action_callback: Callable, in_range_tiles: Array[Vector2i], color_highlight: Color):
	character_selector.load_character_selector(characters, action_callback, in_range_tiles, color_highlight)
	active_selector_ = character_selector
	

func get_opposing_characters(character: Character):
	# returns all the characters that opposing the passed in character
	var opposing_characters: Array[Character]
	for f in forces:
		if f.has_character(character):
			continue
		f.get_characters()
		opposing_characters.append_array(f.get_characters())
	return opposing_characters


func characters_in_range(characters: Array[Character], tiles: Array[Vector2i]) -> Array[Character]:
	# returns all of the passed in characters that are in the list of tiles passed in
	var in_range_characters: Array[Character]
	for c in characters:
		if c.get_current_tile() in tiles:
			in_range_characters.append(c)
	return in_range_characters


func execute_command_queue(command_queue: CommandQueue):
	# executes all of the commands if appropiate and adds them to the command timeline
	_command_executor.exec_command_queue(command_queue)


func end_active_force_turn():
	# ends the forces turn, executing all commands that happen at the end of turn
	# and sets the next force as the active force
	var index_of_next_force: int = (_index_of_active_force + 1) % len(forces)
	var cmd_queue: CommandQueue = CommandQueue.new()
	cmd_queue.add_command(CommandEndTurn.new(active_force, forces[index_of_next_force]))
	print(" end turn", _index_of_active_force ,index_of_next_force)
	execute_command_queue(cmd_queue)


func set_active_force(force: Force) -> void:
	# sets the passed in force as the active force
	# since we need to track the index of the force in the forces array to implement turn order
	# we first need to find the index of the passed in force
	var index_of_passed_force: int = 0
	print(force)
	for f in forces:
		print(index_of_passed_force, " ", f)
		if is_same(f, force):
			_index_of_active_force = index_of_passed_force
			return
		index_of_passed_force += 1
	assert(false, "Force does not exist in forces array")
	
# Implement the action methods for each button press
func _on_move_action():
	if selected_character_ != null:
		print("Executing Move action from GUI")
		selected_character_.start_move_action()

func _on_attack_action():
	if selected_character_ != null:
		print("Executing Attack action from GUI")
		selected_character_.start_basic_attack_action()

# End turn handling, still triggered by key "0"
