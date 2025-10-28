extends Node2D

@export var starting_platform_scene: PackedScene
@export var spikey_platform_scene: PackedScene
@export var platform_scenes: Array[PackedScene]
@onready var camera = $robo/Camera2D
@onready var death_zone = $DeathZone
@onready var score_api_request = $ScoreAPIRequest

const VERTICAL_SPACING = 170.0 
const MAX_HORIZONTAL_OFFSET = 300 

var last_platform_position = Vector2.ZERO

var spawn_history: Array = []
var platform_speed = 200.0  
var speed_increase_per_second = 5.0
var max_speed = 1000.0 
var score = 0
@onready var player = $robo 

var starting_y = 0.0 
var highest_y_pos = 0.0 

func spawn_starting_platform():
	
	var plat = starting_platform_scene.instantiate()
	
	plat.position = player.position + Vector2(0, 120)
	$WorldContainer.add_child(plat)
	
	last_platform_position = plat.position

func spawn_next_platform():
	if platform_scenes.is_empty():
		return
	var available_platforms = platform_scenes.duplicate()
	
	if spawn_history.size() >= 2 and \
	   spawn_history[-1] == spikey_platform_scene and \
	   spawn_history[-2] == spikey_platform_scene:
		
		print("Two spikey platforms in a row! Preventing a third.")
		available_platforms.erase(spikey_platform_scene)

	var chosen_scene = available_platforms.pick_random()
	
	spawn_history.append(chosen_scene)
	if spawn_history.size() > 2:
		spawn_history.pop_front()
	var plat = chosen_scene.instantiate()
	
	var new_y = last_platform_position.y - VERTICAL_SPACING
	var new_x = last_platform_position.x + randf_range(-MAX_HORIZONTAL_OFFSET, MAX_HORIZONTAL_OFFSET)
	
	var screen_width = get_viewport_rect().size.x
	new_x = clamp(new_x, 100, screen_width - 100)
	
	plat.position = Vector2(new_x, new_y)
	$WorldContainer.add_child(plat)
	
	last_platform_position = plat.position

func _ready():
	await get_tree().physics_frame
	player.died.connect(_on_player_died)
	starting_y = player.position.y
	highest_y_pos = starting_y
	spawn_starting_platform()
	$UI/ScoreLabel/HighScoreLable.text = "High Score: " + str(PlayerData.high_score)

	for i in 15:
		spawn_next_platform()
		
func _on_player_climbed():
	
			
		
	for i in range(4):
		spawn_next_platform()
	
	
	death_zone.position.y = $robo.position.y + 1000
	
func _on_player_died():
	if PlayerData.high_score <= score:
			PlayerData.high_score = score
			submit_new_high_score(PlayerData.player_name, score)
			return
	get_tree().change_scene_to_file("res://death_menu.tscn")
	
	
func _process(_delta):
	highest_y_pos = min(highest_y_pos, player.position.y)
	
	var distance_climbed = starting_y - highest_y_pos
	
	var current_score = int(distance_climbed / 10)
	score = current_score
	
	$UI/ScoreLabel.text = "Score: " + str(current_score)
	

func submit_new_high_score(username, score_value):
	print("Submitting new high score...")
	var url = "https://localhost:8080/api/score" #backend api point
	var body = {"username": username, "score": score_value}
	var body_json = JSON.stringify(body)
	var headers = [
		"Content-Type: application/json",
		"Accept: application/json",
		"Content-Length: " + str(body_json.to_utf8_buffer().size())
	]
	score_api_request.request(url, headers, HTTPClient.METHOD_POST, body_json)
	
	var result_args = await score_api_request.request_completed
	
	var result = result_args[0]
	var response_code = result_args[1]
	
	print(result)
	
	
	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		print("High score successfully submitted!")
	else:
		print("Error submitting high score. Response code: ", response_code)
		
	get_tree().change_scene_to_file("res://death_menu.tscn")


func _on_death_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.die()


func _on_robo_jumpers() -> void:
	print("spawning extra")
	for i in range(15):
		spawn_next_platform()
