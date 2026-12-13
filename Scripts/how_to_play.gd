extends Control

@onready var back_button: Button = $CenterContainer/Panel/VBoxContainer/BackButton
var transitioning := false

func _ready() -> void:
	back_button.disabled = false
	back_button.pressed.connect(_on_back_pressed)

func _on_back_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	back_button.disabled = true
	
	$ButtonSFX.play()
	await $ButtonSFX.finished
	get_tree().change_scene_to_file("res://Scenes/title_screen.tscn")
