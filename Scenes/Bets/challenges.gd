extends in_bet

var waiting := false
var challenge := ""
var task := ""
var reward := 0
var time := 0.0
var awaiting := {}
var num := -1

@onready var timer := $Timer
@onready var task_label := $Challenges/Container/VBoxContainer/Task
@onready var reward_label := $Challenges/Container/VBoxContainer/Reward
@onready var time_label := $Challenges/Container/VBoxContainer/HBoxContainer/Time
@onready var time_bar := $Challenges/Container/VBoxContainer/HBoxContainer/TimeBar

func _ready() -> void:
	hide()
	super()

func start() -> void:
	wait_for_new()
	super()

func _process(_delta: float) -> void:
	time_label.text = "%.2f" % timer.time_left
	time_bar.value = timer.time_left
	
	if challenge == "stop":
		if auto:
			racer.slowing = true
		
		if absf(racer.speed) <= 1.0:
			payout()

func end() -> void:
	timer.stop()
	hide()
	super()

func wait_for_new() -> void:
	hide()
	challenge = ""
	timer.start(randf_range(10.0, 15.0))
	waiting = true

func update_labels() -> void:
	task_label.text = task
	reward_label.text = "for $%d" % reward
	time_label.text = "%.2f" % time
	time_bar.max_value = time

func set_new_task() -> void:
	do_disconnect(num)
	num += 1
	challenge = manager.get_possible_challenges(racer).pick_random()
	if len(challenge) <= 0:
		return
	var data = manager.challenge_data[challenge]
	task = data["task"]
	reward = get_random(data["reward"])
	time = get_random(data["time"])
	update_labels()
	waiting = false
	
	if challenge == "hit":
		do_connect(num, [racer, "shot_success"])
		var ind := num
		await racer.shot_success
		if ind in awaiting:
			payout()
			do_disconnect(ind)
		
	elif challenge == "survive":
		do_connect(num, [racer, "car_respawning"])
		var ind := num
		await racer.car_respawning
		if ind in awaiting:
			do_disconnect(ind)
			wait_for_new()

func wait_for_item_hit(item):
	print("set")
	do_disconnect(num)
	awaiting["hit_racer"] = []
	var ind := num
	await item.hit_racer
	if ind in awaiting:
		payout()
		do_disconnect(ind)

func do_connect(ind: int, arr: Array) -> void:
	if len(arr) == 3:
		arr[0].connect(arr[1], arr[2])
	awaiting[ind] = arr

func do_disconnect(ind: int) -> void:
	if not ind in awaiting:
		return
	var arr = awaiting[ind]
	if len(arr) == 3:
		if arr[0].has_signal(arr[1]):
			arr[0].disconnect(arr[1], arr[2])
	awaiting.erase(ind)

func disconnect_all() -> void:
	for sig in awaiting:
		do_disconnect(sig)

func _on_timer_timeout() -> void:
	if waiting:
		set_new_task()
		show()
		timer.start(time)
	else:
		payout(true)

func get_random(r: Array) -> Variant:
	if r[0] is int:
		return randi_range(r[0], r[1])
	elif r[0] is float:
		return randf_range(r[0], r[1])
	return

func payout(timed_out := false) -> void:
	if manager.check_payout(challenge, timed_out):
		racer.money += reward
	wait_for_new()
