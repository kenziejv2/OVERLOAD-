extends Control

signal power_finished(success: bool)

@onready var target_zone: ColorRect = $Target
@onready var indicator: ColorRect = $Indicator
@onready var status_label: Label = $Status

const METER_WIDTH := 300.0
const MIN_TARGET_WIDTH := 35.0
const MAX_TARGET_WIDTH := 60.0
const INDICATOR_SPEED := 280.0

var indicator_position := 0.0
var moving_right := true
var active := true

func _ready() -> void:
	randomize_target()

func _process(delta: float) -> void:
	if not active:
		return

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
		check_power()

func randomize_target() -> void:
	var target_width := randf_range(
		MIN_TARGET_WIDTH,
		MAX_TARGET_WIDTH
	)

	var target_position := randf_range(
		0.0,
		METER_WIDTH - target_width
	)

	target_zone.position.x = target_position
	target_zone.size.x = target_width

func check_power() -> void:
	active = false

	var target_start := target_zone.position.x
	var target_end := target_start + target_zone.size.x

	var success := (
		indicator_position >= target_start
		and indicator_position <= target_end
	)

	if success:
		status_label.text = "OUTPUT REGULATED!"
		status_label.add_theme_color_override(
			"font_color", Color("55e89a")
		)
	else:
		status_label.text = "OUTPUT DESTABILIZED!"
		status_label.add_theme_color_override(
			"font_color", Color("ff4545")
		)

	power_finished.emit(success)
