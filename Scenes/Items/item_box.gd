extends Area3D

func destroy() -> void:
	$Collision.disabled = true
	$Particles.emitting = true
	$Box.visible = false

func _on_particles_finished() -> void:
	queue_free()
