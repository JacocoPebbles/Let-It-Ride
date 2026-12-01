extends Control

const options := [
	{"title": "wow", "error": "do better"},
	{"title": "really?", "error": "owned"},
	{"title": "umm...", "error": "why?"},
	{"title": "haha", "error": "hahahahaha"},
	{"title": "o_o", "error": "imagine"},
	]

@onready var title := $TitleLabel
@onready var error := $HBoxContainer/ErrorLabel

var virus: Control

func set_up() -> void:
	set_text()

func set_text() -> void:
	title.text = options.pick_random()["title"]
	error.text = options.pick_random()["error"]

func _on_button_pressed() -> void:
	virus.remaining -= 1
	queue_free()
