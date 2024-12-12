extends Control

var _character: Character

var enemy_gui = load("res://Assets/Sprites/Characters/Character GUIs/Enemy Character Info Gui.png")
var player_gui = load("res://Assets/Sprites/Characters/Character GUIs/Player Character Info Gui.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	pass # Replace with function body.


func display_character_gui(c: Character) -> void:
	if c.character_data.force == "player":
		$TextureRect.texture = player_gui
	else:
		$TextureRect.texture = enemy_gui
	$CharName.text = c.get_char_name()
	$HP.text = str(c.get_hp(), " / ", c.character_data.max_hp)
	$FORCE.text = c.character_data.force
	$tony.load_animations(c.Frames)
	show()

func hide_character_gui() -> void:
	hide()
