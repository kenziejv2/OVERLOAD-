extends Control

signal pressure_finished(success: bool)

@onready var safe_zone: ColorRect = $SafeZone
@onready var needle: ColorRect = $Needle
@onready var status_label: Label = $Status

const METER_WIDTH := 300.0
const NEEDLE_SPEED := 150.0
const SAFE_ZONE_WIDTH := 40.0

var needle_position := 150.0
var active := false

func _ready() -> void:
	randomize_target()
	update_needle()

func _process(delta: float) -> void:
	if not active:
		return
	
	var direction := 0.0
	
	if Input.is_action_pressed("left"):
		direction -= 1.0
	if Input.is_action_pressed("right"):
		direction += 1.0
	
	needle_position += direction * NEEDLE_SPEED * delta
	needle_position = clampf(needle_position, 0.0, METER_WIDTH - 5.0)
	
	update_needle()

func _input(event: InputEvent) -> void:
	if not active:
		return
	
	if event.is_action_pressed("calibrate"):
		check_pressure()

func randomize_target() -> void:
	var target_position := randf_range(
		0.0,
		METER_WIDTH - SAFE_ZONE_WIDTH
	)
	
	safe_zone.position.x = target_position

func update_needle() -> void:
	needle.position.x = needle_position

func check_pressure() -> void:
	active = false
	
	var target_start := safe_zone.position.x
	var target_end := target_start + safe_zone.size.x
	
	var success := (
		needle_position >= target_start
		and needle_position <= target_end
	)
	
	if success:
		status_label.text = "VALVE REGULATED!"
		status_label.add_theme_color_override(
			"font_color", Color("55e89a")
		)
	else:
		status_label.text = "REGULATION FAILED!"
		status_label.add_theme_color_override(
			"font_color", Color("ff4545")
		)
	
	pressure_finished.emit(success)
