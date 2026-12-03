extends CharacterBody3D
class_name Car

@export var do_tilt := true
@export var do_suspension := false
var old_y_v := 0.0
var color := Color.RED

var drift_input := false
var hop_input := false
var steer_input := 0.0
var gas_input := 0.0
var item_input := false

var gas_power := 0.5
var max_speed := 30.0
var speed := 0.0
var boosted_speed := 0.0

var boosting := false
var total_boost := 0.0
var boosts := [0,0,0,0]
var boost_data := {
	#[str, dec, dur]
	0: [10.0, 10.0, 0.2],
	1: [10.0, 5.0, 1.0],
	2: [20.0, 10.0, 1.0],
	3: [30.0, 20.0, 2.0]}

var steer := 0.0
var max_steer := 0.3
var direction := 0.0

var max_drift := 0.1
var drifting := false
var drift_dir := 0.0
var tricking := false

const fric_decel := 0.2
var air_decel := 0.15
const drift_decel := 0.4
const off_decel := 0.4
const oob_decel := 0.5

const tractions := {
	"boosting": 60.0,
	"normal": 40.0,
	"drifting": 20.0,
	"slipping": 10.0}
var traction := tractions["normal"]

var y_vel := 0.0
var old_y_pos := 0.0
var launch_y_vel := 0.0
var on_floor := true
var launched := false

var vel_2d := Vector2.ZERO
var real_vel_2d := Vector2.ZERO
var dir_diff := 0.0
var floor_rot := Vector2.ZERO

@onready var drift_particles := $"Drift Particles".get_children()
@onready var boost_particles := $"Boost Particles".get_children()
@onready var trick_particles := $TrickParticles
@onready var inv_particles := $InvParticles
@onready var beer_particles := $BeerParticles

@onready var wheels :=  $Skin/Wheels.get_children()
@onready var front_wheels := [wheels[0], wheels[1]]
@onready var back_wheels := [wheels[2], wheels[3]]
@onready var skin := $Skin
@onready var body := $Skin/Body

@onready var boost_col := false
@onready var boost_ray := $BoostRay

@onready var tr_air := $TrickRayA
@onready var tr_ground := $TrickRayG

@onready var wheel_ray_f = $WheelRayF
@onready var wheel_ray_b = $WheelRayB

@onready var offroad_ray = $OffroadRay
@onready var jump_rayL := $JumpRayL
@onready var jump_rayR := $JumpRayR
@onready var ground_ray := $GroundedRay
@onready var oob_ray := $OOBRay
@onready var oob_timer := $OOBRay/OOBTimer

@onready var headlights := $Headlights
var light_toggle := false
@onready var headlight := 0.0:
	set(value):
		var mat = $Skin/Body/Car.get_surface_override_material(2)
		if mat:
			mat.emission_energy_multiplier = value
		headlights.visible = bool(ceilf(value))
		for light in headlights.get_children():
			light.light_energy = 10.0 * value
		
		headlight = value
@onready var brakelight := 0.0:
	set(value):
		var mat = $Skin/Body/Car.get_surface_override_material(4)
		if mat:
			mat.emission_energy_multiplier = value
		brakelight = value

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var cam_control
@onready var mesh: Mesh = main.car_meshes["Basic"]

var is_ai := false
var pushing = []
var placement := 0
var in_oob := false
var oob := false
var respawning := false:
	set(value):
		respawning = value
var last_safe_or := []
var current_checkpoint := -1
var next_checkpoint := 0
var lap := 1
var last_check := 0
var hit := false
var has_screen := false
var screen
var port
var trick_particles_onsc
var inv := false
var slip := false

var respawn_time := 1.0
var hit_dur := 1.0
var trick_str := 10.0

var phone_active := false
var dialing := false

var items := []
var max_items := 2
var item_active := false
var uses := []
var item_timers := {}
var money := 0
var finished := false
signal finish
signal item_spawned
signal car_respawning
@warning_ignore("unused_signal")
signal shot_success

var upgrades := {
	"speed": 1.0,
	"turn": 1.0,
	"air_speed": 1.0,
	"max_items": 2,
	"recovery": 1.0,
	"respawn": 1.0,
	"trick": 1.0,
	}

func _ready() -> void:
	set_physics_process(false)
	dupe_overrides()

func apply_upgrades() -> void:
	print(upgrades)
	max_speed *= upgrades["speed"]
	max_steer *= upgrades["turn"]
	max_drift *= upgrades["turn"]
	air_decel /= upgrades["air_speed"]
	max_items = upgrades["max_items"]
	hit_dur /= upgrades["recovery"]
	respawn_time /= upgrades["respawn"]
	trick_str *= upgrades["trick"]

func dupe_overrides(index := -1) -> void:
	if index != -1:
		var mat
		mat = $Skin/Body/Car.get_surface_override_material(index)
		if mat:
			$Skin/Body/Car.set_surface_override_material(index, mat.duplicate_deep())
		return
	
	for i in range(0,5):
		var mat
		mat = $Skin/Body/Car.get_surface_override_material(i)
		if mat:
			$Skin/Body/Car.set_surface_override_material(i, mat.duplicate_deep())

func set_body_color(new_color: Color) -> void:
	var mat = $Skin/Body/Car.get_surface_override_material(0)
	mat.albedo_color = new_color
	color = new_color

func set_mesh(new_mesh: Mesh) -> void:
	mesh = new_mesh
	$Skin/Body/Car.mesh = mesh

func do_gravity(delta) -> void:
	launched = not is_on_floor() and on_floor
	on_floor = is_on_floor()
	
	if launched:
		velocity.y += launch_y_vel
	
	if on_floor:
		launch_y_vel = position.y - old_y_pos
	else:
		velocity.y += get_gravity().y * delta

func do_hop() -> void:
	if hop_input and (tr_ground.is_colliding() or is_on_floor()):
		velocity.y += 2.5 + 1.5 * float(jump_rayL.is_colliding() or jump_rayR.is_colliding())
		if not tr_air.is_colliding():
			do_trick()

func do_trick() -> void:
	add_boost(1, 1.0, trick_str)
	tricking = true
	trick_particles.restart()
	if has_screen:
		trick_particles_onsc.restart()
	await get_tree().create_timer(trick_particles.lifetime - 0.05).timeout
	tricking = false

func set_lights() -> void:
	var delta = get_process_delta_time()
	headlight = move_toward(headlight, float(light_toggle), 10.0 * delta)
	brakelight = move_toward(brakelight, float(drift_input or gas_input < 0.0), 2.0 * delta)

func set_traction() -> void:
	if hit:
		traction = tractions["slipping"]
	elif drifting or slip:
		traction = tractions["drifting"]
	elif boosting:
		traction = tractions["boosting"]
	else:
		traction = tractions["normal"]

func set_boosts() -> void:
	var delta = get_process_delta_time()
	var boost_sum := 0.0
	boosting = false
	
	for boost in boosts:
		if boost is int:
			continue
		
		var is_timed = boost.has("timer")
		
		if boost["speed"] <= 0.0:
			boosts[boost["level"]] = 0
			continue
		
		boost_sum += boost["speed"]
		
		if is_timed:
			if boost["timer"].time_left == 0.0:
				boost["speed"] -= boost["decel"] * delta
		else:
			boost["speed"] -= boost["decel"] * delta
		
		if boost["speed"] >= boost_data[boost["level"]][0]:
			boosting = true
	
	total_boost = move_toward(total_boost, boost_sum, 50.0 * delta)

func add_boost(level := 0, dur: float = boost_data[level][2],\
	strength: float = boost_data[level][0], \
	dec: float = boost_data[level][1]) -> void:
	if boosts[level] is Dictionary and boosts[level].find_key("timer"):
		boosts[level]["timer"].queue_free()
	
	boosts[level] = {
		"level": level,
		"speed": strength,
		"decel": dec}
	
	var timer
	if dur > 0.0:
		timer = get_tree().create_timer(dur)
		boosts[level]["timer"] = timer

func set_movement(delta) -> void:
	var new_steer
	if drifting and is_on_floor():
		new_steer = steer_input * max_drift + drift_dir * (max_steer - max_drift / 2)
	else:
		new_steer = steer_input * max_steer
	
	if not hit:
		steer = move_toward(steer, new_steer, 1.2 * delta)
	
	drifting = drift_input and absf(steer) >= 0.02
	if drifting:
		drift_dir = sign(steer)
	else:
		drift_dir = 0.0
	
	if boost_ray.is_colliding() and not boost_col:
		add_boost(1, 1.0)
	boost_col = boost_ray.is_colliding()
	
	var decel := drift_decel if drifting else fric_decel
	if is_on_floor():
		if not hit:
			speed += gas_power * gas_input
		
		if in_oob:
			decel += oob_decel
		elif offroad_ray.is_colliding() and speed >= 20 and not boosting:
			decel += off_decel
		
	else:
		decel = air_decel
	
	speed = clampf(speed, -max_speed, max_speed)
	speed = move_toward(speed, 0, decel)
	
	boosted_speed = speed + total_boost
	
	if boosted_speed != 0:
		direction -= boosted_speed * steer * delta / (TAU)
		direction = angle_lock(direction)
		
		vel_2d.x = boosted_speed * sin(direction)
		vel_2d.y = boosted_speed * cos(direction)
	
	real_vel_2d = real_vel_2d.move_toward(vel_2d, sqrt(absf(boosted_speed) + 1.0) * traction * delta / 5.0)
	dir_diff = angle_lock(vel_2d.angle() - real_vel_2d.angle(), PI) if absf(boosted_speed) > 15.0 else 0.0
	
	velocity.x = real_vel_2d.x
	velocity.z = -real_vel_2d.y

func set_particles() -> void:
	for emitter in drift_particles:
		emitter.emitting = absf(dir_diff) > 0.25 and is_on_floor() and not respawning
	
	for emitter in boost_particles:
		emitter.emitting = boosting
	
	trick_particles.emitting = tricking
	if has_screen:
		trick_particles_onsc.emitting = tricking
	
	inv_particles.emitting = inv

func set_car_visuals(delta) -> void:
	rotation.y = -direction
	var velocity_p = Vector2(absf(speed), velocity.y)
	var angle = velocity_p.angle()
	if do_tilt:
		if speed < 5.0:
			angle *= speed / 5.0
		skin.rotation.x = move_toward(skin.rotation.x, angle/4.0, 4.0 * delta)
		skin.rotation.z = move_toward(skin.rotation.z, dir_diff/4.0, delta)
	
	if do_suspension:
		var m = 0.6
		var new_y = (wheel_ray_f.get_collision_point() - wheel_ray_f.global_position).y
		new_y = clampf(new_y, -m, 0.0)
		for wheel in front_wheels:
			wheel.position.y = move_toward(wheel.position.y, new_y + 0.85, 1.0 * delta)
		
		new_y = (wheel_ray_b.get_collision_point() - wheel_ray_b.global_position).y
		new_y = clampf(new_y, -m, 0.0)
		for wheel in back_wheels:
			wheel.position.y = move_toward(wheel.position.y, new_y + 0.85, 1.0 * delta)
	
	var new_rot
	var rot_2d := Vector2(rotation.x, rotation.z)
	if is_on_floor():
		var floor_norm := get_floor_normal()
		floor_rot.x = -floor_norm.x * sin(direction) + floor_norm.z * cos(direction)
		floor_rot.y = -floor_norm.z * sin(direction) - floor_norm.x * cos(direction)
		new_rot = rot_2d.move_toward(floor_rot, 0.5 * (rot_2d.distance_to(floor_rot) + 1.0) * delta)
	else:
		new_rot = rot_2d.move_toward(Vector2(angle, 0.0), 0.5 * delta)
	rotation.x = new_rot.x
	rotation.z = new_rot.y
	jump_rayL.rotation.x = -new_rot.x
	jump_rayR.rotation.x = -new_rot.x
	
	for wheel in wheels:
		wheel.rotation.x = angle_lock(wheel.rotation.x + speed / (TAU * 1.6), PI)
	
	for wheel in front_wheels:
		wheel.rotation.y = steer * cos(rotation.x)
		wheel.rotation.z = steer * sin(rotation.x)

func set_cam_rot(delta) -> void:
	var rot = -steer / 8.0 - dir_diff / 2.0
	rot = clampf(rot, -0.6, 0.6)
	cam_control.y_rot = move_toward(cam_control.y_rot, rot, 0.5 * delta)
	cam_control.rotation.x = rotate_toward(cam_control.rotation.x, rotation.x - 0.314, 0.05 * delta)

func angle_lock(angle: float, max_v := TAU) -> float:
	if max_v == TAU:
		angle -= TAU * floor(angle / TAU)
	elif max_v == PI:
		angle -= TAU * floor((angle + PI)/ TAU)
	elif max_v == 0.0:
		angle -= PI * floor(angle/ PI)
	return angle

func check_oob() -> void:
	if not (ground_ray.is_colliding() or tr_ground.is_colliding()) and oob_ray.is_colliding():
		in_oob = true
		if oob_timer.is_stopped() and is_on_floor() and not oob:
			oob_timer.start()
	else:
		in_oob = false
		oob_timer.stop()
	
	if position.y <= -10.0:
		oob = true
		respawn()

func respawn() -> void:
	emit_signal("car_respawning")
	var tween = create_tween()
	var up = Vector3.UP * 3.0
	print("respawning: ", name)
	oob_timer.wait_time = 20.0
	in_oob = false
	speed = 0.0
	respawning = true
	velocity = Vector3.ZERO
	speed = 0.0
	print("respawning, target: ", last_safe_or, " ", oob)
	tween.set_parallel()
	tween.tween_property(self, "position", last_safe_or[0] + up, respawn_time).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "direction", last_safe_or[1], respawn_time).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	oob_timer.wait_time = 1.0
	speed = 20.0
	velocity = Vector3.ZERO
	vel_2d = Vector2.ZERO
	real_vel_2d = Vector2.ZERO
	oob_timer.stop()
	respawning = false
	in_oob = false
	oob = false

func set_respawn(pos := position, dir := direction, override := false) -> void:
	if (is_on_floor() and not offroad_ray.is_colliding()) or override:
		last_safe_or = [pos, dir]

func on_main_set_up() -> void:
	print("set up: ", name)
	set_respawn(position, direction, true)
	connect("finish", main.on_car_finish)
	apply_upgrades()

func _on_area_3d_body_entered(car: CharacterBody3D) -> void:
	if car == self:
		return
	
	if main.racing:
		if inv:
			car.get_hit()
		if not car.inv:
			pushing.append(car)

func _on_area_3d_body_exited(car: CharacterBody3D) -> void:
	pushing.erase(car)

func push_from(pos: Vector3):
	var mod = Vector3.FORWARD.rotated(Vector3.UP, direction) * 2.0
	var positions := [pos - mod, pos, pos + mod]
	var locs := []
	
	for item in positions:
		locs.append([position.distance_to(item), item])
	
	locs.sort()
	var new_loc = locs[0]
	var delta = get_process_delta_time()
	
	var strength = 20.0 * (8.0 - new_loc[0])
	var dir = position.direction_to(new_loc[1])
	var m: float = 50.0 * delta
	real_vel_2d.x -= clampf(dir.x * strength * delta, -m, m)
	#velocity.y += dir.y * strength * delta
	real_vel_2d.y += clampf(dir.z * strength * delta, -m, m)

func do_pushes() -> void:
	for car in pushing:
		if car.respawning:
			pushing.erase(car)
			continue
		car.push_from(position)

func advance() -> void:
	if current_checkpoint != -1 and next_checkpoint == 0:
		if lap == main.track.laps and not finished:
			finished = true
			emit_signal("finish", self)
			return
		lap += 1
	current_checkpoint = next_checkpoint
	var checkpoint = main.track.checkpoints[current_checkpoint]
	set_respawn(checkpoint.position, -checkpoint.rotation.y, true)
	next_checkpoint += 1
	if next_checkpoint >= len(main.track.checkpoints):
		next_checkpoint = 0

func get_placement_position() -> Array:
	var pos = [lap + int(finished), current_checkpoint]
	for entry in distance_to_next_checkpoint():
		pos.append(entry)
	pos.append(self)
	return pos

func distance_to_next_checkpoint() -> Array:
	var checks = main.track.checks[next_checkpoint]
	var dis := []

	for i in range(len(checks)):
		dis.append([-snappedf(position.distance_to(checks[i]), 2.0), i])

	dis.sort()
	var pos = dis[-1]
	last_check = pos[-1]
	return pos

func use_item(item_name: String) -> void:
	var dur: float = main.item_data[item_name]["time"]
	if dur > 0.0:
		if not item_name in item_timers.keys():
			var timer = Timer.new()
			item_timers[item_name] = timer
			add_child(timer)
			timer.start(dur)
			await timer.timeout
			timer.queue_free()
			items.remove_at(0)
			uses.remove_at(0)
			item_timers.erase(item_name)
	
	if item_name == "Chips":
		var dir
		if is_ai:
			dir = direction
		else:
			dir = -cam_control.rotation.y
		
		var pos_mod = 2.0 * Vector3.FORWARD.rotated(Vector3.UP, -dir)
		if gas_input < 0.5:
			pos_mod = -pos_mod
			dir += PI
		if gas_input >= 0.5 or uses[0] != 3:
			spawn_item("ChipThrown", position + pos_mod, dir, speed)
		else:
			spawn_item("ChipTower", position + pos_mod, dir, speed)
			uses[0] = 1
		return
	
	elif item_name == "Stoplight":
		var i := 0
		for racer in main.racers:
			var item = main.item_scenes["Stoplight"].instantiate()
			item.following = racer
			item.user = self
			item.index = i
			main.items.add_child(item)
			item.start()
			i += 1
	
	elif item_name == "Virus":
		for racer in main.racers:
			if racer == self or racer.finished:
				continue
			
			if racer.is_ai:
				racer.virused = true
				continue
			
			var item = main.item_scenes["Virus"].instantiate()
			item.racer = racer
			racer.screen.add_child(item)
			item.screen_size = racer.screen.size
			item.pop_up(randi_range(3, 5))
	
	elif main.item_data[item_name]["spawns"]:
		var dir
		if is_ai:
			dir = direction
		else:
			dir = -cam_control.rotation.y
		
		var pos_mod = 2.0 * Vector3.FORWARD.rotated(Vector3.UP, -dir)
		if gas_input < 0.5:
			pos_mod = -pos_mod
			dir += PI
		spawn_item(item_name, position + pos_mod, dir, speed)
		return
	
	elif item_name == "Beer" or item_name == "Pack" or item_name == "Keg":
		if item_name != "Keg":
			beer_particles.emitting = true
		add_boost(2)
		item_active = true
		await get_tree().create_timer(boost_data[2][2]).timeout
		item_active = false
	
	elif item_name == "Phone":
		item_active = true
		dialing = true
		await get_tree().create_timer(1.0).timeout
		dialing = false
		add_boost(3, 8.0, 5.0, 10.0)
		inv = true
		slip = true
		phone_active = true
		await get_tree().create_timer(8.0).timeout
		phone_active = false
		item_active = false
		inv = false
		slip = false
	
	elif item_name == "Slots":
		item_active = true
		await get_tree().create_timer(0.5).timeout
		item_active = false
		money += randi_range(1, 3)

func spawn_item(item_name: String, pos: Vector3, dir: float, sp: float) -> void:
	print("spawn ", item_name)
	var item = main.item_scenes[item_name].instantiate()
	item.user = self
	item.position = pos
	item.direction = dir
	item.init_speed = sp
	main.items.add_child(item)
	emit_signal("item_spawned", item)

func handle_items() -> void:
	if item_input and len(items) > 0:
		var item = items[0]
		use_item(item)
		if item in item_timers.keys():
			return
		
		if uses[0] > 1:
			uses[0] -= 1
		else:
			items.remove_at(0)
			uses.remove_at(0)

func get_hit() -> void:
	if inv or hit:
		return
	
	hit = true
	var tween = create_tween()
	tween.parallel()
	tween.tween_property(self, "direction", direction + 1.0 * TAU, hit_dur).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "speed", 0, hit_dur).set_ease(Tween.EASE_OUT)
	await tween.finished
	hit = false

func _on_oob_timer_timeout() -> void:
	if not ground_ray.is_colliding():
		oob = true
		respawn()

func add_item(item: String) -> void:
	if len(items) < max_items and not finished:
		items.append(item)
		var use: int = main.item_data[item].duplicate(true)["uses"]
		uses.append(use)

func get_item() -> void:
	var list: Array = main.item_data.keys().duplicate(true)
	for item in items:
		list.erase(item)
	if not main.race_timer.is_stopped() and "Stoplight" in list:
		list.erase("Stoplight")
	
	if len(list) <= 0:
		list = main.item_data.keys().duplicate(true)
	
	var probs = main.item_probs[placement].duplicate(true)
	var i := 0
	var last := ""
	var max_p := 0.0
	for item in list:
		if i == 0:
			last = item
			i += 1
			continue
		probs[item] += probs[last]
		if i == len(list) - 1:
			max_p = probs[item]
		last = item
		i += 1
	
	var rand := randf_range(0.0, max_p)
	for item in list:
		if rand <= probs[item]:
			add_item(item)
			return
