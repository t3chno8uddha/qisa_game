@icon("res://art/graphics/2d/engine/clickbox.png")
extends Area3D

var is_selected: bool = false

func _mouse_entered():
	if !is_selected:	is_selected = true
func _mouse_exited():
	if is_selected:		is_selected = false

func _input(_event):
	if is_selected:
		if Input.is_action_just_pressed("fire_weapon"):
			get_parent().click()
