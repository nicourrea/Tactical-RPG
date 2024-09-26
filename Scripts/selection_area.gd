extends Node2D
@onready var outline: TileMapLayer = $outline
@onready var background: TileMapLayer = $background


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			
			display_cells([background.local_to_map(event.global_position)])
			pass
			
func display_cells(cells: Array[Vector2i]):
	# display the background and border for the selection window
	print("displaying cells ", cells)
	var outline_cells: Array[Vector2i]
	for cell in cells:
		outline_cells.append_array(expand_point(cell))
		background.set_cell(cell, 0, Vector2i(0,0))
	display_outline(outline_cells)
		
func expand_point(cell: Vector2i) -> Array[Vector2i]:
	# shift x and y
	var x = cell.x * 2
	var y = cell.y * 2
	return [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x, y+1), Vector2i(x + 1, y+1)]

func display_outline(cells: Array[Vector2i]):
	outline.set_cells_terrain_connect(cells, 0, 0)
