extends Node

# var characters: Array[Character]
var map: TileMapLayer

# animations to give the characters
@export var bluedude: SpriteFrames
@export var redguy: SpriteFrames

# number of characters we want
@export var amt_characters: int


# Stores the currently selected character, null if no character is selected
var selected_character_: Character
var forces: Array[Array]
var _index_of_active_force: int = 0
var active_force: Array[Character] :
	get:
		return forces[_index_of_active_force]



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	self.selected_character_ = null
	
	var player_force: Array[Character]
	var enemy_force: Array[Character]
	forces = [player_force, enemy_force]
	
	# spawn in the number of characters we want
	for i in range(amt_characters):
		# load character data
		
		# split into teams
		if i % 2 == 0:
			var character_data: CharacterData = CharacterData.new(bluedude)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			player_force.append(c)
		else:
			var character_data: CharacterData = CharacterData.new(redguy)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			enemy_force.append(c)
	
	self.map = %map_01
  	# give starting positions to the characters
	var x: int = 0
	var y: int = 0
	
	for f in forces:
		for c in f:
			self.move_character_to_clicked_tile(c, Vector2i(100+y, 100+x))
			x += 32
		x = 0
		y += 64

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			# click event
			# check to see if any characters got clicked, then store it in clicked_character_
			var clicked_character_ = self.check_character_clicked_(event.global_position)
			
			if clicked_character_ != null:
				if is_selectable(clicked_character_):
					set_selected_character_(clicked_character_)
				elif can_attack_selected(clicked_character_):
					print("character ", clicked_character_, " attacks ", selected_character_)
					PlayerAttack.attack(selected_character_, clicked_character_)
					end_character_turn()
			else:
				# character was not clicked
				if self.selected_character_ != null:
					# move selected character
					move_character_to_clicked_tile(self.selected_character_, event.position)
					end_character_turn()
				else:
					# a tile was clicked, but no character is currently selected
					pass
			
func check_character_clicked_(global_pose: Vector2i) -> Character:
	# returns the character that was clicked
	# returns null if no character is clicked
	for f in forces:
		for c in f:
			if(c.global_point_in_hitbox(global_pose)):
				return c
	return null
	
func end_character_turn() -> void:
	# temp implementation of end_character_turn
	# for now when the characters ends it turn, the force ends it turn
	selected_character_.spend_action()
	set_selected_character_(null)
	if not has_character_with_ap(active_force):
		end_force_turn()
	
func has_character_with_ap(force) -> bool:
	for c in force:
		if c.get_action_points():
			return true
	return false
	
func end_force_turn() -> void:
	# temp implementation of end_force_turn
	# add end_turn() func when each force has ended their turn
	print("ending force ", _index_of_active_force, "'s turn")
	for c in active_force:
		c.refresh_action_points()
	_index_of_active_force = (_index_of_active_force + 1) % len(forces)
	
func end_turn() -> void:
	# call when all forces finished their turn
	pass


func move_character_to_clicked_tile(character: Character, clicked_pose: Vector2i) -> void:
	# moves the character passed in to the tile corresponding to the clicked_pose
	# use this function to move a character to the center of the clicked tile
	
	# get index of the cell clicked
	var clicked_cell_index: Vector2i = self.map.get_icell_from_global_coordinate(clicked_pose)
	
	# get global position of the point we want to move to
	var global_center_tile_pose: Vector2i = self.map.get_global_center_from_index(clicked_cell_index)
	if(self.map.get_cell_tile_data(clicked_cell_index).get_custom_data("Walkable")):
		# move the character to that position
		move_character(character, global_center_tile_pose)
	
func can_attack_selected(character_: Character) -> bool:
	# a character is allowed to attack another character if they are apart of two different forces
	if character_ == null or selected_character_ == null:
		return false
	# check to see if the two characters are apart of the same force
	if is_same(get_character_force(character_), get_character_force(selected_character_)):
		return false
	return true
		
	
func get_character_force(character: Character) -> Array[Character]:
	# returns the force the character is part of
	for f in forces:
		if character in f:
			return f
	print("ERROR, character is not in a force")
	return forces[0]

func is_selectable(character_: Character) -> bool:
	if character_ == null:
		return false
	
	if character_ not in active_force:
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
	
	
	
