extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var racers := $Scroll/Box/Racers/SpinBox
@onready var screens := $Scroll/Box/Screens/SpinBox
@onready var player := $Scroll/Box/Player/CheckButton
@onready var debug := $Scroll/Box/Debug/CheckButton
@onready var difficulty := $Scroll/Box/Difficulty/OptionButton

func _ready() -> void:
	for dif in main.skill_ranges.keys():
		difficulty.add_item(dif)
	difficulty.select(1)

func _process(_delta: float) -> void:
	screens.max_value = racers.value
	main.num_racers = racers.value
	main.num_screens = screens.value
	main.num_players = int(player.button_pressed)
	main.debug = debug.button_pressed
	main.num_ai = main.num_racers - main.num_players 
	main.difficulty = difficulty.get_item_text(difficulty.selected)
