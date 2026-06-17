@icon("res://art/graphics/2d/engine/health.png")
class_name HealthComponent
extends Node

signal health_changed(health: HealthComponent)

@export var maximum: int = 1
@export var hp: int = 1

func damage(attack: Attack):
	set_health(hp-attack.damage)

func heal(value: int):
	set_health(hp+value)

func upgrade(amount: int):
	maximum += amount
	set_health(maximum)

func set_health(amount: int):
	hp = clamp(amount, 0, maximum)
	health_changed.emit(self)
