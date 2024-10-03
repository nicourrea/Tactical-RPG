extends Node2D
@onready var tony: AnimatableBody2D = $CharacterInfoScreen/tony
@export var bluedude: SpriteFrames
@onready var label: Label = $CharacterInfoScreen/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var test_character = temp()
	display_character_gui(test_character)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func display_character_gui(character: Character):
	tony.load_animations(character.Frames)
	label.text = "HP: {0}/{1}".format([character.character_data.hp, character.character_data.max_hp])
	pass
	
func temp():
	var character_data: CharacterData = CharacterData.new(bluedude)
	var c: Character = load("res://Scenes/Characters/character.tscn").instantiate().with_data(character_data)
	add_child(c)
	return c
	
func hide_character_gui():
	pass
