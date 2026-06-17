extends Node

var gamepad = false

func _input(event):
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		gamepad = false
