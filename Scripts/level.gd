extends Node

var characters: Array[Character]
var map: TileMapLayer

# animations to give the characters
@export var frames: SpriteFrames

# number of characters we want
@export var amt_characters: int


# Stores the currently selected character, null if no character is selected
# suggestion: add a setter to automatically perform required actions to swap selected_character 
var selected_character_: Character


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# todo using null seems too risky imo, thinking of other solutions to having nothing selected
	# perhaps have a default selected character that does nothing, dont really like that though
	# gonna keep nullablilty to be hinted by the name
	# trailing underscore means variable could be null, and should, always test for null before using
	
	self.selected_character_ = null
	
	
	
	# spawn in the number of characters we want
	for i in range(amt_characters):
		# load character data
		var character_data: CharacterData = CharacterData.new(frames)
		var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
		add_child(c)
		characters.append(c)
		
	print(characters)
	
	self.map = %map_01
  	# give starting positions to the characters
	var x: int = 0
	for c in characters:
		self.move_character_to_clicked_tile(c, Vector2i(100, 100+x))
		x += 32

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
				# a character was clicked, for now just make it the selected unit
				if self.selected_character_ == clicked_character_:
					# unselect character
					self.selected_character_.unselect()
					self.selected_character_ = null
				else:
					# swap selected character
					if self.selected_character_ != null:
						self.selected_character_.unselect()
					self.selected_character_ = clicked_character_
					self.selected_character_.select()
			else:
				# character was not clicked
				if self.selected_character_ != null:
					# move selected character
					move_character_to_clicked_tile(self.selected_character_, event.position)
				else:
					# a tile was clicked, but no character is currently selected
					pass
			
func check_character_clicked_(global_pose: Vector2i) -> Character:
	for c in characters:
		if(c.global_point_in_hitbox(global_pose)):
			return c
	return null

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
	
	

func move_character(character: Character, xy: Vector2i) -> void:
	# move the passed character to the x and y coordinate, global_coordinate
	character.position.x = xy.x
	character.position.y = xy.y
	
	
	
