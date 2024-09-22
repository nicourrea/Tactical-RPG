extends Node2D
class_name Character

var Frames = SpriteFrames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(self.get_children())
	self.get_node("tony").load_animations(Frames)
	pass # Replace with function body.
	

# for what ever reason, calling Character.new() does not load children that are also scenes
# the load(...) still works however. We cant pass arguements to the load, so we are stuck to make
# our own init
func with_data(data: CharacterData) -> Character:
	self.Frames = data.animations
	return self

# for the following functions, pass them down the the correct node
func select():
	self.get_node("tony").select()
	
func unselect():
	self.get_node("tony").unselect()
	
func global_point_in_hitbox(xy: Vector2i) -> bool:
	return self.get_node("tony").global_point_in_hitbox(xy)
	
