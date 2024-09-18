extends AnimatableBody2D

@export var Frames: SpriteFrames

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.find_child("AnimatedSprite2D").sprite_frames = Frames
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func select():
	self.get_node("AnimatedSprite2D").play("selected")
	
func unselect():
	self.get_node("AnimatedSprite2D").play("default", 0)
	
func global_point_in_hitbox(xy: Vector2i) -> bool:	
	return self.get_node("CollisionShape2D").get_shape().get_rect().has_point(to_local(xy))
