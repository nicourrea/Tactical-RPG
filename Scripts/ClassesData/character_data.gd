class_name CharacterData


#force, valid types: player, enemy
var force: String = "none" 

#stats
var level: int
var hp: int = 10
var max_hp: int = 10
var mp: int
var strength: int
var magic: int
var skill: int
var speed: int
var luck: int
var defense: int
var resistance: int
var movement_range: int 
var experience: int

# FE-style growth rates
var hp_growth: float
var strength_growth: float
var magic_growth: float
var skill_growth: float
var speed_growth: float
var luck_growth: float
var defense_growth: float
var resistance_growth: float

# Animation stuff
var animations: SpriteFrames
var char_name: String = "tony"

# Setters
func _init(animations_2d: SpriteFrames) -> void:
	self.animations = animations_2d
