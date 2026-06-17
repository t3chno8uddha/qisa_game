extends Node3D
class_name WeaponNode

@export var pivot: Node3D

func animate():
	$animator.play("fire")
