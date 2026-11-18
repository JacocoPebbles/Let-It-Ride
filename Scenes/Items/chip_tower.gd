extends Node3D

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var skins := [$Chip/Chip, $Chip2/Chip, $Chip3/Chip]
var direction := 0.0
var user: Car
var init_speed := 0.0

func _on_timer_timeout() -> void:
	queue_free()

func _ready() -> void:
	for skin in skins:
		randomize_chip(skin)

func randomize_chip(chip: MeshInstance3D) -> void:
	var options = main.chip_colors.values()
	var colors = options.pick_random()
	for i in range(3):
		var mat = chip.get_surface_override_material(i).duplicate(true)
		mat.albedo_color = colors[i]
		chip.set_surface_override_material(i, mat)
