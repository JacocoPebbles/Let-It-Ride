extends VBoxContainer

var sec_in_first := 0.0
var init_investment := 0.0
var value = 0.0
var scaler := 0.0
var pre_bets: Control
@onready var racer: Car
@onready var main: Node3D
@onready var manager: Control
@onready var amount := $Top/Amount
@onready var font_size := 28:
	set(value):
		font_size = value
		$Top/Amount.theme.default_font_size = value

func _ready() -> void:
	pass

func check(_index: int) -> void:
	if amount.value <= 0:
		remove()

func set_up() -> void:
	pre_bets.connect("done", check)
	amount.connect("value_changed", pre_bets.update_investment)
	pre_bets.costs.append(amount)
	pre_bets.timers.append($Timer)
	main.connect("start", $Timer.start)
	name = "Sportsman"
	racer = pre_bets.racer
	racer.connect("finish", racer_finish)

func update() -> void:
	amount.max_value = pre_bets.racer.money - pre_bets.invested + amount.value
	init_investment = amount.value
	value = amount.value
	scaler = value / 200.0

func auto_bet(money: int) -> int:
	amount.value = money
	await pre_bets.wait()
	return amount.value

func pay_out() -> int:
	if pre_bets.racer.placement == 0:
		return ceili(value * 10.0)
	else:
		return 0

func remove() -> void:
	pre_bets.costs.erase(amount)
	pre_bets.bets.erase(self)
	queue_free()

func racer_finish(_racer: Car) -> void:
	$Timer.stop()

func _on_timer_timeout() -> void:
	if racer.placement != 0:
		sec_in_first = 0.0
	else:
		sec_in_first += 0.5
		value -= scaler * sec_in_first
	if value <= 0.0:
		$Timer.stop()
		value = 0.0
