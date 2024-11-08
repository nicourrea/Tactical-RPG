extends Node2D
@onready var map: TileMapLayer = %map_01
@onready var navigation: Node = $Navigation
@onready var selection_area: Node2D = $SelectionArea

@export var bluedude: SpriteFrames
@export var redguy: SpriteFrames
var forces: Array[Force]

var base_character: Character
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var player_force: Force = Force.new("Player")
	var enemy_force: Force = Force.new("Enemy")
	forces = [player_force, enemy_force]  # the order of this array dictacts turn order of the forces
	for i in range(4):
		# load character data
		
		# split into teams
		if i % 2 == 0:
			var character_data: CharacterData = CharacterData.new(bluedude)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			player_force.add_character(c)
		else:
			var character_data: CharacterData = CharacterData.new(redguy)
			var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
			add_child(c)
			enemy_force.add_character(c)

	# give starting positions to the characters
	var x: int = 0
	var y: int = 0
	for f in forces:
		for c in f.get_characters():
			self.move_character_to_clicked_tile(c, Vector2i(100+y, 100+x))
			x += 32
		x = 0
		y += 64
	
	navigation.load_navigation(map, forces)
	base_character = forces[0].get_characters()[0]
	var in_range_tiles = navigation.navigation_character_movement(base_character, 5)
	selection_area.load_tile_selector(in_range_tiles, Callable(self, "move_base_to_tile"), in_range_tiles, Color(0.1, 0.1, 1))
	
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			selection_area.process_click(get_global_mouse_position())
			var in_range_tiles = navigation.navigation_character_movement(base_character, 10)
			selection_area.load_tile_selector(in_range_tiles, Callable(self, "move_base_to_tile"), in_range_tiles, Color(0.1, 0.1, 1))
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			selection_area.cancel_tile_selector()
			var clicked_cell_index: Vector2i = self.map.get_icell_from_global_coordinate(get_global_mouse_position())
			var nav_path = navigation.navigation_astar(base_character.get_current_tile(), clicked_cell_index)
			selection_area.load_tile_selector(nav_path, Callable(self, "move_base_to_tile"), nav_path, Color(0.1, 1, 1))

func hello(arg: Vector2i):
	print('hello  ', arg)

func move_character(character: Character, xy: Vector2i) -> void:
	# move the passed character to the x and y coordinate, global_coordinate, 
	# this function does not update the internal character's tracked current tile
	# nor does this function ensure that the character moves to the center of the tile
	# instead, call move_character_to_clicked_tile, or move_character_to_tile
	character.position.x = xy.x
	character.position.y = xy.y


func move_character_to_clicked_tile(character: Character, clicked_pose: Vector2i) -> void:
	# moves the character passed in to the tile corresponding to the clicked_pose
	# use this function to move a character to the center of the clicked tile
	
	# get index of the cell clicked
	var clicked_cell_index: Vector2i = self.map.get_icell_from_global_coordinate(clicked_pose)
	move_character_to_tile(character, clicked_cell_index)

func move_base_to_tile(tile_index: Vector2i):
	move_character_to_tile(base_character, tile_index)
	pass
	

func move_character_to_tile(character: Character, tile_index: Vector2i) -> void:
	# get global position of the point we want to move to
	var global_center_tile_pose: Vector2i = self.map.get_global_center_from_index(tile_index)
	if(self.map.get_cell_tile_data(tile_index).get_custom_data("Walkable")):
		character.move_to_tile(tile_index)
		# move the character to that position
		move_character(character, global_center_tile_pose)
