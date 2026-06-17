class_name ProjectileAttack
extends Attack

@export var speed: float = 40

func _process(delta):
	if game_events.is_frozen: return
	position -= transform.basis.z * speed * delta

func hit(_node: Node3D):
	if _node is Attack:
		return
	queue_free()
