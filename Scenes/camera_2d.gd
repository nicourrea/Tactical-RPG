extends Camera2D

## camera pan speed, speed varies based on zoom
@export var camera_speed_slow: float = 700

## new zoom amount is calculated by adding/subtracting current zoom amount times this value
@export var camera_zoom_speed: float = 0.025
## how zoomed out you want the camera to be, the actually max zoom out may be limited by map size and screen size
@export var wanted_min_zoom: float = 1
## how zoomed in you want the camera to be, 2 means tiles will appear twice as big.
## if value is too high, we may reveal out of bounds areas
@export var max_zoom: float = 2
var min_zoom: float = wanted_min_zoom

var camera_direction_pan: Vector2 = Vector2(0,0)
var camera_direction_drag: Vector2 = Vector2(0,0)
var left_click_pressed: bool = false

var upper_left_corner: Vector2 = Vector2(0,0)
var lower_right_corner: Vector2 = Vector2(1200, 700)

var lower_right_adjusted: 
	get:
		return lower_right_corner - camera_size

var camera_size: Vector2:
	get:
		return get_viewport_rect().size / zoom[0]
		
var min_camera_size: Vector2:
	get:
		return get_viewport_rect().size / max_zoom

var max_camera_size: Vector2:
	get:
		return get_viewport_rect().size / min_zoom
#
#func load_boundaries(x_clamp: vector2, y_clamp: vector2):
#	limit_left = x_clamp[0]
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func load_map_boundary(map_boundary: Rect2i):
	# we do not want to show the user the empty tiles, so we should limit where the camera can go
	# we are assuming the map is a rectangle
	upper_left_corner = map_boundary.position
	lower_right_corner = map_boundary.position + map_boundary.size
	lower_right_corner += Vector2(0,1)
	
	# in some circumstances the map does not completly fill the screen
	_fix_zoom()
	
func _fix_zoom():
	# if even the most zoom in screen cant be fill with the map, allow user to see grey area
	# caps the zoom out amount accordingly
	var map_boundary = Rect2(upper_left_corner, lower_right_corner - upper_left_corner)
	# we need to ensure the boundary is not too small where it cant fit max_zoom
	if min_camera_size.x > map_boundary.size.x:
		# map is too small to fit onto screen, we need to expand 
		lower_right_corner.x += min_camera_size.x - map_boundary.size.x
	if min_camera_size.y > map_boundary.size.y:
		lower_right_corner.y += min_camera_size.y - map_boundary.size.y
	# also we need to limit min zoom too, cap
	_calc_min_zoom(map_boundary.size)
	zoom = zoom.clampf(min_zoom, max_zoom)
	
func _calc_min_zoom(view_size, depth=0):
	var adjusted_zoom = min_zoom
	if max_camera_size.x > view_size.x:
		min_zoom *= max_camera_size.x / view_size.x
	if max_camera_size.y > view_size.y:
		min_zoom *= max_camera_size.y / view_size.y
	# we need to revert the minimum zoom to handle the case of the user changing there screen size
	# if we dont, the amount you can zoom out will depend on the largest you had the window
	if min_zoom == adjusted_zoom and not depth:
		# float comparsion is fine here
		min_zoom = wanted_min_zoom
		_calc_min_zoom(view_size, depth+1)

	
func _process(delta: float) -> void:
	# the user may change the sie of their window, we need to adjust zoom levels
	_fix_zoom()
	# move camera currently held direction
	_move_camera_relative(camera_direction_pan * delta)
	

	
func _input(event: InputEvent) -> void:

	# handle mouse dragging
	if event is InputEventMouse:
		_mouse_input(event)
	
	# handle zoom in
	if event.is_action("camera_zoom_in") and event.is_pressed():
		_change_zoom_relative(camera_zoom_speed)
	elif event.is_action("camera_zoom_out") and event.is_pressed():
		_change_zoom_relative(-camera_zoom_speed)
	
	# handle keyboard pan movement
	if event.is_action("camera_pan_left"):
		if event.is_pressed():
			camera_direction_pan.x = -camera_speed_slow
		else:
			camera_direction_pan.x = 0
	elif event.is_action("camera_pan_right"):
		if event.is_pressed():
			camera_direction_pan.x = camera_speed_slow
		else:
			camera_direction_pan.x = 0
	elif event.is_action("camera_pan_up"):
		if event.is_pressed():
			camera_direction_pan.y = -camera_speed_slow
		else:
			camera_direction_pan.y = 0
	elif event.is_action("camera_pan_down"):
		if event.is_pressed():
			camera_direction_pan.y = camera_speed_slow
		else:
			camera_direction_pan.y = 0
			
func _mouse_input(event: InputEventMouse):
	# map drag logic
	if event is InputEventMouseButton:
		# Mouse Button pressed
		if event.button_index == MOUSE_BUTTON_LEFT:
			left_click_pressed = event.is_pressed()
	elif left_click_pressed and event is InputEventMouseMotion:
		# drag the camera
		camera_direction_drag = event.relative
		_move_camera_relative(-camera_direction_drag / zoom[0])

		
		
func _move_camera_relative(position_change: Vector2):
	# move the camera specified distance, snap back to allowed region
	offset += position_change
	offset = offset.clamp(upper_left_corner, lower_right_adjusted)


func _change_zoom_relative(zoom_change: float):
	# increase/decrease current zoom level, keeping mouse in same relative area
	# i.e. if the mouse is on the top left tile and zoom in the max amount
	# the mouse will still be in the top left corner
	var zoom_delta: Vector2 = zoom * zoom_change
	var new_zoom: Vector2 = zoom + zoom_delta
	
	# dont go above max and min zoom levels
	new_zoom = new_zoom.clampf(min_zoom, max_zoom)
	
	# move camera towards the mouse
	var mouse_pose = get_global_mouse_position()
	zoom = new_zoom
	_move_camera_relative(mouse_pose - get_global_mouse_position())
		
	
