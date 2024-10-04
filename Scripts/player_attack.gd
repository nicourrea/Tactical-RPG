class_name PlayerAttack 

static func attack(attacker : Character, target : Character) -> void:
	target.change_hp(-1)

	print(attacker.character_data.name, " attacked ", target.character_data.name, " and has reduced their health by 1. ")
	print(target.character_data.name, " now has ", target.character_data.hp, " HP left. ")
	
