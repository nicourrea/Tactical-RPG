extends Node2D
class_name Character

var Frames = SpriteFrames
var _action_points: int
var character_data: CharacterData
@onready var hpbar: TextureProgressBar = $hpbar
var ap_per_turn := 1
var _current_tile: Vector2i
var action_list: Array[Action]

var _alive_flag: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(self.get_children())
	self.get_node("tony").load_animations(Frames)
	_action_points = 1
	hpbar.max_value = character_data.max_hp
	hpbar.value = character_data.hp
	var move_action = MoveAction.new(self)
	var basic_attack = AttackAction.new(self)
	action_list.append(move_action)
	action_list.append(basic_attack)
	pass 

func start_move_action():
	action_list[0].activate()

func start_basic_attack_action():
	action_list[1].activate()

func calculate_damage(target_character: Character):
	# return the amount of damage an attack will do agaisnt a character
	# todo overhaul by adding a strike class
	# todo take into account targets defense
	return 4

func change_hp(add_amount: int):
	character_data.hp += add_amount
	if character_data.hp > character_data.max_hp:
		character_data.hp = character_data.max_hp
	elif character_data.hp <= 0:
		print("Character died")
	
	hpbar.value = character_data.hp
	
func spend_action() -> int:
	# take one action point
	_action_points -= 1
	if _action_points < 0:
		print("ERROR action was spent when it should have been illegal, current action points ", _action_points)
	activate()
	return _action_points

func spend_action_points(spend_amount: int) -> int:
	_action_points -= spend_amount
	if _action_points < 0:
		print("ERROR action was spent when it should have been illegal, current action points ", _action_points)
	activate()
	return _action_points
	
func refresh_action_points() -> int:
	# call to refresh characters turn
	_action_points = 1
	activate()
	return _action_points
	
func get_action_points() -> int:
	return _action_points

func set_action_points(amt: int) -> void:
	_action_points = amt
	activate()
	
func get_current_tile() -> Vector2i:
	return Vector2i(_current_tile)
	
func move_to_tile(tile: Vector2i) -> void:
	# dud, does nothing but update current_tile
	# doesnt actually move the character
	# suggestion, give sington access to the map, or services for moving
	_current_tile = tile
	
func is_alive() -> bool:
	return _alive_flag

func get_hp() -> int:
	return character_data.hp
	
func get_char_name() -> String:
	return character_data.char_name

func end_character_turn_resolve_commands() -> CommandQueue:
	# this function gets called at the end of a forces turn
	var turn_end_commands_queue: CommandQueue = CommandQueue.new()
	for action in action_list:
		if action.remaining_cooldown > 0:
			# reduce cooldown by one
			turn_end_commands_queue.add_command(CommandSetActionCooldown.new(action,action.remaining_cooldown -1))
	turn_end_commands_queue.add_command(CommandSetAp.new(self, ap_per_turn))
	return turn_end_commands_queue
		
# for what ever reason, calling Character.new() does not load children that are also scenes
# the load(...) still works however. We cant pass arguements to the load, so we are stuck to make
# our own init
func with_data(data: CharacterData) -> Character:
	self.Frames = data.animations
	character_data = data
	return self

# for the following functions, pass them down the the correct node
func select():
	self.get_node("tony").select()
	
func unselect():
	self.get_node("tony").unselect()
	
func highlight_for_targeting():
	self.get_node("tony").highlight_for_targeting()

func unhighlight_for_targeting():
	self.get_node("tony").unhighlight_for_targeting()

func activate():
	# call when changing action_points, when actions points is 0, darken the sprite to
	# give visual indicator to pleyer
	self.get_node("tony").activate(_action_points)
	
func global_point_in_hitbox(xy: Vector2i) -> bool:
	return self.get_node("tony").global_point_in_hitbox(xy)
	
