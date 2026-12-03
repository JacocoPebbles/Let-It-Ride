extends Node3D

@onready var main: Node3D = get_tree().get_first_node_in_group("Main")
@onready var screen := $SubViewportContainer/Screen
@onready var place_data := $Placements/Box.get_children()
@onready var grid := $Placements/Grid
var platforms := []
var car_scene := preload("res://Scenes/Car/car.tscn")
var placements := []
var cars := []

func _ready() -> void:
	for i in range(1, 4):
		platforms.append(screen.get_node("Platform%d" % i))

func reset() -> void:
	for car in cars:
		car.queue_free()
	cars = []
	placements = []
	screen.get_node("Camera3D").current = false
	$SubViewportContainer.hide()
	$SubViewportContainer2.hide()
	$Placements.hide()
	$SubViewportContainer2/Screen/Camera3D/GPUParticles3D.emitting = false
	if screen.has_node("WorldEnvironment"):
		screen.get_node("WorldEnvironment").queue_free()
		screen.get_node("DirectionalLight3D").queue_free()
	for item in grid.get_children():
		item.queue_free()
	

func set_placements(new_placements: Array) -> void:
	placements = new_placements
	
	for i in range(3):
		var racer = placements[i][0]
		var data = main.racer_data[racer]
		var car = car_scene.instantiate()
		car.name = racer
		car.color = data["color"]
		car.set_body_color(car.color)
		car.mesh = data["mesh"]
		car.set_mesh(car.mesh)
		cars.append(car)
		screen.add_child(car)
		car.position = platforms[i].position
	
	$SubViewportContainer.show()
	$SubViewportContainer2.show()
	$Placements.show()
	$SubViewportContainer2/Screen/Camera3D/GPUParticles3D.emitting = true
	screen.get_node("Camera3D").current = true
	
	var i = 2
	for car in cars:
		car.rotation.y = 0.2 * i
		car.direction = 0.2 * i
		i -= 1
	
	var place = 1
	for item in placements:
		add_placement(item[0], place)
		place += 1
	

func add_placement(racer: String, place: int) -> void:
	var data = []
	for item in place_data:
		data.append(item.duplicate())
	
	data[0].text = "%d%s. " % [place, main.num_suff[place]]
	data[1].color =  main.racer_data[racer].color
	data[1].color.a = 0.5
	data[2].text = racer
	data[3].text = "%d" % placements[place - 1][1]
	
	for item in data:
		item.visible = true
		grid.add_child(item)
