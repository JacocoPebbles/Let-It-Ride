extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var car := $SubViewportContainer/SubViewport/Node3D/Player
@onready var arm := $SubViewportContainer/SubViewport/Node3D/SpringArm3D
@onready var color_picker := $Color/ColorPicker
@onready var mesh_picker := $Body/ItemList

var rot_v := 0.0
var d := 1.0

func _ready() -> void:
	color_picker.color = main.player_color
	set_process(visible)

func _process(delta: float) -> void:
	var input := Input.get_axis("steer_left", "steer_right")
	if input != 0.0:
		d = input
		rot_v = move_toward(rot_v, Input.get_axis("steer_left", "steer_right") * 2.0, 4.0 * delta)
	else:
		rot_v = move_toward(rot_v, 0.3 * d, 2.0 * delta)

	arm.rotate_y(rot_v * delta)
	
	if Input.is_action_just_pressed("headlights"):
		car.light_toggle = not car.light_toggle
	
	car.get_inputs()
	car.do_gravity(delta)
	car.set_movement(delta)
	car.set_lights()
	car.do_hop()
	car.set_car_visuals(delta)
	car.move_and_slide()
	
	car.direction = 0.0
	car.position.x = 0.0
	car.position.z = 0.0

func _on_visibility_changed() -> void:
	set_process(visible) 

func _on_item_list_item_selected(index: int) -> void:
	var mesh_name = mesh_picker.get_item_text(index)
	main.player_mesh = main.car_meshes[mesh_name]
	car.set_mesh(main.player_mesh)

func _on_color_picker_color_changed(color: Color) -> void:
	main.player_color = color
	car.set_body_color(main.player_color)
