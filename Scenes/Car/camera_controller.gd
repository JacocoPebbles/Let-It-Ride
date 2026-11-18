extends SpringArm3D

@onready var main := get_tree().get_first_node_in_group("Main")
@onready var end_pos: Node3D 
@onready var y_rot := 0.0
@onready var cam := $Camera3D
var target: Car
var mod = Vector3.UP
var layer:
	set(value):
		if layer:
			cam.set_cull_mask_value(layer, false)
		layer = value + 3
		cam.set_cull_mask_value(layer, true)

func _ready() -> void:
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	if not target.finished:
		var pos = target.position + mod - target.velocity/50.0
		position = position.move_toward(pos, (abs(target.speed) + 1) * 50.0 * delta)
		rotation.y = rotate_toward(rotation.y, -target.direction + y_rot, 5.0 * delta)
	else:
		position = position.move_toward(end_pos.position, 100.0 * delta)
		rotation = end_pos.rotation

func snap_to_target() -> void:
	if not target.finished:
		var pos = target.position + mod - target.velocity/50.0
		position = pos
		rotation.y = -target.direction + y_rot
	else:
		position = end_pos.position
		rotation = end_pos.rotation

func set_up(follow: Car) -> void:
	end_pos = main.track.get_node("EndCam")
	set_physics_process(true)
	target = follow
	position = target.position + mod
