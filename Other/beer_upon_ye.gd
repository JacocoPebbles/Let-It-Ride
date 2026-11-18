extends Node3D

func _on_timer_timeout() -> void:
	$Label.visible = true
	$Car.get_node("BeerParticles").one_shot = false
	$Car.get_node("BeerParticles").emitting = true
	$Car.get_node("BeerParticles").amount = 1024
