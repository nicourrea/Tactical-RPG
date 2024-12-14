
class_name CharacterInstances

var player_sprites = load("res://Assets/SpriteFrames/bluedude.tres")
var enemy_sprites = load("res://Assets/SpriteFrames/redguy.tres")

func get_player_character_data() -> Array[CharacterData]:
	var player_characters: Array[CharacterData] = []
	for i in range(4):
		player_characters.append(_basic_player())
	return player_characters
	
func get_player_spawn_locations() -> Array[Vector2i]:
	return [Vector2i(1, 1), Vector2i(1, 3), Vector2i(3, 1), Vector2i(3, 3)]

func get_enemy_character_data() -> Array[CharacterData]:
	var enemy_characters: Array[CharacterData] = []
	for i in range(13):
		enemy_characters.append(_basic_enemy())
	return enemy_characters
	

func get_enemy_spawn_locations() -> Array[Vector2i]:
	return [Vector2i(6, 7), Vector2i(2, 17), Vector2i(3, 17), Vector2i(19,9), Vector2i(22,9), Vector2i(19,17), Vector2i(22,17), Vector2i(19,4), Vector2i(19,2), Vector2i(33,17), Vector2i(33,18), Vector2i(25,17), Vector2i(25,18)]
	# return [Vector2i(6,7)] 
func _basic_player() -> CharacterData:
	var player_1: CharacterData = CharacterData.new(player_sprites)
	player_1.max_hp = 15
	player_1.hp = 15
	player_1.movement_range = 5
	player_1.force = "player"
	return player_1
	
func _basic_enemy() -> CharacterData:
	var enemy_2: CharacterData = CharacterData.new(enemy_sprites)
	enemy_2.max_hp = 8
	enemy_2.hp = 8
	enemy_2.movement_range = 4
	enemy_2.force = "enemy"
	return enemy_2
