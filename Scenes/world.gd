extends Node2D

@onready var map_01: TileMapLayer = %map_01
@onready var camera_2d: Camera2D = $Camera2D

const tile_size = 32

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	camera_2d.load_map_boundary(_calc_camera_boundary())
	pass # Replace with function body.

func _calc_camera_boundary():
	# we want to give the area the camera is allowed to go
	var tile_index_boundary: Rect2i = map_01.map_dimensions()
	var upper_left_corner: Vector2i = tile_index_boundary.position * tile_size
	var boundary_size: Vector2i = (tile_index_boundary.size) * tile_size
	return Rect2i(upper_left_corner, boundary_size)
	


func _on_display_timer_timeout() -> void:
	pass # Replace with function body.
