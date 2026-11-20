extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
var placement_scene = preload("res://Scenes/UI/placement.tscn")
var done := false

var placements = []
var places = []
var colors = []
var names = []
var money = []
var gains = []
var gain_amounts = []
var money_amounts = []

func add_placement(placement: Array, index: int) -> void:
	if done:
		return
	placements.append(placement)
	places.append($Box/Place.duplicate(true))
	colors.append($Box/Color.duplicate(true))
	names.append($Box/Name.duplicate(true))
	money.append($Box/Money.duplicate(true))
	gains.append($Box/Gain.duplicate(true))
	gain_amounts.append(0)
	money_amounts.append(main.end_money[placements[-1][0]])
	
	places[-1].visible = true
	colors[-1].visible = true
	names[-1].visible = true
	money[-1].visible = true
	gains[-1].visible = true
	
	$Grid.add_child(places[-1])
	$Grid.add_child(colors[-1])
	$Grid.add_child(names[-1])
	$Grid.add_child(money[-1])
	$Grid.add_child(gains[-1])
	update_placement(index)

func update_placement(index: int) -> void:
	places[index].text = "%d%s. " % [index + 1, main.num_suff[index + 1]]
	colors[index].color = placements[index][1].color
	colors[index].color.a = 0.5
	names[index].text = placements[index][0]
	update_money(index, placements[index][1].money)
	update_gain(index, get_money_change(index))

func update_gain(index: int, amount: int) -> void:
	var tween := get_tree().create_tween()
	tween.tween_method(update_gain_text.bind(index), gain_amounts[index], amount, 1.0)
	gain_amounts[index] = amount

func update_money(index: int, amount: int) -> void:
	var tween := get_tree().create_tween()
	tween.tween_method(update_money_text.bind(index), money_amounts[index], amount, 1.0)
	money_amounts[index] = amount

func update_gain_text(num: int, index: int) -> void:
	gains[index].text = " -$%d" % -num if num < 0 else " +$%d" % num

func update_money_text(num: int, index: int) -> void:
	money[index].text = " $%d" % num

func update_gains() -> void:
	for i in range(len(gains)):
		update_gain(i, get_money_change(i))

func update_moneys() -> void:
	for i in range(len(gains)):
		update_money(i, placements[i][1].money)

func update_placements() -> void:
	if done:
		return
	for i in range(len(placements)):
		update_placement(i)
	done = true

func reset_gains() -> void:
	for i in range(len(gains)):
		update_gain(i, 0)

func get_money_change(index: int) -> int:
	var s: int = money_amounts[index]
	return placements[index][1].money - s

func clear() -> void:
	for place in $Grid.get_children():
		place.queue_free()
	placements = []
	places = []
	colors = []
	names = []
	money = []
	gains = []
	gain_amounts = []
	money_amounts = []
