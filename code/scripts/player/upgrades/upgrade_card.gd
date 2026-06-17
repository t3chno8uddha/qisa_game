@icon("res://art/graphics/2d/engine/upgrade_card.png")
class_name UpgradeCard
extends Node

@export var player_upgrade: PlayerUpgrade

signal upgrade(stat: PlayerUpgradeSystem.Stat, amount: float)

var player: CharacterContainer

@onready var label: Label3D = $label

func _ready():
	player = get_tree().get_first_node_in_group("Player")
	upgrade.connect(player.upgrade)

func initialize_text():
	label.text = PlayerUpgradeSystem.upgrade_label(player_upgrade.stat) + "\n.\n+" + str(player_upgrade.amount)

func click():
	upgrade.emit(player_upgrade.stat, player_upgrade.amount)
	upgrade.disconnect(player.upgrade)
	queue_free()
