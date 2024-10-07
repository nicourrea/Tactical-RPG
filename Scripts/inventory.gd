extends Node

# Preload class
var Item = preload("res://Scripts/item.gd")  

# Create list
var items: Array

func _ready() -> void:
	# Initialize
	items = []
	
	  # Test start
	  # Create new items (ID, Name, Description, Stack Size)
	var sword = Item.new(1, "Sword", "Weapon.", 10) 
	var potion = Item.new(2, "Health Potion", "Restores HP.", 5)

	  # Add items to the inventory
	add_item(sword)
	add_item(potion)

	  # Print the inventory
	print_inventory()
	  # End Test

# Add an item to the inventory
func add_item(item: Item) -> void:
	items.append(item)

# Print all inventory
func print_inventory() -> void:
	for item in items:
		print(item.get_item_details())

# Remove item by ID
func remove_item(item_id: int) -> void:
	for i in range(items.size()):
		if items[i].id == item_id:
			items.remove_at(i)
			break
