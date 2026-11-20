extends in_bet

@onready var machine := $Slots/HBoxContainer/VBoxContainer/SubViewportContainer/SubViewport
@onready var spinners := machine.get_children()
@onready var spinbox := $Slots/HBoxContainer/VBoxContainer/HBoxContainer/SpinBox
@onready var button := $Slots/HBoxContainer/VBoxContainer/HBoxContainer/Button
var num := 3
var frames := [4, 4, 4]
var spinning := false

func _ready() -> void:
	spinbox.editable = false
	button.disabled = true
	for i in range(num):
		spinners[i].frame = frames[i]
	repos()
	super()

func _process(_delta: float) -> void:
	repos()
	spinbox.max_value = racer.money
	
	if auto and racer.money > floori(50.0 * racer.skill) and not spinning:
		spinbox.value = 1.0
		auto = false
		await spin()
		auto = true
		

func start() -> void:
	spinbox.editable = true
	button.disabled = false
	super()

func end() -> void:
	spinbox.editable = false
	button.disabled = true
	super()

func spin() -> void:
	spinning = true
	button.disabled = true
	racer.money -= spinbox.value
	spinbox.editable = false
	for spinner in spinners:
		spinner.play("Spin")
		spinner.frame = randi_range(0, 4)
		await get_tree().create_timer(0.1).timeout
	
	await get_tree().create_timer(randf_range(1.5, 2.0)).timeout
	
	for i in range(3):
		frames[i] = randi_range(0, 4)
		spinners[i].stop()
		spinners[i].frame = frames[i]
		await get_tree().create_timer(0.25).timeout
	
	if frames[0] == frames[1] and frames[1] == frames[2]:
		var val = frames[0] + 1
		racer.money += spinbox.value * ceili(val**2.5)
	
	spinbox.editable = true
	button.disabled = false
	spinning = false

func repos() -> void:
	var s_size: Vector2 = machine.size
	var mid := s_size / 2.0
	for i in range(num):
		spinners[i].position.x = mid.x + (mid.x * (i - 1)) / 1.5
		spinners[i].position.y = mid.y
		
		spinners[i].scale.x = (mid.x / 1.5)/96.0
		spinners[i].scale.y = (s_size.y / 1.2)/96.0

func _on_button_pressed() -> void:
	if not spinning and racer.money > 0:
		spin()
