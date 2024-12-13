class_name CharacterInstances

var player_sprites = load("res://Assets/SpriteFrames/bluedude.tres")
var enemy_sprites = load("res://Assets/SpriteFrames/redguy.tres")

func get_player_character_data() -> Array[CharacterData]:
	var player_1: CharacterData = CharacterData.new(player_sprites)
	player_1.max_hp = 15
	player_1.hp = 15
	player_1.movement_range = 5
	player_1.force = "player"
	var player_2: CharacterData = CharacterData.new(player_sprites)
	player_2.max_hp = 15
	player_2.hp = 15
	player_2.movement_range = 5
	player_2.force = "player"
	return [player_1, player_2]
	
func get_player_spawn_locations() -> Array[Vector2i]:
	return [Vector2i(3, 3), Vector2i(3, 4)]

func get_enemy_character_data() -> Array[CharacterData]:
	var enemy_1: CharacterData = CharacterData.new(enemy_sprites)
	enemy_1.max_hp = 10
	enemy_1.hp = 10
	enemy_1.movement_range = 4
	enemy_1.force = "enemy"
	var enemy_2: CharacterData = CharacterData.new(enemy_sprites)
	enemy_2.max_hp = 10
	enemy_2.hp = 10
	enemy_2.movement_range = 4
	enemy_2.force = "enemy"
	return [enemy_1, enemy_2]
	

func get_enemy_spawn_locations() -> Array[Vector2i]:
	return [Vector2i(5, 3), Vector2i(5, 4)]
