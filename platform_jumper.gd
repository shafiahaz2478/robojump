extends AnimatableBody2D
@export var launch_velocity = -1200

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.velocity.y >= -100:
		print("heloo")
		body.jumper = true
		


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
