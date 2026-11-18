extends Control

@onready var item_list := $Top/Panel/Scroll/Items
@onready var money := $Top/Top/Money
var main: Node3D
var manager: Control
var racer: Car
var racer_index := 0
var num_items := 6

func add_items() -> void:
	item_list = $Top/Panel/Scroll/Items
	money = $Top/Top/Money
	for item in item_list.get_children():
		item.queue_free()
	
	for i in range(num_items):
		var r = randf()
		var level := 1
		for l in manager.level_probs:
			if r <= manager.level_probs[l]:
				level = l
				break 
		
		var list := []
		for upgrade in manager.upgrades:
			if level in manager.upgrades[upgrade].keys():
				list.append(upgrade)
		var key = list.pick_random()
		var up = manager.upgrades[key][level]
		var item = manager.upgrade_scene.instantiate()
		item.shop = self
		item.upgrade_name = key
		item.level = level
		item.cost = up["cost"]
		item.affects = up["affects"]
		item.effects = up["effects"]
		item_list.add_child(item)
		item.set_up()
	
	update()

func apply_upgrade(title: String, level: int) -> void:
	var up = manager.upgrades[title][level]
	for i in range(len(up["affects"])):
		racer.upgrades[up["affects"][i]] += up["effects"][i]

func auto_select() -> void:
	var p = 0.5 - 0.45 * racer.skill
	var budget = floori(p * racer.money)
	await wait()
	var levs: Array = manager.level_probs.keys()
	levs.reverse()
	for level in levs:
		for item in item_list.get_children():
			if item.attempt_buy(budget) and item.level == level:
				await wait()
			if budget < 5:
				break
		if budget < 5:
			break
	await wait()
	close()

func wait(dur := randf_range(0.3, 0.5)) -> void:
	await get_tree().create_timer(dur).timeout

func _on_button_pressed() -> void:
	get_viewport().set_input_as_handled()
	close()

func close() -> void:
	visible = false
	manager.num_waiting -= 1
	manager.on_shop_done()

func update() -> void:
	$Top/Top/Money.text = "%d" % racer.money
	for item in item_list.get_children():
		item.update()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
