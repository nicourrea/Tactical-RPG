extends TileMapLayer

var size_x = 32
var size_y = 32

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_icell_from_global_coordinate(xy_coord: Vector2i) -> Vector2i:
	# returns the index of the tile that overlaps the passed in point
	# use this to get the index of the tile that is clicked
	var local_click_pose = self.to_local(xy_coord)
	# get x and y index of the tile set of tile clicked
	return self.local_to_map(local_click_pose)

func get_global_center_from_index(index2: Vector2i) -> Vector2i:
	# returns the global coordinates of the center of the tile indicated by the index
	var x = index2.x
	var y = index2.y
	return to_global(Vector2i(x * size_x + size_x/2, y * size_y + size_y/2))
