extends Control

var main
var manager: Control
var racer: Car
var racer_index := 0
var auto := false
var bets = []

func add_bets() -> void:
	for bet_name in manager.in_bet_scenes.keys():
		var bet = manager.in_bet_scenes[bet_name].instantiate()
		bets.append(bet)
		bet.manager = manager
		bet.in_bets = self
		bet.racer = racer
		bet.auto = auto
		add_child(bet)
	main.connect("start", start_bets)

func set_bets() -> void:
	show()
	for bet in bets:
		bet.auto = auto
		bet.racer = racer

func start_bets() -> void:
	for bet in bets:
		bet.start()

func racer_finish(_racer: Car) -> void:
	hide()
	for bet in bets:
		bet.end()

func update() -> void:
	racer.connect("finish", racer_finish)
	for bet in bets:
		bet.auto = auto
		bet.racer = racer
		bet._ready()
