extends AnimatableBody2D

var Frames: SpriteFrames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("ready")
	pass
	
func _init() -> void:
	print("tony init called")

func load_animations(frames: SpriteFrames):
	Frames = frames
	self.find_child("AnimatedSprite2D").sprite_frames = Frames


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func select():
	self.get_node("AnimatedSprite2D").play("selected")
	
func unselect():
	self.get_node("AnimatedSprite2D").play("default", 0)
	
func global_point_in_hitbox(xy: Vector2i) -> bool:	
	return self.get_node("CollisionShape2D").get_shape().get_rect().has_point(to_local(xy))
