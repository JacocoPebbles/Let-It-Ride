extends Node3D

signal set_up
signal start
signal finish
var racing := false
var is_set := false
var playing := false

var player_scene = preload("res://Scenes/Car/player.tscn")
var screen_scene = preload("res://Scenes/UI/screen.tscn")
var ai_scene = preload("res://Scenes/Car/car_ai.tscn")
var player
var player_screen
var ai = []
var ai_screens = []

var racers = []
var racer_names = []
var num_racers := 8
var car_hues := range(0, num_racers).map(func(num): return float(num)/num_racers)
var player_color := Color.RED
var car_meshes := {
	"Basic": preload("res://Graphics/Car/CarMeshBasic.tres"),
	"Sleek": preload("res://Graphics/Car/CarMeshSleek.tres"),
	"Truck": preload("res://Graphics/Car/CarMeshTruck.tres"),
	}
var player_mesh: Mesh = car_meshes["Basic"]

var base_font := 84.0
var num_players := 1
var num_ai := num_racers - num_players
var num_screens := 1 #floori(sqrt(num_racers))**2

var headlights := false
var placements = range(num_racers)
var racer_locs = []
var final_placements = []
var finished := 0
var race_num := 0
var num_races := 5
var starting_money := 130

var total_points := {}
var points := {}
var end_money := {}
var bet_gains := {}

var debug := false
var track
var track_scenes = {
	#&"Track0": preload("res://Scenes/Tracks/track_0.tscn"),
	&"Track1": preload("res://Scenes/Tracks/Track1/track_1.tscn"),
	#&"Track2": preload("res://Scenes/Tracks/track_2.tscn"),
	}

const num_suff := {
	1: "st",
	2: "nd",
	3: "rd",
	4: "th",
	5: "th",
	6: "th",
	7: "th",
	8: "th",
	9: "th",
	0: "th",
	}

@onready var cd_timer := $Countdown/Timer
var count_length = 1.1
@onready var position_timer := $PositionTimer
@onready var pause := $Pause
@onready var items := $Items
@onready var screens := $Screens

@onready var race_timer := $RaceTimer
@onready var start_sounds := $StartSounds
var start_beeps := {
	false: preload("res://Sound/Start1.mp3"),
	true: preload("res://Sound/Start2.mp3")
	}

var item_dists := {
	"Beer": {"mu": 0.5, "sigma": 0.1, "num": 30},
	"Pack": {"mu": 0.75, "sigma": 0.2, "num": 20},
	"Keg": {"mu": 1.0, "sigma": 0.1, "num": 10},
	"Card": {"mu": 0.4, "sigma": 0.1, "num": 30},
	"Phone": {"mu": 0.8, "sigma": 0.15, "num": 15},
	"Slots": {"mu": 0.0, "sigma": 0.1, "num": 40},
	"Chips": {"mu": 0.25, "sigma": 0.3, "num": 30},
	"Dice": {"mu": 0.4, "sigma": 0.3, "num": 30},
	"Stoplight": {"mu": 1.0, "sigma": 0.1, "num": 1},
	"Virus": {"mu": 0.6, "sigma": 0.15, "num": 5},
	}
var item_probs := {}
var item_data := {
	"Beer": {"spawns": false, "uses": 1, "time": -1.0},
	"Pack": {"spawns": false, "uses": 3, "time": -1.0},
	"Keg": {"spawns": false, "uses": -1, "time": 5.0},
	"Card": {"spawns": true, "uses": 1, "time": -1.0},
	"Phone": {"spawns": false, "uses": 1, "time": -1.0},
	"Slots": {"spawns": false, "uses": 1, "time": -1.0},
	"Chips": {"spawns": true, "uses": 3, "time": -1.0},
	"Dice": {"spawns": true, "uses": 1, "time": -1.0},
	"Stoplight": {"spawns": true, "uses": 1, "time": -1.0},
	"Virus": {"spawns": true, "uses": 1, "time": -1.0},
	}
var item_scenes := {
	"Card": preload("res://Scenes/Items/card.tscn"),
	"ChipThrown": preload("res://Scenes/Items/poker_chip.tscn"),
	"ChipTower": preload("res://Scenes/Items/chip_tower.tscn"),
	"Dice": preload("res://Scenes/Items/dice.tscn"),
	"Stoplight": preload("res://Scenes/Items/stoplight.tscn"),
	"Virus": preload("res://Scenes/Items/virus.tscn"),
	}
var card_mats := [
	preload("res://Graphics/Items/Card/Card_Black Spades_BaseColor.png"),
	preload("res://Graphics/Items/Card/Card_Red Diamond_BaseColor.png"),
	preload("res://Graphics/Items/Card/Card_Red Hearts_BaseColor.png")]
var chip_colors := {
	#rim1, rim2, body
	"RB": [Color(0.8, 0.0, 0.0), Color(0.0, 0.0, 0.0), Color(0.8, 0.8, 0.8)],
	"YB": [Color(0.7, 0.6, 0.0), Color(0.0, 0.0, 0.0), Color(0.8, 0.8, 0.8)],
	"GB": [Color(0.1, 0.5, 0.0), Color(0.0, 0.0, 0.0), Color(0.8, 0.8, 0.8)],
	"BB": [Color(0.0, 0.3, 0.6), Color(0.0, 0.0, 0.0), Color(0.8, 0.8, 0.8)],
	}

var racer_data := {}
var difficulty := "Normal"
var skill_ranges := {
	"Easy": [0.2, 0.5],
	"Normal": [0.4, 0.9],
	"Hard": [0.75, 0.9],
	"Expert": [0.95, 1.0]
	}

func _ready() -> void:
	#Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	pass

func _process(_delta: float) -> void:
	if not cd_timer.is_stopped():
		var temp = $Countdown.text
		$Countdown.text = "%d" % ceilf(cd_timer.time_left / count_length - 0.01)
		if temp != $Countdown.text:
			start_sounds.play()

	if Input.is_action_just_pressed("pause"):
		pause.visible = not pause.visible

func reset() -> void:
	if playing:
		for racer in racers:
			racer.queue_free()
		for screen in screens.get_children():
			screen.queue_free()
		for item in items.get_children():
			item.queue_free()
		if track:
			track.queue_free()
	$BetManager.clear()
	$ShopManager.clear()
	$FinalPlacements.reset()
	placements = range(num_racers)
	racer_data = {}
	racing = false
	is_set = false
	playing = false
	player = null
	player_screen = null
	ai = []
	ai_screens = []
	racers = []
	headlights = false
	racer_locs = []
	num_ai = num_racers - num_players
	placements = range(num_racers)
	car_hues = range(0, num_racers).map(func(num): return float(num)/num_racers)
	race_num = 0
	$Tabs/TrackSelect.add_tracks()

func set_item_probs() -> void:
	item_probs = {}
	var dists = {}
	for item in item_dists:
		var vals = item_dists[item]
		var dist: Array = get_normal_dist(num_racers, vals["mu"], vals["sigma"])
		var sum = 0.0
		for prob in dist:
			sum += prob
		dist = dist.map(func norm(x): return x / sum * vals["num"])
		dists[item] = dist
	
	for i in range(num_racers):
		var temp = {}
		var sum := 0.0
		for item in dists:
			temp[item] = dists[item][i]
			sum += temp[item]
		
		for item in temp:
			temp[item] /= sum
		
		item_probs[i] = temp

func get_normal_dist(n: int, mu: float, sig: float) -> Array:
	var e := exp(1)
	var m := n * mu
	var s := n * sig
	var mod := 1.0 / (s * sqrt(TAU))
	var out := []
	for x in range(1, n + 1):
		out.append(mod * e ** ((-1.0 / 2.0) * (((x - m) / s) ** 2.0)))
	
	var sum := 0.0
	for num in out:
		sum += num
	out.map(func div(a): return a/sum)
	return out

func create_racers() -> void:
	for screen in screens.get_children():
		screen.free()
	
	racers = $Racers.get_children()
	for racer in racers:
		racer_data[racer.name] = {
			"placement": racer.placement,
			"money": racer.money,
			"color": racer.color,
			"mesh": racer.mesh,
			"upgrades": racer.upgrades,
			}
		if racer.is_ai:
			racer_data[racer.name]["skill"] = racer.skill
		racer.free()
	
	if num_players > 0:
		add_player()
	if num_ai > 0:
		car_hues = range(0, num_racers).map(func(num): return float(num)/num_racers)
		add_ai()
	racers = $Racers.get_children()
	
	if len(racer_data) != num_racers:
		print("new")
		placements = range(num_racers)
		set_item_probs()
		var sk_r = skill_ranges[difficulty]
		
		racer_names = []
		for racer in racers:
			racer_names.append(racer.name)
			points[racer.name] = 0
			total_points[racer.name] = 0
			bet_gains[racer.name] = 0
			end_money[racer.name] = 0
			placements.shuffle()
			racer.placement = placements[0]
			
			racer.money += starting_money
			placements.remove_at(0)
			if racer.is_ai:
				racer.skill = randf_range(sk_r[0], sk_r[1])
			
		return
	 
	for racer in racers:
		var data = racer_data[racer.name]
		racer.placement = data["placement"]
		print(racer.name, " ", racer.placement)
		racer.money = data["money"]
		racer.color = data["color"]
		racer.mesh = data["mesh"]
		racer.upgrades = data["upgrades"]
		if racer.is_ai:
			racer.skill = data["skill"]

func set_race() -> void:
	race_num += 1
	final_placements = []
	$Placements.done = false
	$Placements.clear()
	if is_set:
		return
	headlights = track.light.light_energy <= 0.25
	$Screens.columns = ceili(sqrt(num_screens))
	num_ai = num_racers - num_players
	create_racers()
	
	for screen in $Screens.get_children():
		screen.set_environment(track.environment)
	
	for racer in racers:
		set_start_position(racer)
	
	is_set = true
	emit_signal("set_up")
	$BetManager.do_pre_bets(racers)
	$BetManager.do_in_bets(racers)

func start_race() -> void:
	if playing:
		race_timer.start()
		#start_sounds.stream = start_beeps[false]
		cd_timer.start(3.0 * count_length)

func add_player() -> void:
	player = player_scene.instantiate()
	connect("set_up", player.on_main_set_up)
	connect("start", player.start)
	$Racers.add_child(player)
	
	player.has_screen = true
	player_screen = screen_scene.instantiate()
	player_screen.follow = player
	player_screen.follow_index = $Racers.get_child_count() - 1
	player_screen.font_size = base_font/sqrt(num_screens)
	connect("set_up", player_screen.on_main_set_up)
	$Screens.add_child(player_screen)
	player_screen.debug = debug
	player.trick_particles_onsc = player_screen.get_node("Screen/HUD/ParticleContainer/TrickParticles")

func add_ai(num := num_ai) -> void:
	for i in range(num):
		var car_ai = ai_scene.instantiate()
		$Racers.add_child(car_ai)
		ai.append(car_ai)
		connect("set_up", car_ai.on_main_set_up)
		connect("start", car_ai.start)
		car_ai.ID = i
		car_ai.name = "CarAI%d" % car_ai.ID
		car_ai.debug = debug
		
		if i < num_screens - num_players:
			car_ai.has_screen = true
			var ai_screen = screen_scene.instantiate()
			ai_screens.append(ai_screen)
			ai_screen.follow = car_ai
			ai_screen.follow_index = $Racers.get_child_count() - 1
			ai_screen.font_size = base_font/sqrt(num_screens)
			connect("set_up", ai_screen.on_main_set_up)
			$Screens.add_child(ai_screen)
			ai_screen.debug = debug
			car_ai.trick_particles_onsc = ai_screen.get_node("Screen/HUD/ParticleContainer/TrickParticles")

func set_start_position(racer: Car) -> void:
	racer.light_toggle = headlights
	racer.position = track.starts[racer.placement].position 
	racer.direction = -track.starts[racer.placement].rotation.y 
	racer.rotation.y = -racer.direction

func checkpoint_triggered(checkpoint: int, racer: Car) -> void:
	if racer.next_checkpoint == checkpoint:
		racer.advance()

func _on_countdown_timeout() -> void:
	#start_sounds.stream = start_beeps[true]
	#start_sounds.play()
	placements = range(num_racers)
	racing = true
	emit_signal("start")
	print("start")
	$Countdown.text = "Go!"
	position_timer.start()
	await get_tree().create_timer(1.0).timeout
	$Countdown.text = ""

func _on_position_timer_timeout() -> void:
	racer_locs = []
	for racer in racers:
		racer_locs.append(racer.get_placement_position())
	racer_locs.sort()
	var length = len(racer_locs)
	for i in range(length):
		if not racer_locs[i][-1].finished:
			racer_locs[i][-1].placement = length - i - 1

func select_track(select: StringName) -> void:
	$Tabs/TrackSelect.free_tracks()
	$Tabs/TrackSelect.visible = false
	playing = true
	track = track_scenes[select].instantiate()
	track.has_offroad = track.get_node("InOffroad").get_child_count() > 0
	add_child(track)
	$Tabs.visible = false
	for i in range(len(track.checkpoints)):
		track.checkpoints[i].index = i
		track.checkpoints[i].connect("triggered", checkpoint_triggered)

func _on_exit_pressed() -> void:
	if not playing:
		get_tree().quit()
		return
	
	pause.visible = false
	reset()
	
	$Countdown.text = ""
	$Countdown/Timer.stop()
	position_timer.stop()
	racing = false
	playing = false
	
	$FinalPlacements.reset()
	$Placements.visible = false
	$Tabs.visible = true
	$Tabs.current_tab = 0

func on_car_finish(car: Car) -> void:
	final_placements.append([car.name, car])
	var p := floori(((num_racers - finished)**2.0 * 1.0) / num_racers)
	end_money[car.name] = car.money
	total_points[car.name] += p
	points[car.name] = p
	
	if not car.is_ai:
		$Placements.visible = true
	$Placements.add_placement([car.name, car], finished)
	car.money += p
	$Placements.update_gains()
	finished += 1
	if finished == num_racers:
		finish_race()

func finish_race() -> void:
	position_timer.stop()
	$Placements.update_gains()
	$Placements.visible = true
	racing = false
	emit_signal("finish")
	
	await get_tree().create_timer(1.0).timeout
	$Placements.update_gains()
	await get_tree().create_timer(2.0).timeout
	$Placements.reset_gains()
	$Placements.update_moneys()
	$Placements.update_placements()
	
	await get_tree().create_timer(5.0).timeout
	$Placements.visible = false
	
	if race_num == num_races:
		game_end()
	else:
		for screen in screens.get_children():
			screen.get_node("Screen/Spectator").hide()
		$ShopManager.do_shops(racers)

func restart_race():
	finished = 0
	$Placements.visible = false
	
	var track_name = track.name
	track.free()
	for item in items.get_children():
		item.queue_free()
	
	is_set = false
	
	select_track(track_name)

func game_end():
	$FinalPlacements.screen.add_child(track.get_node("WorldEnvironment").duplicate())
	$FinalPlacements.screen.add_child(track.get_node("DirectionalLight3D").duplicate())	
	track.queue_free()
	$BetManager.clear()
	
	for screen in screens.get_children():
		screen.queue_free()
	
	racers = $Racers.get_children()
	for racer in racers:
		racer_data[racer.name] = {
			"placement": racer.placement,
			"money": racer.money,
			"color": racer.color,
			"mesh": racer.mesh,
			"upgrades": racer.upgrades,
			}
		racer.queue_free()
	racers = []
	
	var end_placements := []
	var temp = []
	for racer in total_points:
		temp.append([total_points[racer], racer])
	temp.sort()
	temp.reverse()
	
	for item in temp:
		end_placements.append([item[1], item[0]])
	
	$FinalPlacements.set_placements(end_placements)
