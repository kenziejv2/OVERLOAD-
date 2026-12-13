extends CanvasLayer

@onready  var time_label: Label = $StatsPanel/Panel/VBoxContainer/TimeLabel
@onready var temperature_label: Label = $StatsPanel/Panel/VBoxContainer/TempLabel
@onready var pressure_label: Label = $StatsPanel/Panel/VBoxContainer/PresLabel
@onready var stability_label: Label = $StatsPanel/Panel/VBoxContainer/StabLabel
@onready var power_label: Label = $StatsPanel/Panel/VBoxContainer/PowLabel
@onready var warning_label: Label = $StatsPanel/WarnLabel
@onready var reactor = $"../ReactorGov"

@onready var calibration_panel: Panel = $CalibrationPanel
@onready var calibration_meter = $CalibrationPanel/VBoxContainer/CenterContainer/TimingMeter
@onready var power_panel: Panel = $PowerPanel
@onready var power_meter = $PowerPanel/VBoxContainer/CenterContainer/PowerMeter
@onready var pressure_panel: Panel = $PressurePanel
@onready var pressure_meter = $PressurePanel/VBoxContainer/CenterContainer/PressureMeter

var calibration_locked := false
var power_locked := false
var pressure_locked := false

func _ready() -> void:
	reactor.calibration_requested.connect(_on_calibration_requested)
	calibration_meter.calibration_finished.connect(_on_calibration_finished)
	reactor.power_calibration_requested.connect(_on_power_requested)
	power_meter.power_finished.connect(_on_power_finished)
	reactor.pressure_calibration_requested.connect(_on_pressure_requested)
	pressure_meter.pressure_finished.connect(_on_pressure_finished)

func _process(_delta: float) -> void:
	temperature_label.text = "Temperature: %.1f" % reactor.temperature
	pressure_label.text = "Pressure: %.1f" % reactor.pressure
	stability_label.text = "Stability: %.1f%%" % reactor.stability
	power_label.text = "Power Output: %.1f" % reactor.power_output
	warning_label.visible = true
	warning_label.text = reactor.current_warning
	if reactor.current_warning == "SYSTEM WORKING":
		warning_label.add_theme_color_override(
			"font_color", Color("55e89a")
		)
	else:
		warning_label.add_theme_color_override(
			"font_color", Color("ff4545")
		)
	
	@warning_ignore("integer_division")
	time_label.text = "Time Survived: %02d:%02d" % [
		int(reactor.survival_time) / 60, int(reactor.survival_time) % 60
		]

func _on_calibration_requested() -> void:
	if calibration_locked:
		return
	
	calibration_locked = true
	calibration_panel.visible = true
	
	calibration_meter.active = true
	calibration_meter.indicator_position = 0.0
	calibration_meter.moving_right = true
	calibration_meter.randomize_target()
	
	calibration_meter.status_label.text = "CALIBRATION IN PROGRESS..."
	calibration_meter.status_label.add_theme_color_override(
		"font_color", Color("20dfff")
	)


func _on_calibration_finished(success: bool) -> void:
	if success:
		$"../SuccessSFX".play()
		reactor.cooling = min(reactor.cooling + 20.0, 100.0)
	else:
		$"../BuzzerSFX".play()
		reactor.cooling = max(reactor.cooling - 5.0, 0.0)
	
	await get_tree().create_timer(1.2).timeout
	
	calibration_panel.visible = false
	calibration_locked = false


func _on_power_requested() -> void:
	if power_locked:
		return
	
	power_locked = true
	power_panel.visible = true
	
	power_meter.active = true
	power_meter.indicator_position = 0.0
	power_meter.moving_right = true
	power_meter.randomize_target()
	
	power_meter.status_label.text = "AWAITING INPUT..."
	power_meter.status_label.add_theme_color_override(
		"font_color", Color("20dfff")
	)


func _on_power_finished(success: bool) -> void:
	if success:
		$"../SuccessSFX".play()
		reactor.power_output = max(reactor.power_output - 15.0, 0.0)
	else:
		$"../BuzzerSFX".play()
		reactor.power_output = min(reactor.power_output + 5.0, 100.0)
	
	await get_tree().create_timer(1.2).timeout
	
	power_panel.visible = false
	power_locked = false


func _on_pressure_requested() -> void:
	if pressure_locked:
		return
	
	pressure_locked = true
	pressure_panel.visible = true
	
	pressure_meter.active = true
	pressure_meter.needle_position = 150.0
	pressure_meter.randomize_target()
	pressure_meter.update_needle()
	
	pressure_meter.status_label.text = "ADJUST VALVE"
	pressure_meter.status_label.add_theme_color_override(
		"font_color", Color("20dfff")
	)


func _on_pressure_finished(success: bool) -> void:
	if success:
		$"../SuccessSFX".play()
		if reactor.pressure_leaking:
			reactor.repair_pressure_leak()
		else:
			reactor.pressure_release = clampf(reactor.pressure_release + 0.25, 0.0, 1.0)
	else:
		$"../BuzzerSFX".play()
		reactor.pressure_release = clampf(reactor.pressure_release - 0.10, 0.0, 1.0)
	
	await get_tree().create_timer(1.2).timeout
	
	pressure_panel.visible = false
	pressure_locked = false
