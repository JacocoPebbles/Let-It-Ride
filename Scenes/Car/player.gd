extends Car

@onready var boost_sound := $Sound/BoostSound
var bs_vol := 0.0

@onready var rev_sound := $Sound/RevSound
var rev := 0.0
var rev_vol := 0.0

@onready var skrt_sound := $Sound/SkrtSound
var skrt := 0.0

@onready var dial_sound := $Sound/DialSound
@onready var phone_sound := $Sound/PhoneSound
var talking := false

func _ready() -> void:
	super()

func _physics_process(delta: float) -> void:
	check_oob()
	set_lights()
	set_traction()
	set_particles()
	#handle_sound()
	if not respawning:
		do_gravity(delta)
		get_inputs()
		do_hop()
		set_boosts()
		set_movement(delta)
		do_pushes()
		move_and_slide()
		handle_items()
	
	set_car_visuals(delta)
	set_cam_rot(delta)
	old_y_pos = position.y

func get_inputs() -> void:
	drift_input = Input.is_action_pressed("brake")
	gas_input = Input.get_axis("reverse", "gas")
	steer_input = Input.get_axis("steer_right", "steer_left")
	hop_input = Input.is_action_just_pressed("brake")
	item_input = Input.is_action_just_pressed("use_item")
	if steer_input == 0.0:
		steer_input = -Input.get_joy_axis(0, JOY_AXIS_LEFT_X)

func on_main_set_up() -> void:
	cam_control = main.player_screen.get_node("Screen/CameraController")
	color = main.player_color
	mesh = main.player_mesh
	var hue = color.h
	main.car_hues.erase(snappedf(hue, 1.0 / main.num_racers))
	set_body_color(color)
	set_mesh(mesh)
	super()

func start():
	set_physics_process(true)

func handle_sound() -> void:
	var delta = get_physics_process_delta_time()
	var val := 0.0
	
	if finished:
		return
	
	if hit or respawning:
		val = 0.0
	else:
		val = 3.0 * absf(speed)/max_speed
	
	rev = move_toward(rev, val, 4.0 * delta)
	val = float(rev >= 2.5)
	rev_vol = move_toward(rev_vol, val, 0.5 * delta)
	
	if rev > 0.0 and speed > 5.0:
		rev_sound.play(rev + randf_range(-0.02, 0.02))
	else:
		rev_sound.stop()
	rev_sound.volume_db = (-30.0 - speed/8.0) * (rev_vol/4.0 + 1.0)
	rev_sound.volume_db += randf_range(-0.5, 0.5)
	
	if drift_particles[0].emitting:
		skrt_sound.play(4.5 - absf(dir_diff) * 1.5)
	else:
		skrt_sound.stop()
	
	if boosting:
		bs_vol = move_toward(bs_vol, 1.0, 5.0 * delta)
	else:
		bs_vol = move_toward(bs_vol, 0.0, delta)
	if bs_vol != 0.0:
		boost_sound.volume_db = -60.0 + 45.0 * bs_vol
		if not boost_sound.playing:
			boost_sound.play()
	else:
		boost_sound.stop()
	
	if phone_active and not talking:
		talking = true
		await get_tree().create_timer(0.2).timeout
		phone_sound.play(randi_range(0, 8) * 2.0)
		await get_tree().create_timer(1.79).timeout
		phone_sound.stop()
		talking = false
		
	if dialing and not dial_sound.playing:
		dial_sound.play()
