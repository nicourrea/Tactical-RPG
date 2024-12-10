extends Node2D

var DEBUG := false

# const Character = preload("res://Scripts/character.gd")  
# this is for debuging, we need to have a character to test
@export var bluedude: SpriteFrames
@export var redguy: SpriteFrames

@onready var outline: TileMapLayer = $outline
@onready var background: TileMapLayer = $background
var selected_cells: Array[Vector2i] = []
var active_callback: Callable = Callable()

var valid_characters: Array[Character] = []
var in_range_characters: Array[Vector2i] = []

# Called when the node enters the scene tree for the first time.
func _ready():
	if DEBUG:
		# 
		var character_data: CharacterData = CharacterData.new(bluedude)
		var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
		add_child(c)
		character_data = CharacterData.new(redguy)
		var c2: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
		add_child(c2)
		c.move_to_tile(Vector2i(1,1))
		c.move_local_x(32+16)
		c.move_local_y(32+16)
		c2.move_to_tile(Vector2i(1,2))
		c2.move_local_x(64+16)
		c2.move_local_y(64+16)
		load_character_selector([c], hello, [Vector2i(1,1), Vector2i(1,2),Vector2i(2,2)])
		c.highlight_for_targeting()
	else:
		set_process_input(false)

# Handle mouse input events
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			process_click(event.global_position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			process_right_click(event.global_position)

# Character selector specific methods
func load_character_selector(valid_list: Array[Character], callback: Callable, in_range_list: Array[Vector2i], color_highlight: Color = Color(1,1,1,1)):
	# Highlight in-range characters with a different, lighter color
	_display_characters(valid_list)
	_display_cells(in_range_list)
	valid_characters = valid_list
	in_range_characters = in_range_list
	active_callback = callback
	outline.modulate = color_highlight
	background.modulate = color_highlight

# Detect right click on characters and invoke the callback if clicked on valid character
func process_right_click(click_location: Vector2):
	for character in valid_characters:
		if character.global_point_in_hitbox(click_location):
			show_character_gui(character)
			return true
	
	# No valid character selected, cancel selection
	clear_character_highlights()
	active_callback = Callable()
	return false

# Detect click on characters and invoke the callback if clicked on valid character
func process_click(click_location: Vector2):
	if not is_active():
		print("Character selector is not active. Cannot select characters.")
		return false  

	for character in valid_characters:
		if character.global_point_in_hitbox(click_location):
			# Character was clicked, call callback and clear highlights
			clear_character_highlights()
			active_callback.call(character)
			active_callback = Callable()  
			return true
	
	# No valid character selected, cancel selection
	clear_character_highlights()
	active_callback = Callable()
	return false
	
# Show the appropriate character GUI when right clicked
func show_character_gui(c):
	if c.character_data.force == "player":
		# Load and display character GUI
		var gui_scene = load("res://Scenes/gui/character_gui.tscn").instantiate()
		get_tree().root.add_child(gui_scene)
		# Update GUI with character information
		$"../../CharacterGui/CharName".text = "tony"
		#c.character_data.name

		## Lock GUI to the right side of the screen
		#gui_scene.rect_position = Vector2(
			#screen_size.x - gui_scene.rect_size.x, 
			#(window_size.y - gui_scene.rect_size.y) / 2
		#)


# Clear highlights from all characters
func clear_character_highlights():
	for character in valid_characters:
		character.unhighlight_for_targeting()

	_clear_all_cells()

# Check if the selector is active
func is_active() -> bool:
	return not active_callback.is_null()

# Display character highlights for valid and in-range characters
func _display_characters(valid_chars: Array[Character]):
	for character in valid_chars:
		character.highlight_for_targeting()

# remove all of the selection tiles
func _clear_all_cells() -> void:
	selected_cells.clear()
	background.clear()
	outline.clear()

# Deactivate the selector
func cancel_selector():
	clear_character_highlights()
	active_callback = Callable()

# Test function
func hello(arg: Character):
	print('Hello ', arg)

func _display_cells(cells: Array[Vector2i]):
	# display the background and border for the selection window
	print("displaying cells ", cells)
	# the outline uses 16x16 so we will to convert the background cells, which is 32x32
	var outline_cells: Array[Vector2i]
	for cell in cells:
		if cell in selected_cells:
			continue
		selected_cells.append(cell)
		# get the four corresponding outline tiles and store it for later use
		outline_cells.append_array(_expand_point(cell))
		# draw background cells
		background.set_cell(cell, 3, Vector2i(0,0))
	# draw outline cells
	_display_outline(outline_cells)
	
# returns the 4 little tiles that make up the larger tile, used for getting outline tiles locations
func _expand_point(cell: Vector2i) -> Array[Vector2i]:
	# shift x and y, because the outline is in 16x16 and the background is 32x32
	var x = cell.x * 2
	var y = cell.y * 2
	return [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x, y+1), Vector2i(x + 1, y+1)]
	

# shows the outline tiles on screen
func _display_outline(cells: Array[Vector2i]):
	# the terrain settings handle whether the ouline should be a straight line or a corner
	outline.set_cells_terrain_connect(cells, 0, 0)
	
