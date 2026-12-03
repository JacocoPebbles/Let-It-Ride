extends CharacterBody3D

var base_speed := 3.0
var speed := 0.0
var direction := 0.0
var flung := false
var input_2D := Vector2.ZERO

func _ready() -> void:
	direction = randf() * TAU
	velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	velocity += get_gravity() * delta
	
	input_2D.x = Input.get_axis("ui_up", "ui_down")
	input_2D.y = Input.get_axis("ui_left", "ui_right")
	
	if input_2D != Vector2.ZERO:
		direction = input_2D.angle()
		
		direction += $"..".cam.rotation.y
	speed = input_2D.length() * base_speed
	
	if is_on_floor() and not flung:
		velocity.x = speed * sin(direction)
		velocity.z = speed * cos(direction)
	elif is_on_floor() and absf(velocity.y) <= 0.5:
		flung = false
	
	set_skin()
	move_and_slide()

func set_skin() -> void:
	if not flung:
		rotation.x = 0.0
		rotation.y = rotate_toward(rotation.y, direction, 0.5)
		if speed > 0.05:
			if not $AnimationPlayer.is_playing():
				$AnimationPlayer.play("Walk")
				$AnimationPlayer.speed_scale = speed / 2.0
		else:
			$AnimationPlayer.play("RESET")
			$AnimationPlayer.stop()
	else:
		rotation.x = PI/2.0
		rotation.y += 0.5


func _on_area_3d_body_entered(car: Car) -> void:
	if flung:
		return
	flung = true
	velocity = car.velocity * 1.5
	direction = car.direction
	velocity.y = 0.5 * car.speed
