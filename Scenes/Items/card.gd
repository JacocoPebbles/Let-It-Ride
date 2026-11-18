extends Item

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var skin = $Card
@onready var mat: CompressedTexture2D = main.card_mats.pick_random():
	set(value):
		mat = value
		skin.set_surface_override_material(0, value)
var base_speed := 30.0
var enabled := true


func _physics_process(delta: float) -> void:
	rotation.y = direction
	skin.rotation.y += 12.0 * delta
	var speed = clampf(init_speed, 0.0, 100.0) + base_speed

	velocity.x = speed * sin(direction)
	velocity.z = -speed * cos(direction)

	move_and_slide()

func _on_hit(body: Node3D) -> void:
	if enabled and body != user:
		if body is Car:
			emit_signal("hit_racer", body)
			user.emit_signal("shot_success")
			body.get_hit()
			queue_free()
		elif body is Item and body != self:
			queue_free()
			body.queue_free()


func _on_timer_timeout() -> void:
	queue_free()
