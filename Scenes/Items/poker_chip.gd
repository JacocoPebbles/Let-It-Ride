extends Item

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var skin = $Chip
var base_speed := 20.0
var enabled := true

func _ready() -> void:
	rotation.y = -direction
	randomize_chip(skin)

func _physics_process(delta: float) -> void:
	rotation.y = -direction
	var speed = clampf(init_speed, 0.0, 100.0) + base_speed
	skin.rotation.x -= speed/TAU * delta
	
	velocity.x = speed * sin(direction)
	velocity.z = -speed * cos(direction)
	velocity += get_gravity() * delta
	
	if is_on_wall():
		velocity.y += 5.0 * delta
	
	if get_position_delta().length() < 0.1:
		queue_free()
	
	move_and_slide()

func _on_hit(car: Car) -> void:
	if enabled and car != user:
		emit_signal("hit_racer", car)
		user.emit_signal("shot_success")
		car.get_hit()
		queue_free()

func _on_timer_timeout() -> void:
	queue_free()

func randomize_chip(chip: MeshInstance3D) -> void:
	var options = main.chip_colors.values()
	var colors = options.pick_random()
	for i in range(3):
		var mat = chip.get_surface_override_material(i).duplicate(true)
		mat.albedo_color = colors[i]
		chip.set_surface_override_material(i, mat)
