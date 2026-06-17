@icon("res://art/graphics/2d/engine/enemy.png")

extends CharacterContainer
class_name EnemyContainer

@export var player : PlayerContainer

@export var character: EnemyCharacter
@export var controller: CharacterBody3D

func _ready():
	super()
	game_events.freeze.connect(func(): controller.velocity = Vector3.ZERO)
	player = get_tree().get_first_node_in_group("Player")
	state = CharacterState.move
	renderer = $renderer
	$weapon.initialize(character.weapon)
	health = $c_health
	health.maximum = character.health
	health.hp = health.maximum
	if upgrades == null:
		upgrades = PlayerUpgradeSystem.new()
	
	alliance = Alliance.Team.Enemy

func _process(_delta):
	if state == CharacterState.frozen: return
	var distance = global_position.distance_to(player.controller.global_position)
	
	handle_aiming()
	
	if distance < character.attack_range:
		$weapon.fire_weapon(alliance, upgrades)
	
	match state:
		CharacterState.move:
			handle_movement()
			
			if distance < character.leave_range:
				state = CharacterState.idle
		CharacterState.idle:
			controller.velocity = Vector3.ZERO
			
			if distance > character.leave_range + character.attack_range:
				state = CharacterState.move

func player_direction():
	return -(position - player.controller.global_position).normalized()

func handle_movement():
	controller.velocity = player_direction() * character.speed
	controller.move_and_slide()

func handle_aiming():
	$renderer.look_at(player.controller.global_position)
	$weapon.look_at(player.controller.global_position)

func defeat():
	queue_free()
