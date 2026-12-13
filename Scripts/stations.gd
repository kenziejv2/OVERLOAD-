extends Area2D

@export var station_name := "Station"
@export var station_color := Color("00bdd9ff")

@onready var visual: Polygon2D = $Polygon2D

func _ready() -> void:
	visual.polygon = make_polygon(30.0, 4)
	visual.color = station_color

func make_polygon(radius: float, sides: int) -> PackedVector2Array:
	var points := PackedVector2Array()

	for i in range(sides):
		var angle := TAU * i / sides - PI / 4.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)

	return points

func interact(reactor_manager: Node) -> void:
	match station_name:
		"Cooling Station":
			if reactor_manager.cooling_broken:
				reactor_manager.start_repair()
				return
				
			reactor_manager.calibration_requested.emit()
			reactor_manager.cooling = min(reactor_manager.cooling + 10.0, 100.0)
			print("cool")
			
		"Power Relay":
			reactor_manager.power_calibration_requested.emit()
			reactor_manager.power_output = max(reactor_manager.power_output - 10.0, 0.0)
			print("power")
			
		"Control Terminal":
			reactor_manager.pressure_calibration_requested.emit()
			reactor_manager.power_output = min(reactor_manager.power_output + 10.0, 100.0)
			reactor_manager.cycle_pressure_release()
			print("control")
