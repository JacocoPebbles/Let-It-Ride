extends Car

@onready var agent : NavigationAgent3D = $NavigationAgent3D
@onready var agent_rid = agent.get_rid()
@onready var path_index = 0:
	set(value):
		if path_index >= len(paths) - 1:
			path_index = 0 
		else:
			path_index += 1
@onready var track
@onready var paths := []
@onready var shoot_ray = $ShootRay

var respawns := 0
var hue := 0.0
var ID := 0
var rng = RandomNumberGenerator
var target: Vector3
var next: Vector3
var angle_to_next := 0.0
var skill := 0.0
var slowing := false
var swerve := 0.0
var debug := false:
	set(value):
		debug = value
		agent.debug_enabled = value
var shortcut := false
var taking_shortcut := false
var base_d_distance := 0.0
var attacking := false
var defending := false
var virused := false:
	set(value):
		virused = value
		if value:
			await get_tree().create_timer(1.0 + randf() * 2.0 - skill * 1.5).timeout
			virused = false

func _ready() -> void:
	super()
	is_ai = true
	boost_data[0][2] = 0.5 

func _physics_process(delta: float) -> void:
	get_next_pos()
	set_lights()
	set_traction()
	set_particles()
	if not respawning:
		unstuck()
		check_oob()
		do_gravity(delta)
		get_inputs()
		check_items()
		handle_items()
		do_hop()
		set_boosts()
		set_movement(delta)
		do_pushes()
		move_and_slide()
	set_car_visuals(delta)
	old_y_pos = position.y

func get_inputs() -> void:
	var delta = get_process_delta_time()
	var angle = -angle_lock(angle_to_next - direction, PI)
	var dis = position.distance_to(next)
	
	var steer_in
	steer_in = sign(angle) if absf(angle) > 0.1 else 0.0
	
	if virused:
		swerve = randf() * 4.0 - 2.0
	else:
		swerve = 0
	
	if absf(swerve) >= 0.2:
		steer_input += swerve
		steer_input = clampf(steer_input, -1.0, 1.0)
	
	steer_input = move_toward(steer_input, steer_in, 10.0 * delta * (1.0 + float(in_oob)))
	
	slowing = slowing or boosted_speed >= max_speed and absf(angle_to_next) > 0.8
	if slowing:
		gas_input = -1.0
	else:
		gas_input = 1.0 if dis >= 2.0 else 0.0
	slowing = false
	
	var flag = drift_input
	drift_input = sign(steer) == sign(angle_to_next) and ((speed > 25.0  or drift_input) and abs(angle) >= 0.35)
	
	jump_rayL.target_position.z = -sqrt(boosted_speed) * 2.0
	jump_rayR.target_position.z = -sqrt(boosted_speed) * 2.0
	
	var can_trick: bool = (tr_ground.is_colliding() or is_on_floor()) and not tr_air.is_colliding()
	var off_hop: bool = not drift_input and offroad_ray.is_colliding() and not ground_ray.is_colliding()
	var jump: bool = in_oob and (jump_rayL.is_colliding() or jump_rayR.is_colliding())
	hop_input = ((not flag and drift_input) or can_trick or jump or (off_hop and speed > 25.0)) and is_on_floor()
	
	if len(items) > 0:
		var in_shortcut: bool = not (ground_ray.is_colliding() or tr_ground.is_colliding()) and oob_ray.is_colliding() \
			and taking_shortcut
		var speed_up: bool = shortcut and speed <= 20.0 and not slowing and uses[0] > 1
		if (in_shortcut or speed_up) and not item_active:
			item_input = true
	
		elif attacking and (shoot_ray.is_colliding() or (placement > 4 and len(items) > 1)):
			item_input = true
	
		elif items[0] in item_timers.keys() and not item_active:
			item_input = true
		
		elif defending:
			item_input = true
	
	agent.max_speed = max_speed + boosted_speed

func set_target() -> void:
	var path = paths[path_index]
	
	if shortcut and "BS" in path.name:
		while "BS" in path.name:
			path_index += 1
			path = paths[path_index]
		taking_shortcut = true
		target = find_next_link()
		agent.path_desired_distance = 20.0
	else:
		taking_shortcut = false
		var spots = path.get_children()
		target = random_between(spots[0].global_position, spots[1].global_position)
		agent.path_desired_distance = base_d_distance
	
	agent.target_position = target

func get_next_pos() -> void:
	agent.set_navigation_layer_value(2, taking_shortcut)
	agent.set_avoidance_mask_value(2, not taking_shortcut)
	agent.velocity = velocity
	agent.set_navigation_map(track.map_rid)
	agent.target_position = target
	agent.get_current_navigation_path()
	next = agent.get_next_path_position()
	angle_to_next = get_direction(position, next)

func get_direction(from: Vector3, to: Vector3) -> float:
	var from_2d = Vector2(from.x, from.z)
	var to_2d = Vector2(to.x, to.z)
	var angle = (to_2d - from_2d).angle() + PI/2
	return angle

func _on_agent_navigation_finished() -> void:
	if respawns > 0:
		respawns -= 1
	path_index += 1
	set_target()

func random_vector(off: float, flat: bool) -> Vector3:
	var distance = randf_range(-off, off)
	var vec := Vector3(distance, 0, 0)
	vec = vec.rotated(Vector3.UP, randf_range(-TAU, TAU))
	if not flat:
		vec = vec.rotated(Vector3.RIGHT, randf_range(-PI, PI))
	return vec

func random_between(pos_1: Vector3, pos_2: Vector3) -> Vector3:
	var diff = pos_2 - pos_1
	var dy_dx = diff.y / diff.x
	var dz_dx = diff.z / diff.x
	var vec = Vector3.ZERO
	
	vec.x = randf_range(diff.x * (0.1 * skill), diff.x) / (1.0 + 1.0 * skill) - skill * 5.0 * float(track.has_offroad)
	vec.y = vec.x * dy_dx
	vec.z = vec.x * dz_dx
	
	return pos_1 + vec

func start():
	set_target()
	set_physics_process(true)

func _on_safe_velocity_computed(safe_velocity: Vector3) -> void:
	if respawning:
		return
	
	var safe_vel_2d = Vector2(safe_velocity.x, -safe_velocity.z)
	var safe_speed_diff = safe_vel_2d.length() - speed
	var safe_direction_diff = real_vel_2d.angle_to(safe_vel_2d)
	
	slowing = safe_speed_diff < -10.0
	
	if absf(safe_direction_diff) > 0.0 and absf(safe_direction_diff) < 1.5:
		swerve = clampf(safe_direction_diff / 2.0, -1.0, 1.0)
	else:
		swerve = 0.0

func on_main_set_up() -> void:
	track = main.track
	agent.set_navigation_map(track.map_rid)
	paths = track.get_node("Paths").get_children()
	
	if not name in main.racer_data.keys():
		hue = main.car_hues.pick_random()
		mesh = main.car_meshes.values().pick_random()
		main.car_hues.erase(hue)
	else:
		hue = color.h
	if agent.debug_enabled:
		agent.debug_path_custom_color = Color.from_hsv(hue, 1.0, 1.0)
	set_body_color(Color.from_hsv(hue, 1.0, 1.0))
	set_mesh(mesh)
	
	base_d_distance = 5.0 + 40.0 * float(track.has_offroad) + 5.0 * skill
	super()

func check_items() -> void:
	if len(items) <= 0:
		return
	
	if items[0] == "Beer" or items[0] == "Pack" or items[0] == "Keg":
		shortcut = true
	elif items[0] == "Card" or items[0] == "Chips" or items[0] == "Chips" or items[0] == "Dice":
		attacking = true
	elif items[0] == "Phone" or items[0] == "Slots" or items[0] == "Stoplight" or items[0] == "Virus":
		defending = true

func handle_items() -> void:
	super()
	item_input = false

func use_item(item_name: String) -> void:
	super(item_name)
	shortcut = false
	attacking = false
	defending = false
	item_input = false

func find_next_link() -> Vector3:
	var l := []
	for link in track.links.get_children():
		var pos = link.global_position + link.start_position
		if abs(angle_lock(get_direction(position, pos) - direction, PI)) < 2.4:
			l.append([position.distance_to(pos), link])
	l.sort()
	return l[0][1].global_position + l[0][1].end_position

func respawn() -> void:
	super()
	respawns += 1
	set_new_target()

func set_new_target() -> void:
	if len(track.ai_recover) != 0:
		path_index = track.ai_recover[current_checkpoint]
		respawns = 0
		taking_shortcut = false
		shortcut = false
		return
	
	var l := []
	var i = 0
	for path in paths:
		if i < path_index - 3 or i > path_index:
			continue
		
		var spots: Array = path.get_children()
		var pos: Vector3 = (spots[0].global_position + spots[1].global_position) / 2.0
		if abs(angle_lock(get_direction(position, pos) - direction, PI)) < 1.4:
			l.append([position.distance_to(pos), i])
		i += 1
	l.sort()
	if len(l) > 0:
		path_index = l[0][1]
	set_target()

func unstuck() -> void:
	if get_position_delta().length() < 0.01:
		if $Unstuck.is_stopped():
			$Unstuck.start()
	else:
		$Unstuck.stop()

func _on_unstuck_timeout() -> void:
	respawn()
