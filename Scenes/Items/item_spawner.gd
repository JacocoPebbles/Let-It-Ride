extends Node3D

var box_scene := preload("res://Scenes/Items/item_box.tscn")
var box
var has_box := false:
	set(value):
		has_box = value
		set_process(value)
		$Shine.visible = value
		$ShineParticles.visible = value

var heights := [0.5, 1.0]
var height: float = heights[0]
var target := 1:
	set(value):
		target = value % 2

func _ready() -> void:
	has_box = false

func _process(delta: float) -> void:
	if height >= heights[target] - 0.01 and height <= heights[target] + 0.01:
		target += 1
	
	var diff = abs(heights[target] - height)
	height = move_toward(height, heights[target], (diff**0.5 + 0.05) * delta / 2.0)
	box.position.y = height
	box.rotate_y(0.5 * delta)

func spawn_box() -> void:
	box = box_scene.instantiate()
	has_box = true
	add_child(box)
	box.connect("body_entered", _on_item_box_body_entered)
	height = heights[0]
	box.position = Vector3(0.0, height, 0.0)

func _on_item_box_body_entered(car: Car) -> void:
	box.destroy()
	has_box = false
	$Spawn.start()
	car.get_item()

func _on_spawn_timeout() -> void:
	spawn_box()
