extends TextureProgressBar

@export var health: HealthComponent
@export var hp_text: Label

func _ready():
	health.health_changed.connect(_on_health_changed)
	_update()

func _on_health_changed(component: HealthComponent):
	if component != health: return
	_update()

func _update():
	max_value = health.maximum
	value = health.hp
	
	if hp_text:
		hp_text.text = str(health.hp)
