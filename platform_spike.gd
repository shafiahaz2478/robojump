extends AnimatableBody2D


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.velocity.y >= -100:
		body.die()
