extends Node

@onready var min_pos: Vector3 = $min.position
@onready var max_pos: Vector3 = $max.position

@export var enemies: Array[EnemyCharacter]
@export var min_spawn_distance: float = 5.0
@export var max_spawn_distance: float = 20.0

@export_group("Pacing")
@export var interval_start: float = 2.0
@export var interval_min: float = 0.3
@export var acceleration: float = 0.05

var _interval: float

@export var camera: Camera3D

func _get_spawn_position() -> Vector3:
	for _attempt in range(30):
		var x = randf_range(min_pos.x, max_pos.x)
		var z = randf_range(min_pos.z, max_pos.z)
		var pos = Vector3(x, 0, z)
		if not camera.is_position_in_frustum(pos):
			return pos
	
	# Fallback
	return Vector3(randf_range(min_pos.x, max_pos.x), 0, randf_range(min_pos.z, max_pos.z))

func _ready():
	_interval = interval_start
	$spawn_timer.wait_time = _interval
	$spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	$spawn_timer.start()
	
	game_events.freeze.connect(func(): $spawn_timer.stop())
	game_events.unfreeze.connect(func():
		$spawn_timer.wait_time = _interval
		$spawn_timer.start())

func _on_spawn_timer_timeout():
	_spawn_enemy()
	_interval = max(interval_min, _interval - acceleration)
	$spawn_timer.wait_time = _interval
	$spawn_timer.start()

func _spawn_enemy():
	if enemies.is_empty(): return
	
	var character: EnemyCharacter = enemies.pick_random()
	var instance = character.container.instantiate()
	
	if not instance is EnemyContainer:
		instance.queue_free()
		return
	
	instance.character = character
	$enemies.add_child(instance)
	instance.global_position = _get_spawn_position()
