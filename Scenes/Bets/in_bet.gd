extends FoldableContainer
class_name in_bet

@onready var main: Node3D = get_tree().get_first_node_in_group("Main")
var manager: Control
var in_bets: Control
var racer: Car
var auto := false
var dragging := false
var mouse_start := Vector2.ZERO

func _ready() -> void:
	set_process(false)

func start() -> void:
	set_process(true)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		dragging = not dragging
		if dragging:
			mouse_start = get_local_mouse_position()
		#get_viewport().set_input_as_handled()
	
	if event is InputEventMouseMotion and dragging:
		position = get_global_mouse_position() - mouse_start

func end() -> void:
	set_process(false)
	dragging = false
