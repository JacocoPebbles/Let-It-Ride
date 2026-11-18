extends in_bet

@onready var timer := $Timer
@onready var bar := $Clicker/HBoxContainer/VBoxContainer/ProgressBar
@onready var button := $Clicker/HBoxContainer/VBoxContainer/Button
var dur := 10.0

func _ready() -> void:
	button.disabled = true
	bar.max_value = dur
	bar.value = dur
	super()

func start() -> void:
	bar.max_value = dur
	timer.wait_time = dur
	timer.start()
	button.disabled = false
	super()

func _process(_delta: float) -> void:
	bar.value = timer.time_left
	if auto:
		if randf() * 15.0 < racer.skill:
			button.emit_signal("pressed")

func _on_button_pressed() -> void:
	timer.start()

func _on_timer_timeout() -> void:
	racer.money -= 1

func end() -> void:
	timer.stop()
	button.disabled = true
	super()
