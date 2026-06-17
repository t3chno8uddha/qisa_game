class_name PlayerUpgradeSystem
extends Resource

enum Stat { Health, Damage, Firerate, Speed, Velocity }

@export var hp: int = 0
@export var damage: int = 0
@export var rate: float = 0
@export var speed: float = 0
@export var velocity: float = 0

static func upgrade_label(stat: Stat):
	match stat:
		Stat.Health:   return "Health"
		Stat.Damage:   return "Damage"
		Stat.Firerate: return "Fire Rate"
		Stat.Speed:    return "Speed"
		Stat.Velocity: return "Velocity"
	return ""
