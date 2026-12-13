extends Control
signal calibration_finished(success: bool)

@onready var target_zone: ColorRect = $Target
@onready var status_label: Label = $Status
@onready var indicator: ColorRect = $Indicator

const METER_WIDTH := 300.0
const MIN_TARGET_WIDTH := 35.0
const MAX_TARGET_WIDTH := 60.0
const INDICATOR_SPEED := 240.0

var indicator_position := 0.0
var moving_right := true
var active := true
var target_hit := false

func _ready() -> void:
	status_label.text = "CALIBRATION REQUIRED!"
	randomize_target()

func _process(delta: float) -> void:
	if moving_right:
		indicator_position += INDICATOR_SPEED * delta
	else:
		indicator_position -= INDICATOR_SPEED * delta
	
	if indicator_position >= METER_WIDTH - 6.0:
		indicator_position = METER_WIDTH - 6.0
		moving_right = false
	elif indicator_position <= 0.0:
		indicator_position = 0.0
		moving_right = true
	
	indicator.position.x = indicator_position

func _input(event: InputEvent) -> void:
	if not active:
		return
		
	if event.is_action_pressed("calibrate"):
		check_calibration()

func randomize_target() -> void:
	var target_width := randf_range(
		MIN_TARGET_WIDTH,
		MAX_TARGET_WIDTH
	)
	
	var max_position := METER_WIDTH - target_width
	
	var target_position := randf_range(
		0.0,
		max_position
	)
	
	target_zone.position.x = target_position
	target_zone.size.x = target_width

func check_calibration() -> void:
	active = false
	
	var target_start := target_zone.position.x
	var target_end := target_start + target_zone.size.x
	
	if indicator_position >= target_start and indicator_position <= target_end:
		target_hit = true
		status_label.text = "CALIBRATION SUCCESSFUL!"
		status_label.add_theme_color_override("font_color", Color("55e89a"))
		calibration_finished.emit(true)
	else:
		target_hit = false
		status_label.text = "CALIBRATION FAILED!"
		status_label.add_theme_color_override("font_color", Color("ff4545"))
		calibration_finished.emit(false)
