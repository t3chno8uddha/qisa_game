extends Node3D
class_name CharacterContainer

enum CharacterState {idle, move, roll, frozen}
@export var state : CharacterState

@export var weapon: Weapon
@export var renderer: Node3D

var health: HealthComponent
@export var upgrades: PlayerUpgradeSystem

@export var alliance: Alliance.Team

func _ready():
	game_events.freeze.connect(func(): state = CharacterState.frozen)
	game_events.unfreeze.connect(func(): state = CharacterState.idle)

func hit(node: Node3D):
	var attack = node as Attack
	if attack:
		if attack.alliance != alliance:	damage(attack)

func damage(attack: Attack):
	health.damage(attack)
	if health.hp <= 0:
		defeat()

func defeat():
	pass

func upgrade(stat: PlayerUpgradeSystem.Stat, amount: float) -> void:
	match stat:
		PlayerUpgradeSystem.Stat.Health:		health.upgrade(int(amount))
		PlayerUpgradeSystem.Stat.Damage:		upgrades.damage += int(amount)
		PlayerUpgradeSystem.Stat.Firerate:	upgrades.rate += amount
		PlayerUpgradeSystem.Stat.Speed:		upgrades.speed += amount
		PlayerUpgradeSystem.Stat.Velocity:	upgrades.velocity += amount
