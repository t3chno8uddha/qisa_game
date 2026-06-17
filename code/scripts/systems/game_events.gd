extends Node

signal freeze
signal unfreeze

var is_frozen: bool = false

func _ready():
	freeze.connect(func(): is_frozen = true)
	unfreeze.connect(func(): is_frozen = false)
