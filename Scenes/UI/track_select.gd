extends Control

@onready var main = get_tree().get_first_node_in_group("Main")
@onready var screen := $SubViewportContainer/SubViewport
@onready var arm := $SubViewportContainer/SubViewport/SpringArm3D
@onready var cam := $SubViewportContainer/SubViewport/SpringArm3D/Camera3D

var selected := 0
var tracks := []
var names := []
var previews := []

func _ready() -> void:
	add_tracks()

func _process(delta: float) -> void:
	arm.position = previews[selected]
	arm.rotate_y(0.25 * delta)

func add_tracks():
	for scene in main.track_scenes.values():
		var track = scene.instantiate()
		screen.add_child(track)
		tracks.append(track)
		previews.append(track.get_node("PreviewPos").position)
		names.append(track.name)
	update()

func update() -> void:
	if not is_node_ready():
		return
	for track in tracks:
		track.visible = false
	tracks[selected].visible = true
	cam.environment = tracks[selected].environment
	$Label.text = names[selected].insert(5, " ")

func _on_left_pressed() -> void:
	if selected > 0:
		selected -= 1
	else:
		selected = len(tracks) - 1
	update()

func _on_right_pressed() -> void:
	if selected < len(tracks) - 1:
		selected += 1
	else:
		selected = 0
	update()

func _on_select_pressed() -> void:
	main.select_track(names[selected])

func _on_visibility_changed() -> void:
	if visible:
		update()
	set_process(visible)

func free_tracks() -> void:
	for track in tracks:
		track.queue_free()
	tracks = []
	previews = []
