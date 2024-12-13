extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.visible = false
	var exit_button = $ExitButton  
	exit_button.visible = false

func show_victory_screen():
	self.visible = true
	$ExitButton.visible = true  
