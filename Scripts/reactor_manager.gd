extends Node
@warning_ignore("unused_signal")
signal calibration_requested

@warning_ignore("unused_signal")
signal power_calibration_requested

@warning_ignore("unused_signal")
signal pressure_calibration_requested

var survival_time: float = 0.0
var game_over: bool = false

var temperature: float = 30.0
var pressure: float = 50.0
var stability: float = 100.0
var power_output: float = 50.0
var cooling: float = 40.0
var cooling_broken: bool = false
var pressure_release: float = 0.0
var malfunction_active: bool = false
var malfunction_timer: float = 12.0
var pressure_leaking := false
var pressure_leak_timer := 18.0

var repairing: bool = false
var repair_timer: float = 0.0
var repair_duration: float = 3.0
var current_warning: String = ""

func _process(delta: float) -> void:
	if game_over:
		return
	
	var heat_generated := power_output * 0.08
	var heat_removed := 0.0 if cooling_broken else cooling * 0.05
	
	temperature += (heat_generated - heat_removed) * delta
	var pressure_generated := (temperature - 50.0) * 0.01
	
	var leak_pressure := 0.0
	if pressure_leaking:
		leak_pressure = 0.5
	
	pressure += (pressure_generated + leak_pressure - pressure_release) * delta
	pressure = clamp(pressure, 0.0, 100.0)
	
	var temp_risk: float = max(temperature - 60.0, 0.0)
	var pres_risk: float = max(pressure - 65.0, 0.0)
	
	var total_risk := temp_risk + pres_risk
	
	if total_risk > 0.0:
		stability -= total_risk * 0.025 * delta
	else:
		stability += 0.3 * delta
	stability = clamp(stability, 0.0, 100.0)
	
	if not malfunction_active:
		malfunction_timer -= delta
		
		if malfunction_timer <= 0.0:
			cooling_broken = true
			malfunction_active = true
			print("Cooling system is broken")
	
	if repairing:
		repair_timer -= delta
		
		if repair_timer <= 0.0:
			repair_cooling()
	
	if not pressure_leaking:
		pressure_leak_timer -= delta

		if pressure_leak_timer <= 0.0:
			pressure_leaking = true
			print("Pressure leaking")
	
	update_warning()
	if stability > 0.0:
		survival_time += delta
	elif stability <= 0.0:
		stability = 0.0
		
		if not game_over:
			game_over = true
			RunData.survival_time = survival_time
			get_tree().change_scene_to_file("res://Scenes/game_over.tscn")


func repair_cooling() -> void:
	cooling_broken = false
	malfunction_active = false
	repairing = false
	malfunction_timer = 15.0

func start_repair() -> void:
	if repairing:
		return
	
	if cooling_broken:
		repairing = true
		repair_timer = repair_duration

func repair_pressure_leak() -> void:
	pressure_leaking = false
	pressure_leak_timer = 25.0
	pressure_release = max(pressure_release, 0.5)
	print("Pressure leak repaired!")


func cycle_pressure_release() -> void:
	if pressure_release < 0.25:
		pressure_release = 0.5
	elif pressure_release < 0.75:
		pressure_release = 1.0
	else:
		pressure_release = 0.0
	

func update_warning() -> void:
	if cooling_broken:
		current_warning = "COOLING FAILURE! Repair the Cooling Station."
	elif pressure_leaking:
		current_warning = "PRESSURE LEAK! Use the Control Terminal!"
	elif temperature > 70.0 and pressure > 75.0:
		current_warning = "CRITICAL! Reduce heat and release pressure!"
	elif temperature > 70.0:
		current_warning = "HIGH TEMPERATURE! Increase cooling or reduce power."
	elif pressure > 75.0:
		current_warning = "HIGH PRESSURE! Increase pressure release."
	elif stability < 50.0:
		current_warning = "WARNING! Reactor stability is low."
	else:
		current_warning = "SYSTEM WORKING"
