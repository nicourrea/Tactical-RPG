extends Control

# @onready var banner_sprite = $Sprite2D
@onready var banner_sprite: Sprite2D = $Sprite2D

# Paths to the banner images
var player_end_turn_banner_path = "res://Assets/Sprites/End Turn/Player End Turn.png"
var enemy_end_turn_banner_path = "res://Assets/Sprites/End Turn/Enemy End Turn.png"

# Function to display the banner for a specific team
func show_banner(is_player_turn: bool) -> void:
	var banner_path = player_end_turn_banner_path if is_player_turn else enemy_end_turn_banner_path
	var texture = load(banner_path)
	
	if texture:
		banner_sprite.texture = texture
		self.visible = true
	
		# Hide the banner after 2 seconds using await
		await get_tree().create_timer(2.0).timeout
		self.visible = false

func _ready() -> void:
	# Ensure the banner is hidden at the start
	self.visible = false
