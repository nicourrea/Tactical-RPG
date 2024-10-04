extends Node2D
class_name Character

var Frames = SpriteFrames
var _action_points: int
var character_data: CharacterData
@onready var hpbar: TextureProgressBar = $hpbar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(self.get_children())
	self.get_node("tony").load_animations(Frames)
	_action_points = 1
	hpbar.max_value = character_data.max_hp
	hpbar.value = character_data.hp
	
	pass # Replace with function body.
	
func change_hp(add_amount: int):
	character_data.hp += add_amount
	if character_data.hp > character_data.max_hp:
		character_data.hp = character_data.max_hp
	elif character_data.hp <= 0:
		print("Character died")
	
	hpbar.value = character_data.hp
	
func spend_action() -> int:
	# take one action point
	_action_points -= 1
	if _action_points < 0:
		print("ERROR action was spent when it should have been illegal, current action points ", _action_points)
	activate()
	return _action_points
	
func refresh_action_points() -> int:
	# call to refresh characters turn
	_action_points = 1
	activate()
	return _action_points
	
func get_action_points() -> int:
	return _action_points

# for what ever reason, calling Character.new() does not load children that are also scenes
# the load(...) still works however. We cant pass arguements to the load, so we are stuck to make
# our own init
func with_data(data: CharacterData) -> Character:
	self.Frames = data.animations
	character_data = data
	return self

# for the following functions, pass them down the the correct node
func select():
	self.get_node("tony").select()
	
func unselect():
	self.get_node("tony").unselect()

func activate():
	# call when changing action_points, when actions points is 0, darken the sprite to
	# give visual indicator to pleyer
	self.get_node("tony").activate(_action_points)
	
func global_point_in_hitbox(xy: Vector2i) -> bool:
	return self.get_node("tony").global_point_in_hitbox(xy)
	
