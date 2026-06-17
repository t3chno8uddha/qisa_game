class_name ExpirationComponent
extends Timer

func _ready():
	timeout.connect(func(): if is_instance_valid(get_parent()): get_parent().queue_free())
