extends AnimatableBody2D

@onready var timer = $Timer

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()



func _on_area_2d_body_entered(body):
	
	if body.is_in_group("Player") and body.velocity.y >= -100:
		timer.start()


func _on_timer_timeout():
	queue_free()
