extends Node2D
@onready var outline: TileMapLayer = $outline
@onready var background: TileMapLayer = $background
var selected_cells: Array[Vector2i]
var active_callback: Callable = Callable()
var DEBUG := false

func hello(arg: Vector2i):
	print('hello  ', arg)

func _ready():
	if DEBUG:
		pass
		# load_tile_selector([Vector2i(5, 5), Vector2i(5, 6)], hello)
	else:
		set_process_input(false)
		# background.modulate = Color(0,0,1)
		# outline.modulate = Color(0,0,1)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			print(selected_cells)
			process_click(event.global_position)
			pass
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			cancel_tile_selector()

# return true or false whether the selector is active
func is_active() -> bool:
	return not active_callback.is_null()

# arms the selectors with the valid list of of tiles, and callback to call if 
# get_tile_from_click is called with a valid click
func load_tile_selector(valid_tile_list: Array[Vector2i], callback: Callable, _in_range_tiles: Array[Vector2i], color_highlight: Color = Color(1,1,1)):
	# in_range_tiles is not actually used for the tile selector, 
	# its in here to have the same signuture as the character selector, which does uses it
	# shouldnt be called if there is already an active callback
	assert(not is_active())
	_display_cells(valid_tile_list)
	active_callback = callback
	background.modulate = color_highlight
	outline.modulate = color_highlight

# The selector should be active, calls the active callback if valid tile was selected
func process_click(click_location: Vector2i) -> bool:
	assert(is_active())
	# use this to get the index of the tile that is clicked
	var local_click_pose: Vector2i = background.to_local(click_location)
	# get x and y index of the tile set of tile clicked
	var tile_index: Vector2i = background.local_to_map(local_click_pose)
	
	var is_valid = bool(tile_index in selected_cells)
	# ready to resolve selector
	_clear_all_cells()
	if is_valid:
		active_callback.call(tile_index)
	active_callback = Callable()
	return is_valid
	
# deactivates the selector,
func cancel_tile_selector():
	_clear_all_cells()
	active_callback = Callable()

# remove all of the selection tiles
func _clear_all_cells() -> void:
	selected_cells.clear()
	background.clear()
	outline.clear()


# add cells the the selection tiles and show them on the screen
func _display_cells(cells: Array[Vector2i]):
	# display the background and border for the selection window
	# print("displaying cells ", cells)
	# the outline uses 16x16 so we will to convert the background cells, which is 32x32
	var outline_cells: Array[Vector2i]
	for cell in cells:
		if cell in selected_cells:
			continue
		selected_cells.append(cell)
		# get the four corresponding outline tiles and store it for later use
		outline_cells.append_array(_expand_point(cell))
		# draw background cells
		background.set_cell(cell, 0, Vector2i(0,0))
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
