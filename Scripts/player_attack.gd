class_name PlayerAttack 

static func attack(attacker : CharacterData, target : CharacterData) -> void:
	target.hp -= 1

	if target.hp < 0:
		target.hp = 0
		
	print(attacker.name, "attacked", target.name, "and has reduced their health by 1.")
	print(target.name, "now has", target.hp, "HP left.")
	
	if target.hp == 0:
		print(target.name, "has been vanquished!")
