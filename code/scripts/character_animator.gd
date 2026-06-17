@icon("res://art/graphics/2d/engine/graphics.png")
extends Node3D

@export var character: CharacterContainer
@onready var animator: AnimationPlayer = $animator

var prefix: String

func _ready():
	initialize_skin(character.character.skin)
	prefix = character.character.prefix
	game_events.freeze.connect(func(): animator.pause())
	game_events.unfreeze.connect(func(): animator.play())

func initialize_skin(skin: Mesh):
	$rig/Skeleton3D/mesh.mesh = skin

func _process(_delta):
	match character.state:
		CharacterContainer.CharacterState.idle: animator.play("idle")
		CharacterContainer.CharacterState.move: animator.play("run")
