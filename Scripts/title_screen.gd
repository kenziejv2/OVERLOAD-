
extends Control

@onready var start_button: Button = $CenterContainer/Panel/VBoxContainer/StartButton
@onready var how_to_play_button: Button = $CenterContainer/Panel/VBoxContainer/GuideButton
@onready var quit_button: Button = $CenterContainer/Panel/VBoxContainer/QuitButton
@onready var button_sfx: AudioStreamPlayer = $ButtonSFX

var transitioning := false

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _on_start_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	start_button.disabled = true
	how_to_play_button.disabled = true
	quit_button.disabled = true
	
	button_sfx.play()
	await button_sfx.finished
	
	RunData.survival_time = 0.0
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_how_to_play_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	start_button.disabled = true
	how_to_play_button.disabled = true
	quit_button.disabled = true
	
	button_sfx.play()
	await button_sfx.finished
	
	get_tree().change_scene_to_file("res://Scenes/how_to_play.tscn")


func _on_quit_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	start_button.disabled = true
	how_to_play_button.disabled = true
	quit_button.disabled = true
	
	button_sfx.play()
	await button_sfx.finished
	
	get_tree().quit()
