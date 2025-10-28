extends CenterContainer


func _ready():
	var screen_size = get_viewport_rect().size
	
	position.x = screen_size.x / 2
	position.y = screen_size.y / 2
