class_name MapService

var _level_node: Node

func load_level_node(node: Node):
	_level_node = node
	
func get_level_node() -> Node:
	return _level_node
	
