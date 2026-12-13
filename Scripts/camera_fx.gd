extends Camera2D

var shake_strength := 0.0
var shake_decay := 8.0
var original_position := Vector2.ZERO
var reactor_manager: Node

func _ready() -> void:
	original_position = position
	reactor_manager = get_tree().current_scene.get_node("ReactorGov")


func _process(delta: float) -> void:
	if reactor_manager.stability < 15.0:
		if shake_strength <= 0.0:
			start_shake(5.0)
	
	if shake_strength > 0.0:
		shake_strength = move_toward(
			shake_strength, 0.0, shake_decay * delta
		)
		
		position = original_position + Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		position = original_position


func start_shake(amount: float) -> void:
	shake_strength = max(shake_strength, amount)
