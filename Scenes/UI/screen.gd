extends SubViewportContainer

@onready var main = get_tree().get_first_node_in_group("Main")
var layer:
	set(value):
		layer = value
		$Screen/CameraController.layer = value
var for_player := false
var debug := false
var start_follow: Car
var follow: Car
var follow_index: int
var font_size := 64:
	set(value):
		font_size = value
		$Screen/HUD/Speed.label_settings.font_size = value

func on_main_set_up() -> void:
	start_follow = follow
	layer = follow_index
	follow.screen = self
	follow.port = $Screen
	$Screen/HUD.set_up(follow)
	$Screen/HUD.debug = debug
	$Screen/CameraController.set_up(follow)
	follow.connect("finish", on_finish)
	for_player = not follow.is_ai

func set_target(racer: Car) -> void:
	follow_index = main.racers.find(racer)
	follow = racer
	#$Screen/HUD.set_up(follow)
	await $Screen/CameraController.set_up(follow)
	$Screen/CameraController.snap_to_target()

func set_environment(environment) -> void:
	$Screen/CameraController.cam.environment = environment

func on_finish(_car: Car) -> void:
	$Screen/HUD.visible = false
	if not for_player:
		return
	await get_tree().create_timer(1.0).timeout
	$Screen/Spectator.visible = true
	$Screen/Spectator/VBox/HBox/Left.connect("pressed", spectate_prev)
	$Screen/Spectator/VBox/HBox/Right.connect("pressed", spectate_next)

func spectate_prev() -> void:
	spectate_change(-1)

func spectate_next(_i = 0) -> void:
	spectate_change(1)

func spectate_change(dir: int) -> void:
	var f = follow
	var f_index = main.racers.find(f)
	var index = f_index
	main.get_node("Placements").visible = false
	set_process(true)
	if follow.is_connected("finish", spectate_next):
		follow.disconnect("finish", spectate_next)
	var i = 0
	while main.racers[index].finished or i == 0:
		index += dir
		index = index % len(main.racers)
		print(index)
		if main.finished == main.num_racers:
			$Screen/Spectator.visible = false
			main.get_node("Placements").visible = true
			set_process(false)
			break
		i += 1
	follow = main.racers[index]
	follow.connect("finish", spectate_next)
	$Screen/Spectator/VBox/HBox/Name.text = follow.name
	set_target(follow)
