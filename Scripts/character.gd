extends Node2D
class_name Character

# Preload CharacterAI script
const CharacterAI = preload("res://Scripts/ScriptAI/characterAI.gd")

var Frames = SpriteFrames
var _action_points: int
var character_data: CharacterData
@onready var hpbar: TextureProgressBar = $hpbar
var ap_per_turn := 2
var _current_tile: Vector2i
var action_list: Array[Action] = []  # Ensure this is typed to the base Action class
var character_ai: CharacterAI  # AI instance for this character

var _alive_flag: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(self.get_children())
	self.get_node("tony").load_animations(Frames)
	_action_points = ap_per_turn
	hpbar.max_value = character_data.max_hp
	hpbar.value = character_data.hp

	# Initialize actions
	# Ensure all actions inherit from the Action base class
	var move_action: MoveAction = MoveAction.new(self)
	var basic_attack: AttackAction = AttackAction.new(self)
	var aoe_attack: AOEAttackAction = AOEAttackAction.new(self)
	var heavy_attack: HeavyAttackAction = HeavyAttackAction.new(self)
	var light_attack: LightAttackAction = LightAttackAction.new(self)
	var end_turn: EndTurnAction = EndTurnAction.new(self)
	
	# Add actions to the action list
	action_list.append(move_action)
	action_list.append(basic_attack)
	action_list.append(aoe_attack)
	action_list.append(heavy_attack)
	action_list.append(light_attack)
	action_list.append(end_turn)

	# Initialize CharacterAI
	character_ai = CharacterAI.new()
	character_ai.initialize_character(self)  # Pass self to CharacterAI

func start_move_action():
	action_list[0].activate()

func start_basic_attack_action():
	action_list[1].activate()

func start_aoe_attack_action():
	action_list[2].activate()

func start_heavy_attack_action():
	action_list[3].activate()

func start_light_attack_action():
	action_list[4].activate()

func calculate_damage(target_character: Character) -> int:
	# Calculate damage for an attack
	return 4

func change_hp(add_amount: int):
	character_data.hp += add_amount
	if character_data.hp > character_data.max_hp:
		character_data.hp = character_data.max_hp
	elif character_data.hp <= 0:
		print("Character died")
		_alive_flag = false
	hpbar.value = character_data.hp

func spend_action() -> int:
	_action_points -= 1
	activate()
	return _action_points

func spend_action_points(spend_amount: int) -> int:
	_action_points -= spend_amount
	activate()
	return _action_points
	
func refresh_action_points() -> int:
	_action_points = 1
	activate()
	return _action_points
	
func get_action_points() -> int:
	return _action_points

func set_action_points(amt: int) -> void:
	_action_points = amt
	activate()
	
func set_character_data(data: CharacterData):
	character_data = data
	$SpriteFrames.frames = character_data.animations  
	
func get_current_tile() -> Vector2i:
	return Vector2i(_current_tile)
	
func move_to_tile(tile: Vector2i) -> void:
	_current_tile = tile
	
func is_alive() -> bool:
	return _alive_flag

func get_hp() -> int:
	return character_data.hp
	
func get_char_name() -> String:
	return character_data.char_name

func end_character_turn_resolve_commands() -> CommandQueue:
	var turn_end_commands_queue: CommandQueue = CommandQueue.new()
	for action in action_list:
		if action.remaining_cooldown > 0:
			turn_end_commands_queue.add_command(CommandSetActionCooldown.new(action, action.remaining_cooldown - 1))
	turn_end_commands_queue.add_command(CommandSetAp.new(self, ap_per_turn))
	return turn_end_commands_queue
		
func with_data(data: CharacterData) -> Character:
	self.Frames = data.animations
	character_data = data
	return self

# Selection and visual feedback methods
func select():
	self.get_node("tony").select()
	
func unselect():
	self.get_node("tony").unselect()
	
func highlight_for_targeting():
	self.get_node("tony").highlight_for_targeting()

func unhighlight_for_targeting():
	self.get_node("tony").unhighlight_for_targeting()

func activate():
	self.get_node("tony").activate(_action_points)
	
func global_point_in_hitbox(xy: Vector2i) -> bool:
	return self.get_node("tony").global_point_in_hitbox(xy)

# AI-related methods
func take_ai_turn(player_force: Force):
	if character_ai != null:
		print(name, "taking AI turn")
		character_ai.decide_action(player_force)  # Let the AI decide the action
	else:
		print(name, "has no AI attached!")
