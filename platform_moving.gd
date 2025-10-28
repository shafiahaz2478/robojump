extends AnimatableBody2D



@export var speed = 150.0

var direction = 1.0 

func _physics_process(delta):
	position.x += direction * speed * delta
	
	var screen_width = get_viewport_rect().size.x
	
	if position.x > screen_width:
		direction = -1.0
	elif position.x < 0:
		direction = 1.0


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
