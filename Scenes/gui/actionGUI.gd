extends Control

# Array to store the action buttons
var action_buttons: Array[Button] = []
var submenu_buttons: Array[Button] = []

# Signal for each action (for connection in level.gd)
signal move_action_selected
signal attack_action_selected
signal aoe_attack_action_selected
signal heavy_attack_action_selected
signal light_attack_action_selected

# Paths to the icons
var attack_icon_path = "res://Assets/Sprites/Actions/Attack Action Base.png"
var attack_hover_icon_path = "res://Assets/Sprites/Actions/Attack Action Hover.png"
var move_icon_path = "res://Assets/Sprites/Actions/Move Action Base.png"
var move_hover_icon_path = "res://Assets/Sprites/Actions/Move Action Hover.png"
var aoe_attack_icon_path = "res://Assets/Sprites/Actions/AOE Attack Base.png"
var aoe_attack_hover_icon_path = "res://Assets/Sprites/Actions/AOE Attack Hover.png"
var heavy_attack_icon_path = "res://Assets/Sprites/Actions/Heavy Attack Base.png"
var heavy_attack_hover_icon_path = "res://Assets/Sprites/Actions/Heavy Attack Hover.png"
var light_attack_icon_path = "res://Assets/Sprites/Actions/Light Attack Base.png"
var light_attack_hover_icon_path = "res://Assets/Sprites/Actions/Light Attack Hover.png"

# Keep track of the last selected button and its default icon path
var last_selected_button: Button = null
var last_selected_icon_path: String = ""

# State to determine if in main menu or attack submenu
var is_submenu_active: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	hide_gui()  # Hide the GUI initially
var _current_character: Character = null

func show_actions(actions: Array, character: Character):
	_current_character = character
	# Clear previous buttons
	_reset_to_main_menu()
	for button in action_buttons:
		button.queue_free()
	action_buttons.clear()

	# Create new buttons for each action
	for action in actions:
		var button = Button.new()

		if action["name"] == "Attack":
			# Load the base icon for the Attack button
			var attack_icon = load(attack_icon_path)
			if attack_icon:
				button.icon = attack_icon  # Set the base icon
			button.connect("pressed", Callable(self, "_show_attack_submenu"))

		elif action["name"] == "Move":
			# Load the base icon for the Move button
			var move_icon = load(move_icon_path)
			if move_icon:
				button.icon = move_icon  # Set the base icon
			button.connect("pressed", Callable(self, "_on_move_action_button_pressed").bind(button))

		# Add the button to the container
		$Panel/HBoxContainer.add_child(button)
		action_buttons.append(button)

	self.visible = true

func _show_attack_submenu():
	if is_submenu_active:
		return  # Avoid redundant submenu activations
	is_submenu_active = true

	for button in action_buttons:
		button.queue_free()
	action_buttons.clear()

	var aoe_button = Button.new()
	var heavy_button = Button.new()
	var light_button = Button.new()
	var back_button = Button.new()

	aoe_button.icon = load(aoe_attack_icon_path)
	aoe_button.connect("pressed", Callable(self, "_on_aoe_attack_action_button_pressed"))

	heavy_button.icon = load(heavy_attack_icon_path)
	heavy_button.connect("pressed", Callable(self, "_on_heavy_attack_action_button_pressed"))

	light_button.icon = load(light_attack_icon_path)
	light_button.connect("pressed", Callable(self, "_on_light_attack_action_button_pressed"))

	back_button.text = "Back"
	back_button.connect("pressed", Callable(self, "_reset_to_main_menu"))

	$Panel/HBoxContainer.add_child(aoe_button)
	$Panel/HBoxContainer.add_child(heavy_button)
	$Panel/HBoxContainer.add_child(light_button)
	$Panel/HBoxContainer.add_child(back_button)

	submenu_buttons = [aoe_button, heavy_button, light_button, back_button]


func _on_move_action_button_pressed(button):
	if _current_character == null or not _current_character.action_list[0].can_be_used():
		return
		
	emit_signal("move_action_selected")
	print("Action selected: Move")
	_reset_previous_icon()
	var move_hover_icon = load(move_hover_icon_path)
	if move_hover_icon:
		button.icon = move_hover_icon
	last_selected_button = button
	last_selected_icon_path = move_icon_path

func _on_aoe_attack_action_button_pressed(button = null):
	if _current_character == null or not _current_character.action_list[2].can_be_used():
		return
	emit_signal("aoe_attack_action_selected")
	print("Action selected: AOE Attack")
	_reset_to_main_menu()

func _on_heavy_attack_action_button_pressed(button = null):
	if _current_character == null or not _current_character.action_list[3].can_be_used():
		return
	emit_signal("heavy_attack_action_selected")
	print("Action selected: Heavy Attack")
	_reset_to_main_menu()

func _on_light_attack_action_button_pressed(button = null):
	if _current_character == null or not _current_character.action_list[4].can_be_used():
		return
	emit_signal("light_attack_action_selected")
	print("Action selected: Light Attack")
	_reset_to_main_menu()

func _reset_to_main_menu():
	if not is_submenu_active:
		return  # Avoid redundant main menu resets
	is_submenu_active = false

	for button in submenu_buttons:
		button.queue_free()
	submenu_buttons.clear()

	show_actions([
		{"name": "Move"},
		{"name": "Attack"}
	], _current_character)


# Hide the GUI
func hide_gui():
	self.visible = false

# Function to reset the icon of the previously selected button
func _reset_previous_icon():
	if last_selected_button != null and last_selected_icon_path != "":
		last_selected_button.icon = load(last_selected_icon_path)
	last_selected_button = null
	last_selected_icon_path = ""
