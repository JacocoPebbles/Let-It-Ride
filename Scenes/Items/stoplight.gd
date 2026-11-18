extends Node3D

@onready var index: int:
	set(value):
		if index:
			$Light.set_layer_mask_value(index + 3, false)
		index = value
		$Light.set_layer_mask_value(index + 3, true)
@onready var main: Node3D = get_tree().get_first_node_in_group("Main")
var following: Car
var user: Car
var y_start := 20.0
var ys := [-0.75, 0.75]
var y_pos := 0.0
var target_y := 0.0
var y_in := 0
var mod_speed := 1.0
@onready var count: int:
	set(value):
		count = value
		set_light_state(value)

func start() -> void:
	count = 3
	rotation.y = -following.direction
	position = following.position
	y_pos = y_start
	position.y += y_pos
	target_y = ys[y_in]
	mod_speed = 1.0
	await get_tree().create_timer(2.0).timeout
	count -= 1
	await get_tree().create_timer(1.0).timeout
	count -= 1
	await get_tree().create_timer(1.1).timeout
	count -= 1
	mod_speed = 0.0
	if following.inv or following == user:
		await get_tree().create_timer(1.0).timeout
		leave()
		return
	
	following.real_vel_2d = Vector2.ZERO
	following.vel_2d = Vector2.ZERO
	following.speed = 0.0
	var tween = create_tween()
	tween.tween_property(following, "speed", 0.0, 0.5)
	await get_tree().create_timer(1.0).timeout
	leave()

func leave() -> void:
	mod_speed = 1.0
	target_y = y_start
	await get_tree().create_timer(1.2).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	if y_pos == target_y:
		y_in = (y_in + 1)%2
		target_y = ys[y_in]
	
	var s = 1.0 * delta * (abs(y_pos - target_y)**1.5 + 2.0) * mod_speed
	y_pos = move_toward(y_pos, target_y, s)
	s = (absf(following.boosted_speed) + 10.0) * delta
	position.y = move_toward(position.y, following.position.y + y_pos, s)
	position.x = move_toward(position.x, following.position.x, s)
	position.z = move_toward(position.z, following.position.z, s)
	rotation.y = rotate_toward(rotation.y, -following.direction, 1.0 * delta)
	
	if following.finished:
		hide()

func set_light_state(state: int) -> void:
	#2+ -> green, 1 -> yellow, 0 -> red
	set_mat_emission(1, float(state >= 2))
	set_mat_emission(2, float(state == 1))
	set_mat_emission(3, float(state == 0))

func set_mat_emission(mat_index: int, value := 0.0) -> void:
	var mat = $Light.get_surface_override_material(mat_index).duplicate()
	mat.emission_energy_multiplier = value
	$Light.set_surface_override_material(mat_index, mat)
	
