@icon("res://art/graphics/2d/engine/hitbox.png")

class_name ComponentHitbox
extends Area3D

@export var master: Node3D

func _on_area_entered(area: Area3D):
	var hit_area = area as ComponentHitbox
	
	if !master:
		return
	if !hit_area.master:
		return
	
	master.hit (hit_area.master)
