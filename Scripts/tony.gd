extends AnimatableBody2D

var Frames: SpriteFrames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# set the animations 
func load_animations(frames: SpriteFrames):
	Frames = frames
	self.find_child("AnimatedSprite2D").sprite_frames = Frames
	self.get_node("AnimatedSprite2D").play("default", 0.1)
	# self.find_child("AnimatedSprite2D").modulate = Color(0.5, 0.5, 0.5)
	
func darken():
	self.find_child("AnimatedSprite2D").modulate = Color(0.5, 0.5, 0.5)

func lighten():
	self.find_child("AnimatedSprite2D").modulate = Color(1, 1, 1)
	
func highlight_for_targeting():
	print("highlighting character for targeting")
	self.find_child("AnimatedSprite2D").modulate = Color(2, 2, 1)
	
func unhighlight_for_targeting():
	self.find_child("AnimatedSprite2D").modulate = Color(1, 1, 1)
	
func select():
	self.get_node("AnimatedSprite2D").play("selected", 1)


func unselect():
	self.get_node("AnimatedSprite2D").play("default", 0.1)


func activate(action_points: int):
	if action_points > 0:
		lighten()
	else:
		darken()
		

	
func global_point_in_hitbox(xy: Vector2i) -> bool:	
	return self.get_node("CollisionShape2D").get_shape().get_rect().has_point(to_local(xy))
