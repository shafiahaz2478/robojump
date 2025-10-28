extends Control

@onready var name_edit = $VBoxContainer/NameEdit
@onready var play_button = $VBoxContainer/PlayButton

func _ready():
	play_button.pressed.connect(_on_play_button_pressed)

func _on_play_button_pressed():
	var input_name = name_edit.text

	if not input_name.is_empty():
		PlayerData.player_name = input_name
		get_tree().change_scene_to_file("res://game.tscn")

	


func _on_name_edit_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.is_pressed():
		name_edit.grab_focus()
