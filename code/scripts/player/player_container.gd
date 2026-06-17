@icon("res://art/graphics/2d/engine/player.png")
class_name PlayerContainer
extends CharacterContainer

var ability

@export var character: PlayerCharacter

@onready var crosshair_renderer = $controller/crosshair/renderer
@onready var controller: CharacterBody3D = $controller
@onready var weapon_container: WeaponContainer = $controller/weapon
@onready var model = $controller/renderer
@onready var rig = $controller/renderer/rig

@export var lean_amounts := Vector2(-25.0, -30.0)
@export var lean_speed := 8.0

func _ready():
	super()
	print("[CharacterContainer] connecting freeze signals")
	game_events.freeze.connect(func(): state = CharacterState.frozen)
	game_events.unfreeze.connect(func(): state = CharacterState.idle)
	initialize_pc()
	$controller/weapon.initialize(weapon)
	health = $controller/c_health
	health.maximum = character.health
	health.set_health(health.maximum)
	
	if upgrades == null:
		upgrades = PlayerUpgradeSystem.new()
	
	alliance = Alliance.Team.Player

func _process(delta):
	handle_movement()
	handle_aiming(delta)
	
	if Input.is_action_pressed("fire_weapon"):
		if state != CharacterState.roll and state != CharacterState.frozen:
			weapon_container.fire_weapon(alliance, upgrades)

func _input(_event):
	if state == CharacterState.frozen:
		return
		
	if Input.is_action_just_pressed("fire_ability"):
		pass
	if Input.is_action_just_pressed("roll"): roll()

func movement_direction():
	return Input.get_vector("go_l", "go_r", "go_u", "go_d")

func movement_velocity():
	var dir = movement_direction()
	return Vector3(dir.x, 0, dir.y).normalized() * (character.speed + upgrades.speed)

func handle_movement():
	if state == CharacterState.roll:
		controller.move_and_slide()
		return
	
	if state == CharacterState.frozen:
		return
	
	controller.velocity = movement_velocity()
	controller.position.y = 0
	
	if controller.velocity != Vector3.ZERO:
		state = CharacterState.move
	else:
		state = CharacterState.idle
		
	controller.move_and_slide()

func handle_aiming(delta):
	if state == CharacterState.roll or state == CharacterState.frozen:
		return
	
	var cursor_pos = $controller/crosshair.global_position
	var dist = cursor_pos.distance_to(controller.global_position)
	
	if dist > 0.1:
		var target = cursor_pos
		target.y = weapon_container.global_transform.origin.y
		model.look_at(target)
		weapon_container.look_at(target)
		toggle_crosshair(true)
	elif controller.velocity != Vector3.ZERO:
		model.look_at(controller.global_position + controller.velocity)
		weapon_container.look_at(controller.global_position + controller.velocity)
		toggle_crosshair(false)
	
	var vel = controller.velocity
	if vel.length() > 0.1:
		var local_vel = model.global_transform.basis.inverse() * vel
		var target_roll = -local_vel.x / character.speed * deg_to_rad(lean_amounts.x)
		var target_pitch = local_vel.z / character.speed * deg_to_rad(lean_amounts.y)
		rig.rotation.z = lerp(rig.rotation.z, target_roll, delta * lean_speed)
		rig.rotation.x = lerp(rig.rotation.x, target_pitch, delta * lean_speed)
	else:
		rig.rotation.x = lerp(rig.rotation.x, 0.0, delta * lean_speed)
		rig.rotation.z = lerp(rig.rotation.z, 0.0, delta * lean_speed)

func toggle_crosshair(on):
	if crosshair_renderer.visible != on:
		crosshair_renderer.visible = on

func fire_ability():
	var instance = ability.instantiate() as Node3D
	get_tree().root.add_child(instance)
	instance.position = $controller/weapon/spawner.global_position
	instance.rotation = $controller/weapon/spawner.global_rotation

func initialize_pc():
	pass

func damage(attack: Attack):
	if state == CharacterState.roll: return
	health.damage(attack)
	if health.hp <= 0:
		defeat()

func defeat():
	get_tree().call_deferred("reload_current_scene")

func roll():
	if state == CharacterState.roll: return
	
	var dir = movement_direction()
	var roll_dir = Vector3(dir.x, 0, dir.y).normalized()
	
	if roll_dir == Vector3.ZERO:
		roll_dir = -model.global_transform.basis.z.normalized()
		
	var roll_speed = character.roll_length / character.roll_time
	controller.velocity = roll_dir * roll_speed
	state = CharacterState.roll
	
	var original_rotation = rig.rotation
	var original_y = rig.position.y
	
	rig.rotation = Vector3(0, original_rotation.y, 0)
	var clean_basis = rig.transform.basis
	
	var global_axis = Vector3.UP.cross(roll_dir).normalized()
	var local_axis = (model.global_transform.basis.inverse() * global_axis).normalized()
	
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	
	tween.tween_method(func(angle: float):
		rig.transform.basis = clean_basis.rotated(local_axis, angle)
	, 0.0, deg_to_rad(360.0), character.roll_time)
	
	var hop_height = 1.0
	var half_time = character.roll_time / 2.0
	
	tween.tween_property(rig, "position:y", original_y + hop_height, half_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(rig, "position:y", original_y, half_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).set_delay(half_time)
	
	await tween.finished
	
	if state == CharacterState.roll:
		state = CharacterState.idle
		rig.rotation = Vector3(0, original_rotation.y, 0)
		rig.position.y = original_y
