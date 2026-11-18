extends Control

signal shop_end
@onready var main = get_tree().get_first_node_in_group("Main")
var shop_scene := preload("res://Scenes/Shop/shop.tscn")
var upgrade_scene := preload("res://Scenes/Shop/upgrade.tscn")
var num_waiting := 0
var shops := []

var stats := {
	"speed": 1.0,
	"turn": 1.0,
	"air_speed": 1.0,
	"max_items": 2,
	"recovery": 1.0,
	"respawn": 1.0,
	"trick": 1.0,
	}

const upgrades := {
	"EngineUp": {
		1: {"cost": 10, "affects": ["speed"], "effects": [0.05]},
		2: {"cost": 20, "affects": ["speed"], "effects": [0.1]},
		3: {"cost": 30, "affects": ["speed"], "effects": [0.2]},
		},
	"StorageUp": {
		3: {"cost": 100, "affects": ["max_items"], "effects": [1]},
		},
	"Aerodynamics": {
		1: {"cost": 20, "affects": ["air_speed", "speed"], "effects": [0.05, 0.05]},
		2: {"cost": 40, "affects": ["air_speed", "speed"], "effects": [0.2, 0.1]},
		3: {"cost": 60, "affects": ["air_speed", "speed"], "effects": [0.4, 0.15]},
		},
	"ArmorUp": {
		1: {"cost": 20, "affects": ["recovery"], "effects": [0.1]},
		2: {"cost": 40, "affects": ["recovery"], "effects": [0.2]},
		3: {"cost": 70, "affects": ["recovery"], "effects": [0.4]},
		},
	"Pulleys": {
		2: {"cost": 50, "affects": ["respawn"], "effects": [0.25]},
		3: {"cost": 100, "affects": ["respawn"], "effects": [0.75]},
		},
	"Boosters": {
		1: {"cost": 25, "affects": ["trick"], "effects": [0.05]},
		2: {"cost": 50, "affects": ["trick"], "effects": [0.15]},
		3: {"cost": 100, "affects": ["trick"], "effects": [0.4]},
		},
	}

const level_probs := {
	1: 0.50,
	2: 0.85,
	3: 1.0,
	}

var items := {}

func clear() -> void:
	for shop in shops:
		if shop:
			shop.queue_free()
	num_waiting = 0
	shops = []

func do_shops(racers: Array) -> void:
	num_waiting = 0
	var last := []
	for shop in shops:
		num_waiting += 1
		shop.racer = racers[shop.racer_index]
		last.append(shop.racer)
		if shop.racer.has_screen:
			shop.reparent(shop.racer.port, false)
	
	var i = 0
	for racer in racers:
		if racer in last:
			i += 1
			continue
		num_waiting += 1
		var shop = shop_scene.instantiate()
		shop.manager = self
		shop.main = main
		shop.racer_index = i
		shop.racer = racer
		shops.append(shop)
		if racer.has_screen:
			racer.port.add_child(shop)
		else:
			add_child(shop)
		i += 1
	
	for shop in shops:
		shop.add_items()
		shop.visible = true
		if shop.racer.is_ai:
			shop.auto_select()
	
	if num_waiting == 0:
		emit_signal("shop_end")

func on_shop_done() -> void:
	print(num_waiting)
	if num_waiting == 0:
		emit_signal("shop_end")
		clear()
