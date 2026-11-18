extends Area3D

signal triggered
var index := 0

func _on_body_entered(racer: Car) -> void:
	emit_signal("triggered", index, racer)
