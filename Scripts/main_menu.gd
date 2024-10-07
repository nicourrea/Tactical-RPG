extends Node

#connect the button's pressed signal to a custom function
func _ready():
	$LoadLevelButton.connect("pressed", Callable(self, "_on_LoadLevelButton_pressed"))
	
#function that will be called when the button is pressed
func _on_LoadLevelButton_pressed() -> void:
	var level_scene_path = "res://Levels/game.tcsn"

	var level_scene = load(level_scene_path)
	if level_scene:
		get_tree().change_scence(level_scene_path)
	else:
		print("Error loading the level!")
