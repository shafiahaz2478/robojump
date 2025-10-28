extends Control

@onready var score_label = $VBoxContainer/Score
@onready var play_again_button = $VBoxContainer/PlayButton

func _ready():
	score_label.text = "Your Score: " + str(PlayerData.high_score)

	play_again_button.pressed.connect(_on_play_again_button_pressed)

func _on_play_again_button_pressed():
	get_tree().change_scene_to_file("res://game.tscn")
