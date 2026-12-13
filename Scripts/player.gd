extends CharacterBody2D

const SPEED := 180.0

var nearby_stations: Array[Area2D] = []
@onready var interaction_area: Area2D = $InteractArea
@onready var reactor_gov: Node = $"../ReactorGov"

func _ready() -> void:
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)

	velocity = direction * SPEED
	move_and_slide()
	
	if Input.is_action_just_pressed("interact"):
		if nearby_stations.size() > 0:
			var nearest = nearby_stations[0]
			
			for station in nearby_stations:
				if global_position.distance_squared_to(station.global_position) < global_position.distance_squared_to(nearest.global_position):
					nearest = station
			nearest.interact(reactor_gov)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactable"):
		nearby_stations.append(area)
		print("Nearby: ", area.station_name)


func _on_area_exited(area: Area2D) -> void:
	nearby_stations.erase(area)
	print("Left: ", area.name)
