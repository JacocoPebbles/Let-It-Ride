extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var grid := $Grid
@onready var temp := $Label
var screen_size: Vector2
var font_size


func _on_visibility_changed() -> void:
	if not is_node_ready():
		return
	
	if not visible:
		for label in grid.get_children():
			label.queue_free()
		return
	
	grid.add_child(Control.new())
	main.set_item_probs()
	grid.columns = main.num_racers + 1
	
	screen_size = size
	font_size = min(screen_size.x / grid.columns, screen_size.y / len(main.item_probs[0])) / 6.0
	temp.label_settings.font_size = font_size
	
	for place in main.item_probs:
		grid.add_child(make_label(str(place + 1)))
	for item in main.item_probs[0]:
		grid.add_child(make_label(item))
		for place in main.item_probs:
			var val = snappedf(main.item_probs[place][item], 0.001)
			grid.add_child(make_label("%2.1f%%" % (val * 100.0), val))

func make_label(text: String, val := -1.0) -> Label:
	var label = temp.duplicate()
	if val >= 0.0:
		label.label_settings = temp.label_settings.duplicate()
		label.label_settings.font_color = Color.from_hsv(0.0, 0.0, ((sqrt(val) * 0.90) + 0.10))
	label.text = text
	return label
