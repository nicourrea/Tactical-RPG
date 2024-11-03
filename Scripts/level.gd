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


# Stores the currently selected character, null if no character is selected
var selected_character_: Character
var forces: Array[Force]
var _index_of_active_force: int = 0
var _command_executor: CommandExecutor
var active_force: Force :
	get:
		return forces[_index_of_active_force]

var active_selector_ = null



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(MapServices)
	
	self.selected_character_ = null
	
	var player_force: Force = Force.new("Player")
	var enemy_force: Force = Force.new("Enemy")
	forces = [player_force, enemy_force]
	
	# spawn in the number of characters we want
	for i in range(amt_characters):
		# load character data
		
		# split into teams
		if i % 2 == 0:
			var character_data: CharacterData = CharacterData.new(bluedude)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			player_force.add_character(c)
		else:
			var character_data: CharacterData = CharacterData.new(redguy)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			enemy_force.add_character(c)
	
	self.map = %map_01
  	# give starting positions to the characters
	var x: int = 0
	var y: int = 0
	
	for f in forces:
		for c in f.get_characters():
			self.move_character_to_clicked_tile(c, Vector2i(100+y, 100+x))
			x += 32
		x = 0
		y += 64
		
	MapServices.load_level_node(self)
	_command_executor = CommandExecutor.new()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			var mouse_location: Vector2i = get_global_mouse_position()
			# click event
			if active_selector_ != null:
				active_selector_.process_click(mouse_location)
				active_selector_ = null
				return
			# check to see if any characters got clicked, then store it in clicked_character_
			var clicked_character_ = self.check_character_clicked_(mouse_location)
			
			if clicked_character_ != null:
				if is_selectable(clicked_character_):
					set_selected_character_(clicked_character_)
	elif event.is_action_pressed("basic_move") and selected_character_ != null and active_selector_ == null:
		print("load Move action")
		selected_character_.start_move_action()
	elif event.is_action_pressed("basic_attack") and selected_character_ != null and active_selector_ == null:
		selected_character_.start_basic_attack_action()
		print("load attack action")
	elif event.is_action_pressed("undo_action", true) and active_selector_ == null:
		_command_executor.undo_action()
	elif event.is_action_pressed("redo_action", true) and active_selector_ == null:
		_command_executor.redo_action()
	elif event.is_action_pressed("end_turn", true) and active_selector_ == null:
		print("ending forces turn")
		end_active_force_turn()

			
func check_character_clicked_(global_pose: Vector2i) -> Character:
	# returns the character that was clicked
	# returns null if no character is clicked
	for f in forces:
		for c in f.get_characters():
			if(c.global_point_in_hitbox(global_pose)):
				return c
	return null
	
func end_character_turn(character: Character) -> void:
	# temp implementation of end_character_turn
	# for now when the characters ends it turn, the force ends it turn

	set_selected_character_(null)
	return
	#if not active_force.has_character_with_ap():
		#end_force_turn()

# checks for character death and manages it
func check_character_death(character: Character) -> void:
	if character.get_hp() <= 0:
		# Remove from map, but don't free the node
		character.hide()
		var character_force = get_character_force(character)
		character_force.add_to_death_list(character)
		print(character.name, " has died.")

# this function allows you to re-add the character later if needed, possibly?
func undo_death(character: Character) -> void:
	character.show()
	var character_force = get_character_force(character)
	character_force.remove_from_death_list(character)
	print(character.name, " has been revived.")
	
func has_character_with_ap(force) -> bool:
	for c in force:
		if c.get_action_points():
			return true
	return false
	
func end_force_turn() -> void:
	assert(false)
	# temp implementation of end_force_turn
	# add end_turn() func when each force has ended their turn
	print("ending force ", _index_of_active_force, "'s turn")
	active_force.refresh_action_points()
	_index_of_active_force = (_index_of_active_force + 1) % len(forces)
	
func end_turn() -> void:
	# call when all forces finished their turn
	pass


func move_character_to_clicked_tile(character: Character, clicked_pose: Vector2i) -> void:
	# moves the character passed in to the tile corresponding to the clicked_pose
	# use this function to move a character to the center of the clicked tile
	
	# get index of the cell clicked
	var clicked_cell_index: Vector2i = self.map.get_icell_from_global_coordinate(clicked_pose)
	move_character_to_tile(character, clicked_cell_index)
			
	
func can_attack_selected(character_: Character) -> bool:
	# a character is allowed to attack another character if they are apart of two different forces
	if character_ == null or selected_character_ == null:
		return false
	# check to see if the two characters are apart of the same force
	if is_same(get_character_force(character_), get_character_force(selected_character_)):
		return false
	return true
		
	
func get_character_force(character: Character) -> Force:
	# returns the force the character is part of
	for f in forces:
		if f.has_character(character):
			return f
	print("ERROR, character is not in a force")
	return forces[0]

func is_selectable(character_: Character) -> bool:
	if character_ == null:
		return false
	
	if not active_force.has_character(character_):
		return false
		
	if character_.get_action_points() == 0:
		return false
		
	return true

func set_selected_character_(character_: Character):
	# sets the passed in character to the selected character then returns that selected character
	# if the character passed in is the same as the selected character set selected_character to null
	# if passed in character is null, unselect character and return null
	if character_ == null:
		if selected_character_ != null:
			# unselect character
			selected_character_.unselect()
			selected_character_ = null
		return selected_character_  # selected_character_ is always null here
	print("Clicked character ap", character_.get_action_points())
	if character_ == selected_character_:

		# unselect character and set to null, selected_character_ cant be null here
		if selected_character_ != null:
			selected_character_.unselect()
			selected_character_ = null
		return selected_character_  # selected_character_ is always null here
		
	# here we know that the selected_characters is going to be set to a character
	if selected_character_ != null:
		selected_character_.unselect()
	selected_character_ = character_
	selected_character_.select()
	return selected_character_
		

func move_character(character: Character, xy: Vector2i) -> void:
	# move the passed character to the x and y coordinate, global_coordinate
	character.position.x = xy.x
	character.position.y = xy.y


# func start_move_action(character: Character) -> void:
# 	load_move_selector(character)


func move_character_to_tile(character: Character, tile_index: Vector2i) -> void:
	# get global position of the point we want to move to
	var global_center_tile_pose: Vector2i = self.map.get_global_center_from_index(tile_index)
	if(self.map.get_cell_tile_data(tile_index).get_custom_data("Walkable")):
		character.move_to_tile(tile_index)
		# move the character to that position
		move_character(character, global_center_tile_pose)

var valid_tiles = [[0, 0], [1, 0], [0, 1], [-1, 0], [0, -1], [2, 0], [1, 1], [0, 2], [-1, 1], [-2, 0], [-1, -1], [0, -2], [1, -1], [3, 0], [2, 1], [1, 2], [0, 3], [-1, 2], [-2, 1], [-3, 0], [-2, -1], [-1, -2], [0, -3], [1, -2], [2, -1], [4, 0], [3, 1], [2, 2], [1, 3], [0, 4], [-1, 3], [-2, 2], [-3, 1], [-4, 0], [-3, -1], [-2, -2], [-1, -3], [0, -4], [1, -3], [2, -2], [3, -1]]

func move_tiles(character: Character) -> Array[Vector2i]:
	# stand in function for flood fill navigation
	var all_tiles: Array[Vector2i]
	var character_x = character.get_current_tile().x
	var character_y = character.get_current_tile().y
	for valid_tile in valid_tiles:
		var absolute_tile = Vector2i(valid_tile[0] + character_x, valid_tile[1] + character_y)
		var target_tile = self.map.get_cell_tile_data(absolute_tile)
		if(self.map.get_cell_tile_data(absolute_tile) != null):
			if(target_tile.get_custom_data("Walkable")):
				all_tiles.append(absolute_tile)
	# remove cells that contain players
	for force in forces:
		for c in force.get_characters():
			all_tiles.erase(c.get_current_tile())
	return all_tiles

func get_character_move_callback(character: Character) -> Callable:
	# wrapper class for making the move function have the character already passed in
	# this is because the selector is going to call the move_character_to_tile
	# with just the clicked tile index
	var character_move_function: Callable = func move_this_character(x):
		move_character_to_tile(character, x)
		end_character_turn(character)
	return character_move_function
	
# func load_move_selector(character: Character):
	# activate the tile selector
	# load_tile_selector(move_tiles(character), get_character_move_callback(character))
	
func load_tile_selector(tiles: Array[Vector2i], action_callback: Callable, color_highlight: Color):
	selection_area.load_tile_selector(tiles, action_callback, tiles, color_highlight)
	active_selector_ = selection_area
	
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
	var in_range_characters: Array[Character]
	for c in characters:
		if c.get_current_tile() in tiles:
			in_range_characters.append(c)
	return in_range_characters


func execute_command_queue(command_queue: CommandQueue):
	_command_executor.exec_command_queue(command_queue)


func end_active_force_turn():
	var index_of_next_force: int = (_index_of_active_force + 1) % len(forces)
	var cmd_queue: CommandQueue = CommandQueue.new()
	cmd_queue.add_command(EndTurnCommand.new(active_force, forces[index_of_next_force]))
	print(" end turn", _index_of_active_force ,index_of_next_force)
	execute_command_queue(cmd_queue)
	
func set_active_force(force: Force) -> void:
	var index_of_passed_force: int = 0
	print(force)
	for f in forces:
		print(index_of_passed_force, " ", f)
		if is_same(f, force):
			_index_of_active_force = index_of_passed_force
			return
		index_of_passed_force += 1
	assert(false, "Force does not exist in forces array")
			
	
