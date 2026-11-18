extends Node3D
class_name Track

var map_rid: RID
@onready var main = get_tree().get_first_node_in_group("Main")
@onready var light := $DirectionalLight3D

@onready var track := $Track
@onready var track_rid: RID = track.get_rid()
@onready var track_map_rid: RID = track.get_navigation_map()

@onready var boosts := $Boosts
@onready var boosts_rid: RID = boosts.get_rid()
@onready var boosts_map_rid: RID = boosts.get_navigation_map()

@onready var inoff := $InOffroad
@onready var inoff_rid: RID = inoff.get_rid()
@onready var inoff_map_rid: RID = inoff.get_navigation_map()

@onready var outoff := $OutOffroad
@onready var outoff_rid: RID = outoff.get_rid()
@onready var outoff_map_rid: RID = outoff.get_navigation_map()

@onready var oob := $OOB
@onready var oob_rid: RID = oob.get_rid()
@onready var oob_map_rid: RID = oob.get_navigation_map()

@onready var starts := $Starts.get_children()
@onready var checkpoints := $Checkpoints.get_children()
@onready var environment: Environment = $WorldEnvironment.environment
@onready var links := $Links
var laps := 3
var checks := []
var debug := false:
	set(value):
		debug = value
		for checkpoint in checkpoints:
			checkpoint.get_node("Box").visible = debug
var has_offroad := false
#recover[checkpoint] = path
var ai_recover := []

func _ready() -> void:
	if not main.playing:
		return
	
	for checkpoint in checkpoints:
		var pos := []
		for check in checkpoint.get_node("Checks").get_children():
			pos.append(check.global_position)
		checks.append(pos)

	map_rid = NavigationServer3D.map_create()
	
	track.enabled = true
	boosts.enabled = true
	inoff.enabled = true
	outoff.enabled = true
	oob.enabled = true
	
	NavigationServer3D.map_set_up(map_rid, Vector3.UP)
	NavigationServer3D.map_set_active(map_rid, true)
	NavigationServer3D.region_set_map(track_rid, map_rid)
	NavigationServer3D.region_set_map(boosts_rid, map_rid)
	NavigationServer3D.region_set_map(inoff_rid, map_rid)
	NavigationServer3D.region_set_map(outoff_rid, map_rid)
	NavigationServer3D.region_set_map(oob_rid, map_rid)
	
	main.set_race()
