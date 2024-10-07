extends Resource
class_name Item

# Properties
var id: int
var name: String
var description: String
var stack_size: int

# Constructor 
func _init(_id: int, _name: String = "", _description: String = "", _stack_size: int = 1) -> void:
	id = _id
	name = _name
	description = _description
	stack_size = _stack_size

# Display item details
func get_item_details() -> String:
	return "ID: %d\nName: %s\nDescription: %s\nStack Size: %d" % [id, name, description, stack_size]
