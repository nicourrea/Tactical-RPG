extends Resource
class_name Item

# Base class for all items

# Properties
var name: String
var description: String
var stack_size: int

# Constructor to initialize the item
func _init(_name: String = "", _description: String = "", _stack_size: int = 1) -> void:
	name = _name
	description = _description
	stack_size = _stack_size

# Optional: A function to display item details
func get_item_details() -> String:
	return "Name: %s\nDescription: %s\nStack Size: %d" % [name, description, stack_size]
