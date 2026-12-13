extends Node2D

@onready var platform: Polygon2D = $Platform
@onready var core: Polygon2D = $Core
@onready var reactor_manager = $"../ReactorGov"

var pulse_time := 0.0

func _ready() -> void:
	platform.polygon = make_polygon(90.0, 12)
	platform.color = Color("34465cff")
	
	core.polygon = make_polygon(48.0, 12)
	core.color = Color("20dfffff")


func _process(delta: float) -> void:
	pulse_time += delta
	var stability = reactor_manager.stability
	
	if stability >= 70.0:
		core.color = Color("20dfffff")
	elif stability >= 40.0:
		core.color = Color("ffe34d")
	elif stability >= 15.0:
		core.color = Color("ff8c32")
	else:
		core.color = Color("ff3030")
	
	if stability < 40.0:
		var pulse := 1.0 + sin(pulse_time * 8.0) * 0.15
		core.scale = Vector2(pulse, pulse)
	else:
		core.scale = Vector2.ONE

func make_polygon(radius: float, sides: int) -> PackedVector2Array:
	var points = PackedVector2Array()
	
	for i in range(sides):
		var angle := TAU * i / sides - PI / 2.0
		var point := Vector2(cos(angle) * radius, sin(angle) * radius)
		points.append(point)
	return points
