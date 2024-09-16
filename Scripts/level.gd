extends Node

var player_node
var map


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# loads node refrence using unique names
	# you can give unique names by right clicking on a node and selecting "access as uniqiue name"
	self.player_node = %tony
	self.map = %map_01
	
	# inject the character moving function into the tile map script
	# I do this because currently the tile map handles click processing 
	# though it will be easy to process clicking to this node
	# Callable is gdscripts version of a functor
	# to call a Callable you use the .call method
	self.map.load_mover(Callable(self, "move_main_character"))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
# calling this function moves the character
func move_main_character(x, y):
	print("moving to ", x, ", ", y)
	self.player_node.position.x = x
	self.player_node.position.y = y
	
	
