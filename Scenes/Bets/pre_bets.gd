extends Control

signal done
var main
var manager: Control
var racer: Car
var racer_index := 0
var invested := 0

@onready var bets := []
@onready var positions := []
@onready var costs := []
@onready var color_icons := []
@onready var timers := []
@onready var font_size := 28:
	set(value):
		font_size = value
		$Box/Top/Info.theme.default_font_size = value * 0.85
		$Box/Bets/AddBet.theme.default_font_size = value
		$Box/Bets/AddBet.theme.set_constant("seperation", "VBoxContainer", value/4.0)
		for bet in bets:
			bet.font_size = value

var bet_scenes := {
	"Place": preload("res://Scenes/Bets/place.tscn"),
	"Loss": preload("res://Scenes/Bets/loss.tscn"),
	"Sportsman": preload("res://Scenes/Bets/sportsman.tscn"),
	}

var bet_nums := {
	"Place": 0,
	"Loss": 0,
	"Sportsman": 0,
}

func _ready() -> void:
	if racer.has_screen:
		racer.port.connect("size_changed", update)
	connect("done", manager.on_pre_bet_done)
	main.connect("finish", pay_out)

func add_bet(bet_name: String) -> void:
	if not bet_name in bet_scenes:
		return
	var bet = bet_scenes[bet_name].instantiate()
	bet.pre_bets = self
	bet.main = main
	bet.manager = manager
	bets.append(bet)
	await bet._ready()
	bet.set_up()
	$Box/Bets.add_child(bet)
	if bet_nums[bet_name] > 0:
		bet.name = bet_name + "%d" % bet_nums[bet_name]
	bet_nums[bet_name] += 1
	$Box/Bets.current_tab = $Box/Bets.get_child_count() - 1
	update()
	update_investment()
	update_position_suffs()
	update_icons()

func wait(dur := randf_range(0.3, 1.0)) -> void:
	await get_tree().create_timer(dur).timeout

func update() -> void:
	if racer.has_screen:
		var s_size = racer.port.size
		font_size = s_size.x / 35.0
	for bet in bets:
		bet.update()

func update_position_suffs(_value := 0.0) -> void:
	for pos in positions:
		pos.suffix = main.num_suff[int(pos.value)]

func update_investment(_value := 0.0) -> void:
	invested = 0
	for amount in costs:
		invested += int(amount.value)
	for bet in bets:
		bet.update()

func update_icons(_index := 0) -> void:
	for item in color_icons:
		item["rect"].color = get_racer(item["racer"].selected).color

func get_racer(selected: int) -> Car:
	return main.racers[selected]

func auto_select() -> void:
	$Box/Bets.current_tab = 0
	await wait()
	select_add(int(randf() > racer.skill))
	await wait(randf_range(0.5, 3.0))
	var p = racer.skill/0.75 if main.race_num != 1 else 0.5 * racer.skill
	var m = ceili(racer.money * p)
	for bet in bets:
		if m < 0:
			break
		m -= await bet.auto_bet(m)
		auto_next()
	close_bets()

func auto_next() -> void:
	if $Box/Bets.get_tab_count() - 1 > $Box/Bets.current_tab:
		$Box/Bets.current_tab += 1
		await wait()

func close_bets() -> void:
	racer.money -= invested
	manager.num_waiting -= 1
	emit_signal("done", racer_index)
	visible = false
	for key in bet_nums:
		bet_nums[key] = 0

func pay_out() -> void:
	var total := 0
	for bet in bets:
		racer.money += await bet.pay_out()
	main.bet_gains[racer.name] = total
	for i in range(len(bets)):
		await bets[0].remove()

func select_add(index: int) -> void:
	$Box/Bets/AddBet.select(index)
	_on_add_bet_clicked(index)

func _on_add_bet_clicked(index: int, _at_position := Vector2.ZERO, _mouse_button_index := 0) -> void:
	add_bet($Box/Bets/AddBet.get_item_text(index))

func _on_info_pressed() -> void:
	$Info.show()

func _on_close_pressed() -> void:
	$Info.hide()
