extends in_bet

@onready var screen := $Blackjack/HBoxContainer/VBoxContainer/SubViewportContainer/SubViewport
@onready var spinbox := $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer/SpinBox
@onready var hit := $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer/Hit
@onready var stand:= $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer/Stand
@onready var double := $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer/Double
@onready var card := $Blackjack/HBoxContainer/VBoxContainer/SubViewportContainer/SubViewport/Card
@onready var player_value_label := $Blackjack/HBoxContainer/VBoxContainer/PlayerValue
@onready var dealer_cards_label := $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer2/DealerCards
@onready var dealer_value_label := $Blackjack/HBoxContainer/VBoxContainer/HBoxContainer2/DealerValue
@onready var end_label := $Blackjack/HBoxContainer/VBoxContainer/SubViewportContainer/SubViewport/End

var cards = []
var deck := range(52)
var dealer_hand := []
var player_hand := []
var dealer_value := 0
var player_value := 0
var playing := false
var investment := 0

const card_start := Vector2(100.0, 145.0)
const card_gap := Vector2(40.0, 0.0)
const card_labels := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]
const end_text := {"win": "Player Wins", "tie": "Tie", "loss": "Dealer Wins"}

func _ready() -> void:
	update_labels()
	spinbox.editable = false
	buttons_usable(false)
	super()

func _process(_delta: float) -> void:
	if not playing:
		spinbox.max_value = floori(racer.money / 5.0) * 5
		stand.disabled = true
		double.disabled = true
	
		if auto and racer.money >= 5:
			folded = false
			spinbox.value = ceili((racer.money / 5.0) * (racer.skill / 2.0)) * 5.0
			await autoplay()
			folded = true

func start() -> void:
	spinbox.editable = true
	buttons_usable()
	super()

func end() -> void:
	spinbox.editable = false
	buttons_usable(false)
	super()

func update_labels() -> void:
	player_value_label.text = "%d" % player_value
	dealer_value_label.text = "  %d" % dealer_value
	dealer_cards_label.text = "Dealer: "
	
	var count := 0
	for item in dealer_hand:
		count += 1
		if count != 1:
			dealer_cards_label.text += ", "
		if count == len(dealer_hand) and playing:
			
			dealer_cards_label.text += "?"
		else:
			dealer_cards_label.text += card_labels[item % 13]

func buttons_usable(to := true) -> void:
	hit.disabled = not to
	stand.disabled = not to
	double.disabled = not to

func shuffle_deck() -> void:
	deck = range(52)
	player_hand = []
	dealer_hand = []
	update_labels()

func draw_card() -> int:
	var num = deck.pick_random()
	deck.erase(num)
	return num

func draw_player_card() -> void:
	var val := draw_card()
	
	var new_card = card.duplicate(true)
	new_card.frame = val
	new_card.position = card_start + card_gap * len(player_hand)
	new_card.visible = true
	
	screen.add_child(new_card)
	cards.append(new_card)
	player_hand.append(val)
	player_value = get_value(player_hand)
	update_labels()

func deal_dealer():
	for i in range(2):
		dealer_hand.append(draw_card())
	dealer_value = get_value(dealer_hand, true)
	update_labels()

func get_value(hand: Array, hide_last := false) -> int:
	var nums = hand.map(func m(n) -> int: return n % 13)
	var num_ace = nums.count(0)
	
	var i := 1
	var total := 0
	for num in nums:
		if i == len(nums) and hide_last:
			break
		i += 1
		if num >= 10:
			total += 10
		elif num == 0:
			total += 11
		else:
			total += num + 1
	
	while num_ace > 0 and total > 21:
		num_ace -= 1
		total -= 10
	
	return total

func _on_hit_pressed(override := false) -> void:
	if not playing or override:
		if spinbox.value > racer.money:
			return
		playing = true
		investment = spinbox.value
		racer.money -= spinbox.value
		spinbox.editable = false
		deal_dealer()
		await _on_hit_pressed()
	
	buttons_usable(false)
	await wait()
	draw_player_card()
	await wait()
	await update_gamestate()

func _on_stand_pressed() -> void:
	update_gamestate(true)

func _on_double_pressed() -> void:
	if spinbox.value > racer.money:
		return
	
	racer.money -= spinbox.value
	spinbox.value *= 2
	buttons_usable(false)
	await wait()
	draw_player_card()
	await wait()
	update_gamestate()

func wait(dur := 0.1) -> void:
	await get_tree().create_timer(dur).timeout

func update_gamestate(override := false) -> void:
	if player_value >= 21 or override:
		buttons_usable(false)
		player_value = get_value(player_hand)
		dealer_value = get_value(dealer_hand)
		update_labels()
		await wait(0.5)
		
		playing = false
		update_labels()
		if player_value <= 21:
			while dealer_value < 17:
				await wait(0.5)
				dealer_hand.append(draw_card())
				dealer_value = get_value(dealer_hand)
				update_labels()
		
		await wait(1.0)
		var result = get_result()
		end_label.text = end_text[result]
		end_label.show()
		
		await wait(1.5)
		payout(result, player_value == 21)
		reset()
	buttons_usable() 

func get_result() -> String:
	var result: String
	if (player_value > dealer_value or dealer_value > 21) and player_value <= 21:
		result = "win"
	elif player_value == dealer_value:
		result = "tie"
	else:
		result = "loss"
	return result

func reset() -> void:
	player_value = 0
	dealer_value = 0
	playing = false
	end_label.hide()
	shuffle_deck()
	for item in cards:
		item.queue_free()
	cards = []
	spinbox.editable = true

func payout(result: String, blackjack := false) -> void:
	if result == "loss":
		return
	
	var val = investment
	investment = 0
	if result == "tie":
		pass
	elif blackjack:
		val *= 3.0
	else:
		val *= 1.5
	racer.money += val

func autoplay() -> void:
	auto = false
	await wait(0.5)
	await _on_hit_pressed()
	while player_value < 18:
		await wait(0.5)
		await _on_hit_pressed()
	if player_value < 21:
		await wait(0.5)
		await update_gamestate(true)
	await wait(1.0)
	auto = true
