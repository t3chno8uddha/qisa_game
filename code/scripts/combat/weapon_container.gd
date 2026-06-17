@icon("res://art/graphics/2d/engine/gun.png")

class_name WeaponContainer
extends Node3D

var weapon: Weapon

var can_fire = true

var fire: Object
var weapon_node: WeaponNode

var spawner: Node3D

func _ready():
	spawner = $spawner

func initialize(new_weapon: Weapon):
	if new_weapon != null:
		weapon = new_weapon
		
		if weapon_node != null:	weapon_node.queue_free()
		
		weapon_node = weapon.renderer.instantiate()
		add_child(weapon_node)
		
		weapon_node.pivot.global_position = $handle.global_position
		
		fire = weapon.fire

func fire_weapon(alliance: Alliance.Team, stats: PlayerUpgradeSystem):
	if can_fire:
		can_fire = false
		
		await get_tree().create_timer(0.05).timeout
		
		weapon_node.animate()
		
		for i in range(weapon.burst):
			fire_instance(fire.instantiate(), alliance, stats)
		
		$firerate.stop()
		var firerate = weapon.firerate
		$firerate.start(firerate)

func fire_cooldown():
	can_fire = true

func fire_instance(instance: Node3D, team: Alliance.Team, stats: PlayerUpgradeSystem):
	instance.position = spawner.global_position
	instance.rotation = spawner.global_rotation
	
	instance.rotation_degrees.y += randf_range(-weapon.accuracy / 2, weapon.accuracy / 2)
	var attack = instance as Attack
	
	attack.alliance = team
	attack.damage += stats.damage
	
	if instance is ProjectileAttack:
		instance.speed += stats.velocity
		
		if team == Alliance.Team.Enemy:
			instance.speed /= 2
	
	get_tree().root.add_child(instance)
