extends Control

@onready var time_label: Label = $CenterContainer/Panel/VBoxContainer/Time
@onready var retry_button: Button = $CenterContainer/Panel/VBoxContainer/RetryButton
@onready var menu_button: Button = $CenterContainer/Panel/VBoxContainer/MenuButton
var transitioning := false

func _ready() -> void:
	var final_time = RunData.survival_time
	retry_button.disabled = false
	menu_button.disabled = false
	
	@warning_ignore("integer_division")
	time_label.text = "TIME SURVIVED: %02d:%02d" % [
		int(final_time) / 60,
		int(final_time) % 60
	]

	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)


func _on_retry_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	retry_button.disabled = true
	menu_button.disabled = true
	
	$ButtonSFX.play()
	await $ButtonSFX.finished
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_menu_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	retry_button.disabled = true
	menu_button.disabled = true
	
	$ButtonSFX.play()
	await $ButtonSFX.finished
	get_tree().change_scene_to_file("res://Scenes/title_screen.tscn")
