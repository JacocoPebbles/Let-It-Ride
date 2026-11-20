extends Control

signal start
@onready var main = get_tree().get_first_node_in_group("Main")
var num_waiting := 0
var pre_bets := []
var in_bets := []
var in_bet_data := {}
var bet_scenes := {
	"Pre-Bets": preload("res://Scenes/Bets/pre_bets.tscn"),
	"In-Bets": preload("res://Scenes/Bets/in_bets.tscn"),
	}
var in_bet_scenes := {
	"Clicker": preload("res://Scenes/Bets/clicker.tscn"),
	"Slots": preload("res://Scenes/Bets/slots.tscn"),
	"Challenges": preload("res://Scenes/Bets/challenges.tscn"),
	"Blackjack": preload("res://Scenes/Bets/blackjack.tscn"),
	}
var challenge_data := {
	"hit": {"task": "HIT them", "reward": [5, 8], "time": [5.0, 7.5]},
	"survive": {"task": "dont fall", "reward": [5, 10], "time": [10.0, 15.0]},
	"stop": {"task": "STOP", "reward": [10, 20], "time": [3.0, 5.0]},
	}

func clear() -> void:
	for bet in pre_bets:
		if bet:
			bet.queue_free()
	for bet in in_bets:
		if bet:
			bet.queue_free()
	num_waiting = 0
	pre_bets = []
	in_bets = []

func do_pre_bets(racers: Array) -> void:
	num_waiting = 0
	var last := []
	for bet in pre_bets:
		num_waiting += 1
		bet.racer = racers[bet.racer_index]
		last.append(bet.racer)
		if bet.racer.has_screen:
			bet.reparent(bet.racer.port, false)
	
	var i = 0
	for racer in racers:
		if racer in last:
			i += 1
			continue
		num_waiting += 1
		var bet = bet_scenes["Pre-Bets"].instantiate()
		bet.manager = self
		bet.main = main
		bet.racer_index = i
		bet.racer = racer
		pre_bets.append(bet)
		if racer.has_screen:
			racer.port.add_child(bet)
		else:
			add_child(bet)
		i += 1
	
	for bet in pre_bets:
		bet.update()
		bet.visible = true
		if bet.racer.is_ai:
			bet.auto_select()
	
	await get_tree().create_timer(0.1).timeout
	for bet in pre_bets:
		bet.update()
	
	if num_waiting == 0:
		emit_signal("start")

func on_pre_bet_done(index: int) -> void:
	print(num_waiting)
	in_bets[index].set_bets()
	if num_waiting == 0:
		emit_signal("start")
		for bet in pre_bets:
			bet.reparent(self, false)

func do_in_bets(racers: Array) -> void:
	var last := []
	for bet in in_bets:
		bet.racer = racers[bet.racer_index]
		last.append(bet.racer)
		if bet.racer.has_screen:
			bet.reparent(bet.racer.port, true)
	
	var i = 0
	for racer in racers:
		if racer in last:
			i += 1
			continue
		var bet = bet_scenes["In-Bets"].instantiate()
		bet.manager = self
		bet.main = main
		bet.racer_index = i
		bet.racer = racer
		in_bets.append(bet)
		if racer.has_screen:
			racer.port.add_child(bet)
		else:
			add_child(bet)
		await bet.add_bets()
		i += 1
	
	for bet in in_bets:
		bet.update()
		if bet.racer.is_ai:
			bet.auto = true

func race_end() -> void:
	for bet in in_bets:
		bet.reparent(self, true)

func get_possible_challenges(racer: Car) -> Array:
	var list := []
	for challenge in challenge_data:
		if check_possible(challenge, racer):
			list.append(challenge)
	
	if "hit" in list:
		return ["hit"]
	return list

func check_possible(challenge: String, racer: Car) -> bool:
	if challenge == "hit":
		if len(racer.items) != 0:
			return racer.items[0] == "Chips" or racer.items[0] == "Dice" or racer.items[0] == "Card"
		else:
			return false
	return true

func check_payout(challenge: String, timed_out := false) -> bool:
	var cond := (challenge == "hit" or challenge == "stop")
	var pays := challenge == "survive"
	return (cond and not timed_out) or pays
