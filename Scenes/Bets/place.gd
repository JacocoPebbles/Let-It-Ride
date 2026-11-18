extends VBoxContainer

var pre_bets: Control
@onready var main: Node3D
@onready var manager: Control
@onready var amount := $Top/Amount
@onready var racer := $Bottom/Racer
@onready var color := $Bottom/AspectRatioContainer/ColorRect
@onready var font_size := 28:
	set(value):
		font_size = value
		$Top/Amount.theme.default_font_size = value

func _ready() -> void:
	pass

func check(_index: int) -> void:
	if amount.value <= 0:
		remove()

func set_up():
	pre_bets.connect("done", check)
	amount.connect("value_changed", pre_bets.update_investment)
	racer.connect("item_selected", pre_bets.update_icons)
	
	pre_bets.costs.append(amount)
	pre_bets.color_icons.append({"racer": racer, "rect": color})
	for car in main.racers:
		if car.name == pre_bets.racer.name:
			racer.add_item("Self")
		else:
			racer.add_item(car.name)
	racer.selected = main.racers.find(pre_bets.racer)
	name = "Place"

func update() -> void:
	amount.max_value = pre_bets.racer.money - pre_bets.invested + amount.value

func auto_bet(money: int) -> int:
	amount.value = money
	await pre_bets.wait()
	var r = main.total_points.find_key(main.total_points.values().max()) \
		if main.race_num != 1 else pre_bets.racer.name
	racer.selected = main.racer_names.find(r)
	pre_bets.update_icons()
	await pre_bets.wait()
	return amount.value

func pay_out() -> int:
	var on: Car = pre_bets.get_racer(racer.selected)
	var mult: float
	if on.placement == 0:
		if on.name == pre_bets.racer.name:
			mult = 1.5
		else:
			mult = 3.0
	else:
		mult = 0.5
	return ceili(amount.value * mult)

func remove() -> void:
	pre_bets.costs.erase(amount)
	pre_bets.color_icons.erase({"racer": racer, "rect": color})
	pre_bets.bets.erase(self)
	queue_free()
