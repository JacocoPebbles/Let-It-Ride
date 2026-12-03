extends Node3D

@onready var main: Node3D = get_tree().get_first_node_in_group("Main")
@onready var car := $Car
@onready var display_mesh := $TV/DisplayMesh
@onready var cam := $Camera3D
@onready var cam_start = cam.position
var cam_following := false


func _ready() -> void:
	display_mesh.mesh.material.albedo_texture.viewport_path = get_viewport().get_path()
	car.max_speed = 30.0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("start"):
		cam_following = not cam_following
	if cam_following:
		cam.position = $LowPolyPerson.position
		cam.position += Vector3.RIGHT * 2.0
		cam.position.y += 1.2
	else:
		cam.position = cam_start
		cam.rotation.y = PI/2.0
	
	car.gas_input = Input.get_axis("reverse", "gas")
	car.do_gravity(delta)
	car.set_movement(delta)
	car.set_car_visuals(delta)
	car.move_and_slide()
	
	for i in car.get_slide_collision_count():
		var collision = car.get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is RigidBody3D:
			var direction = -collision.get_normal()
			direction = direction.normalized()
			var collision_point = collision.get_position() - collider.global_position
			collider.apply_impulse(direction * car.speed * 100.0, collision_point)
