extends Node2D


const Character = preload("res://Scripts/character.gd")  

@onready var outline: TileMapLayer = $outline
@onready var background: TileMapLayer = $background
var selected_cells: Array[Vector2i] = []
var active_callback: Callable = Callable()

var valid_characters: Array[Character] = []
var in_range_characters: Array[Character] = []

var DEBUG := false

# Called when the node enters the scene tree for the first time.
func _ready():
	if DEBUG:
		# 
		load_character_selector([], hello, [])
	else:
		set_process_input(false)

# Handle mouse input events
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			get_character_from_click(event.global_position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			cancel_selector()

# Character selector specific methods
func load_character_selector(valid_list: Array[Character], callback: Callable, in_range_list: Array[Character]):
	# Highlight in-range characters with a different, lighter color
	_display_characters(valid_list, in_range_list)
	valid_characters = valid_list
	in_range_characters = in_range_list
	active_callback = callback

# Detect click on characters and invoke the callback if clicked on valid character
func get_character_from_click(click_location: Vector2):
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

# Clear highlights from all characters
func clear_character_highlights():
	for character in valid_characters:
		character.unselect()

	for character in in_range_characters:
		character.remove_in_range_highlight()

# Check if the selector is active
func is_active() -> bool:
	return not active_callback.is_null()

# Display character highlights for valid and in-range characters
func _display_characters(valid_chars: Array[Character], in_range_chars: Array[Character]):
	for character in valid_chars:
		character.modulate = Color(1, 1, 1, 1)  # Normal highlight for valid characters
	for character in in_range_chars:
		if character not in valid_chars:
			character.modulate = Color(1, 1, 1, 0.5)  # Lighter color for in-range characters

# Deactivate the selector
func cancel_selector():
	clear_character_highlights()
	active_callback = Callable()

# Test function
func hello(arg: Vector2i):
	print('Hello ', arg)
