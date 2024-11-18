extends Control

# Array to store the action buttons
var action_buttons: Array[Button] = []

# Signal for each action (for connection in level.gd)
signal move_action_selected
signal attack_action_selected
signal use_item_action_selected

# Paths to the icons
var attack_icon_path = "res://Assets/Sprites/Actions/Attack Action Base.png"
var attack_hover_icon_path = "res://Assets/Sprites/Actions/Attack Action Hover.png"
var item_icon_path = "res://Assets/Sprites/Actions/Items Action Base.png"
var item_hover_icon_path = "res://Assets/Sprites/Actions/Items Action Hover.png"
var move_icon_path = "res://Assets/Sprites/Actions/Move Action Base.png"
var move_hover_icon_path = "res://Assets/Sprites/Actions/Move Action Hover.png"

# Keep track of the last selected button and its default icon path
var last_selected_button: Button = null
var last_selected_icon_path: String = ""

# Called when the node enters the scene tree for the first time.
func _ready():
	hide_gui()  # Hide the GUI initially

func show_actions(actions: Array):
	# Clear previous buttons
	for button in action_buttons:
		button.queue_free()  # Remove each button from the scene
	action_buttons.clear()  # Clear the button array to ensure no duplicate buttons

	# Create new buttons for each action
	for action in actions:
		var button = Button.new()

		if action["name"] == "Attack":
			# Load the base icon for the Attack button
			var attack_icon = load(attack_icon_path)
			if attack_icon:
				button.icon = attack_icon  # Set the base icon
			button.connect("pressed", Callable(self, "_on_attack_action_button_pressed").bind(button))

		elif action["name"] == "Use Item":
			# Load the base icon for the Use Item button
			var item_icon = load(item_icon_path)
			if item_icon:
				button.icon = item_icon  # Set the base icon
			button.connect("pressed", Callable(self, "_on_use_item_action_button_pressed").bind(button))

		elif action["name"] == "Move":
			# Load the base icon for the Move button
			var move_icon = load(move_icon_path)
			if move_icon:
				button.icon = move_icon  # Set the base icon
			button.connect("pressed", Callable(self, "_on_move_action_button_pressed").bind(button))

		# Add the button to the container
		$Panel/HBoxContainer.add_child(button)
		action_buttons.append(button)

	# Show the GUI
	self.visible = true

# Hide the GUI
func hide_gui():
	self.visible = false

# Action button pressed handlers
func _on_move_action_button_pressed(button):
	emit_signal("move_action_selected")
	print("Action selected: Move")
	
	# Reset previous icon and update the current button
	_reset_previous_icon()
	
	# Load and set the hover icon for the Move button
	var move_hover_icon = load(move_hover_icon_path)
	if move_hover_icon:
		button.icon = move_hover_icon
	
	# Update the last selected button and icon path
	last_selected_button = button
	last_selected_icon_path = move_icon_path

func _on_attack_action_button_pressed(button):
	emit_signal("attack_action_selected")
	print("Action selected: Attack")
	
	# Reset previous icon and update the current button
	_reset_previous_icon()
	
	# Load and set the hover icon for the Attack button
	var attack_hover_icon = load(attack_hover_icon_path)
	if attack_hover_icon:
		button.icon = attack_hover_icon
	
	# Update the last selected button and icon path
	last_selected_button = button
	last_selected_icon_path = attack_icon_path

func _on_use_item_action_button_pressed(button):
	emit_signal("use_item_action_selected")
	print("Action selected: Use Item")

	# Reset previous icon and update the current button
	_reset_previous_icon()

	# Load and set the hover icon for the Use Item button
	var item_hover_icon = load(item_hover_icon_path)
	if item_hover_icon:
		button.icon = item_hover_icon

	# Update the last selected button and icon path
	last_selected_button = button
	last_selected_icon_path = item_icon_path

# Function to reset the icon of the previously selected button
func _reset_previous_icon():
	if last_selected_button != null and last_selected_icon_path != "":
		last_selected_button.icon = load(last_selected_icon_path)
	last_selected_button = null
	last_selected_icon_path = ""
