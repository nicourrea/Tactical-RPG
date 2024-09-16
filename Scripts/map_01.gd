extends TileMapLayer

var mover: Callable
"""
var size_xy  = self.get_used_rect().size
var size_x = size_xy[0]
var size_y = size_xy[1]
"""
var size_x = 32
var size_y = 32

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# have default value for the mover function
	# it is expected for this function to be replaced by using the load_mover function
	self.mover = Callable(self, "base_mover")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func load_mover(move_func: Callable):
	self.mover = move_func

func _input(event: InputEvent) -> void:
	if self.mover == null:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			# get clicked coordinates local to the tileset
			var local_click_pose = self.to_local(event.global_position)
			# get x and y index of the tile set of tile clicked
			var clicked_cell = self.local_to_map(local_click_pose)
			if(!self.get_cell_tile_data(clicked_cell).get_custom_data("Walkable")):
				return
			# get local center of the tile then convert it to global coordinates
			var global_center_tile = to_global(get_center_from_index(clicked_cell.x, clicked_cell.y))
			# move the character to calculated coordinates
			self.mover.call( global_center_tile[0], global_center_tile[1])
			
			
func get_center_from_index(x, y):
	print(x, " ",y)
	return Vector2(x * size_x + size_x/2, y * size_y + size_y/2)
	
func base_mover(x, y):
	pass
