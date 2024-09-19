extends Node

#stats
var level: int
var hp: int
var max_hp: int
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

#FE-style growth rates
var hp_growth: float
var strength_growth: float
var magic_growth: float
var skill_growth: float
var speed_growth: float
var luck_growth: float
var defense_growth: float
var resistance_growth: float

#animation stuff
var animations: Dictionary
var current_animation: String
#setters
func _init(level: int, hp: int, max_hp: int, strength: int, magic: int, skill: int, speed: int, luck: int, defense: int, resistance: int, movement_range: int, experience: int, hp_growth: float, strength_growth: float, magic_growth: float, skill_growth: float, speed_growth: float, luck_growth: float, defense_growth: float, resistance_growth: float) -> void:
	self.name = name
	self.level = level
	self.hp = hp
	self.max_hp = max_hp
	self.strength = strength
	self.magic = magic
	self.skill = skill
	self.speed = speed
	self.luck = luck
	self.defense = defense
	self.resistance = resistance
	self.movement_range = movement_range
	self.experience = experience
	self.hp_growth = hp_growth
	self.strength_growth = strength_growth
	self.magic_growth = magic_growth
	self.skill_growth = skill_growth
	self.speed_growth = speed_growth
	self.luck_growth = luck_growth
	self.defense_growth = defense_growth
	self.resistance_growth = resistance_growth
	
	self.animations = animations
	self.current_animation = current_animation
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
