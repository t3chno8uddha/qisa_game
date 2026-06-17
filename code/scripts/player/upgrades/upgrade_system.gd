@icon("res://art/graphics/2d/engine/upgrade.png")
class_name UpgradeSystem
extends Node

@export var card_scene: PackedScene
@export var player: PlayerContainer
@export var spawn_marker: Node3D

@export_group("Upgrades")
@export var health_upgrade: PlayerUpgrade
@export var damage_upgrade: PlayerUpgrade
@export var rate_upgrade: PlayerUpgrade
@export var speed_upgrade: PlayerUpgrade
@export var velocity_upgrade: PlayerUpgrade

@export_group("Layout")
@export var card_spread: float = 2.0
@export var _interval: float = 10.0

var _active_cards: Array = []

func _ready():
	$timer.wait_time = _interval
	$timer.timeout.connect(_on_timer_timeout)
	$timer.start()

func _on_timer_timeout():
	_spawn_cards()

func _spawn_cards():
	var available: Array[PlayerUpgrade] = []
	if health_upgrade:   available.append(health_upgrade)
	if damage_upgrade:   available.append(damage_upgrade)
	if rate_upgrade:     available.append(rate_upgrade)
	if speed_upgrade:    available.append(speed_upgrade)
	if velocity_upgrade: available.append(velocity_upgrade)

	if available.size() < 3:
		_advance_timer()
		return

	available.shuffle()
	var chosen = available.slice(0, 3)

	$timer.stop()
	game_events.freeze.emit()

	var base_pos = spawn_marker.global_position
	var right = spawn_marker.global_transform.basis.x

	for i in range(3):
		var upgrade: PlayerUpgrade = chosen[i]
		var instance: UpgradeCard = card_scene.instantiate()
		get_tree().current_scene.add_child(instance)

		instance.global_position = base_pos + right * (i - 1) * card_spread
		instance.global_rotation = spawn_marker.global_rotation
		instance.player_upgrade = upgrade
		instance.initialize_text()
		instance.upgrade.connect(_on_card_chosen)

		_active_cards.append(instance)

func _on_card_chosen(stat: PlayerUpgradeSystem.Stat, _amount: float):
	for c in _active_cards:
		if is_instance_valid(c): c.queue_free()
	_active_cards.clear()

	game_events.unfreeze.emit()
	_advance_timer()

func _advance_timer():
	_interval += 1.0
	$timer.wait_time = _interval
	$timer.start()
