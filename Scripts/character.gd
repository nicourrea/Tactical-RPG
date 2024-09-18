extends Node2D
class_name Character

var Frames = SpriteFrames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(self.get_children())
	self.get_node("tony").load_animation(Frames)
	
	pass # Replace with function body.

func _init(frames: SpriteFrames) -> void:
	self.Frames = frames

func select():
	self.get_node("tony").select()
	
func unselect():
	self.get_node("tony").unselect()
	
func global_point_in_hitbox(xy: Vector2i) -> bool:	
	return self.get_node("tony").global_point_in_hitbox(xy)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
