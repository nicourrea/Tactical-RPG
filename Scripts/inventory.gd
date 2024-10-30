extends Node

# Preload class
var Item = preload("res://Scripts/item.gd")  

# Create list
var items: Array

func _ready() -> void:
	# Initialize
	items = []
	

# Add an item to the inventory
func add_item(item: Item) -> void:
	items.append(item)


# Add item stack (handles stacks larger than stack_size)
func add_item_stack(item: Item, quantity: int) -> void:
	while quantity > 0:
		var stack_size_to_add = min(item.stack_size, quantity)
		var new_item = Item.new(item.id, item.name, item.description, stack_size_to_add)
		add_item(new_item)
		quantity -= stack_size_to_add

# Remove a specific quantity of an item by ID (e.g., removing 15 coins)
func remove_item_quantity(item_id: int, quantity: int) -> void:
	for i in range(items.size()):
		if items[i].id == item_id:
			var item = items[i]
			if item.stack_size >= quantity:
				item.stack_size -= quantity
				if item.stack_size == 0:
					items.remove_at(i)
				break
			else:
				quantity -= item.stack_size
				items.remove_at(i)

# Print all inventory items
func print_inventory() -> void:
	print("Inventory contains:")
	for item in items:
		print(item.get_item_details())

