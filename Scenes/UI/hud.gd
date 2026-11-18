extends Control
class_name HUD
var cars
var car
var debug := false:
	set(value):
		debug = value
		$Name.visible = debug
		$Box/Checkpoint.visible = debug
		$Box/Check.visible = debug
		$Speed.visible = debug
		$Box/Skill.visible = debug and car.is_ai
		$OOB.visible = debug
		$StartPlacement.visible = debug
		

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var pcontain = $ParticleContainer
@onready var part = $ParticleContainer/TrickParticles


func _ready() -> void:
	set_process(false)

func _process(_delta: float) -> void:
	$Box/Money.text = "%d" % car.money
	$Placement.text = "%d%s" % [car.placement + 1, main.num_suff[car.placement + 1]]
	$Box/Lap.text = "%d" % car.lap
	$Items.text = ""
	for i in range(len(car.items)):
		if car.items[i] == "Pack" and car.uses[i] is int:
			$Items.text += "%d " % (car.uses[i])
		$Items.text += car.items[i] + "\n" 
	$ItemTimers.text = ""
	for item in car.item_timers.keys():
		$ItemTimers.text += "%.2f" % car.item_timers[item].time_left
	
	if debug:
		$Box/Checkpoint.text = "%d" % car.current_checkpoint
		$Speed.text = "%d" % round(car.boosted_speed)
		$Box/Check.text = "%d" % car.last_check
		$Name.text = "%s" % car.name
		if car.is_ai:
			$Box/Skill.text = "%.2f" % car.skill
		$OOB.value = float(not car.respawning) if car.oob_timer.is_stopped() else car.oob_timer.time_left / car.oob_timer.wait_time

func set_up(follow: Car) -> void:
	cars = get_tree().get_nodes_in_group("Car")
	car = follow
	part.process_material.emission_shape_scale = Vector3.ONE * 1.0 / ceilf(sqrt(main.num_screens))
	part.texture.mesh.size = Vector2.ONE * 1.0 / ceilf(sqrt(main.num_screens))
	$StartPlacement.text = "%d" % (car.placement + 1)

	set_process(true)
