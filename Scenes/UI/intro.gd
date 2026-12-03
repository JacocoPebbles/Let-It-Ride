extends Control

@onready var main: Node3D = get_tree().get_first_node_in_group("Main")
@onready var car := $SubViewportContainer/SubViewport/Node3D/Car
@onready var container := $SubViewportContainer
@onready var screen := $SubViewportContainer/SubViewport
@onready var display_mesh := $SubViewportContainer/SubViewport/Node3D/TV/DisplayMesh
@onready var arm := $SubViewportContainer/SubViewport/Node3D/SpringArm3D

func _ready() -> void:
	var display := main.get_node("Tabs/TitleScreen/SubViewportContainer/SubViewport") 
	display_mesh.mesh.material.albedo_texture.viewport_path = display.get_path()
	arm.spring_length = 1.0
	car.max_speed = 60.0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("start"):
		queue_free()
	var dis: float = arm.spring_length
	arm.spring_length = move_toward(dis, 4.0, (dis - 0.5)**1.5 * delta * 0.75)
	
	car.gas_input = 1.0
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
	set_screen_cutoff()


func set_screen_cutoff() -> void:
	var cut: float = (-car.position.z - 16.0) / 8.0
	if cut < -0.01:
		container.anchor_left = 0.0
	cut = clampf(cut, 0.0, 1.0)
	container.anchor_left = cut
	if cut >= 1.0:
		queue_free()
