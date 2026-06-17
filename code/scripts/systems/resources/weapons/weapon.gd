@icon("res://art/graphics/2d/engine/weapon.png")

class_name Weapon
extends Resource

@export var magazine = 8

@export var firerate = 0.5
@export var reload_time = 1.5

@export var burst = 1

@export var renderer : PackedScene
@export var fire : PackedScene

@export var accuracy : float
