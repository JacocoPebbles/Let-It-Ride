extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var car := $SubViewportContainer/SubViewport/Node3D/Player
@onready var cam := $SubViewportContainer/SubViewport/Node3D/CamCenter/Camera3D
var pos := Vector2.ZERO
var off := Vector2.UP / 40.0

func _ready() -> void:
	car.direction = -2.44
	car.light_toggle = true

func _process(delta: float) -> void:
	pos = -get_global_mouse_position() + size/2.0
	off = off.rotated(delta * 0.5)
	
	cam.rotation = cam.rotation.move_toward(Vector3(pos.y / (size.y * 20.0) + off.y, pos.x / (size.x * 20.0) + off.x, 0), 0.5 * delta)
	
	car.get_inputs()
	car.do_gravity(delta)
	car.set_lights()
	for light in car.headlights.get_children():
		light.light_energy = 0.5
	car.do_hop()
	car.set_car_visuals(delta)
	car.move_and_slide()
	
	car.position.x = 3.0
	car.position.z = -9.4

func _on_visibility_changed() -> void:
	if not visible or not main:
		return
	
	car.set_body_color(main.player_color)
	car.set_mesh(main.player_mesh)
