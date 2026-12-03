extends Track

@onready var mm_node := $Terrain/BGBuildings
@onready var mesh = $Terrain/Building.mesh
@onready var plane := $Terrain/Plane
var rng = RandomNumberGenerator

var min_d := 320
var max_d := 2000

func _ready() -> void:
	laps = 1
	ai_recover = [1, 2, 3, 4, 6, 6, 8, 9, 10, 12, 12, 14, 14, 15]
	super()
	mm_node.multimesh.instance_count = 0
	var bg_build = MultiMesh.new()
	bg_build.instance_count = 0
	bg_build.use_colors = true
	bg_build.transform_format = MultiMesh.TRANSFORM_3D
	bg_build.instance_count = 1500
	bg_build.mesh = mesh
	mm_node.multimesh = bg_build
	
	
	for i in range(bg_build.instance_count):
		var t := Transform3D(Basis(), Vector3.ZERO)
		var d := randf_range(min_d, max_d)
		var n_d := (d - min_d) / (max_d - min_d)
		var vec := Vector2(d,0).rotated(randf() * TAU)
		t.origin.x = vec.x
		t.origin.z = vec.y
		t.origin.y = -1.0
		var y_scale: float = randf_range(80 + 1150 * n_d**2, 120 + 1300 * n_d**2)
		var fat: float = randf_range(y_scale, y_scale + 20)
		t.basis.y = t.basis.y.normalized() * y_scale
		t.basis.x = t.basis.x.normalized() * fat
		t.basis.z = t.basis.z.normalized() * fat
		bg_build.set_instance_transform(i, t)
		
		var v_d := clampf(1.5 - n_d, 0.0, 0.9)
		var v := randf_range(v_d, v_d + 0.05)
		var color := Color.from_hsv(0.0, 0.0, v)
		bg_build.set_instance_color(i, color)
	
