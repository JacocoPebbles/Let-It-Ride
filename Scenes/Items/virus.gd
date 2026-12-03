extends Control

var screen_size: Vector2
var popup_scene := preload("res://Scenes/UI/pop_up.tscn")
var racer: Car
var remaining := 0:
	set(value):
		remaining = value
		if value <= 0:
			queue_free()

func pop_up(num: int) -> void:
	remaining = num
	racer.connect("finish", queue_free)
	var s: Vector2
	var positions := []
	for i in range(num):
		var p := popup_scene.instantiate()
		p.virus = self
		add_child(p)
		p.set_up()
		
		if i == 0:
			s = screen_size - p.size
		
		var flag := true
		while flag:
			flag = false
			p.position.x = randf() * s.x
			p.position.y = randf() * s.y
			for pos in positions:
				if pos.distance_to(p.position) < 75.0:
					flag = true
					break
		positions.append(p.position)
		await get_tree().create_timer(randf() / 5.0).timeout
