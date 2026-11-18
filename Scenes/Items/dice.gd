extends Node3D

signal hit_racer
var direction := 0.0
var user: Car
var init_speed := 0.0
var base_speed := 20.0
var enabled := true
@onready var dice = [$Die, $Die2]

func _ready() -> void:
	var speed = clampf(init_speed, 0.0, 100.0) + base_speed
	var i := 0
	rotation.y = -direction
	for die in dice:
		var d := direction + (i * 0.2 - 0.1)
		die.linear_velocity.x = speed * sin(d)
		die.linear_velocity.z = -speed * cos(d)
		die.linear_velocity.y = 6.0
		die.angular_velocity.y = randf() * 5.0 - 2.5
		die.angular_velocity.x = randf() * 5.0 - 2.5
		i += 1

func _physics_process(delta: float) -> void:
	for die in dice:
		die.linear_velocity += die.get_gravity() * delta
		

func _on_hit(die: RigidBody3D, body: Node3D) -> void:
	if enabled and body != user:
		if body is Car:
			emit_signal("hit_racer", body)
			user.emit_signal("shot_success")
			body.get_hit()
			dice.erase(die)
			die.queue_free()

func _on_timer_timeout() -> void:
	queue_free()

func _on_die_body_entered(body: Node3D) -> void:
	_on_hit($Die, body)

func _on_die_2_body_entered(body: Node3D) -> void:
	_on_hit($Die2, body)
