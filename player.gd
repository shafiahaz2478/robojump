extends CharacterBody2D

signal player_climbed
signal died
signal jumpers

@export var speed = 500
const JUMP_VELOCITY = -1000.0 
var touch_move_direction = 0.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var animated_sprite = $AnimatedSprite2D

var score = 0

var jumper = false


@export var world_container: Node2D
@export var debug: Label


var was_in_air = false



func _ready():
	var screen_size = get_viewport_rect().size
	
	position.x = screen_size.x / 2
	position.y = screen_size.y / 2

func _update_animation():
	if (not is_on_floor()) and velocity.y < 0:
		if animated_sprite.animation != "jump":
			animated_sprite.play("jump")
	else:
		if animated_sprite.animation != "default":
			animated_sprite.play("default")



func _physics_process(delta):
	_update_animation()
	if not is_on_floor():
		velocity.y += gravity * delta
		was_in_air = true 
	else:
		if was_in_air:
			was_in_air = false
			var collision = get_last_slide_collision()
			if collision:
				var platform_node = collision.get_collider()
				
				if platform_node:
					_on_player_landed(platform_node)
	if is_on_floor() and not jumper:
		velocity.y = JUMP_VELOCITY
	
	if jumper:
		velocity.y = -2200
		jumpers.emit()
		jumper = false
	velocity.x = touch_move_direction * speed
	if touch_move_direction == 0: 
		var direction = Input.get_axis("ui_left", "ui_right")
		velocity.x = direction * speed
	var screen_size = get_viewport_rect().size
	if position.x > screen_size.x:
		position.x = 0

	if position.x < 0:
		position.x = screen_size.x
	move_and_slide()

func _on_player_landed(platform):

	var screen_size = get_viewport_rect().size
	var scroll_threshold = screen_size.y / 2
	
	if platform.global_position.y < scroll_threshold:
		
		player_climbed.emit()

func die():
	died.emit()
	hide()
	$CollisionShape2D.set_deferred("disabled", true)

func _input(event):
	if event is InputEventScreenTouch:
		print(event.is_pressed())
		if event.is_pressed():
			var screen_width = get_viewport_rect().size.x
			print(event.position.x)
			if event.position.x < screen_width / 2:
				touch_move_direction = -1.0 
			else:
				touch_move_direction = 1.0 
		else: 
			touch_move_direction = 0.0 


func _on_jumpers() -> void:
	pass
