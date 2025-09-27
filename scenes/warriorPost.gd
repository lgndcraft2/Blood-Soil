extends Node2D 

@export var projectile_scene: PackedScene 
@onready var detection_range = $DetectionRange 
@onready var fire_rate_timer = $FireRateTimer 
var target = null 

func process(delta): 
	if not is_instance_valid(target): find_new_target() 
	if is_instance_valid(target): look_at(target.global_position) 
	
func find_new_target(): 
	var bodies = detection_range.get_overlapping_bodies() 
	target = null # Clear previous target 
	for body in bodies: 
		if body.is_in_group("enemies"): 
			target = body 
			return 
			
func _on_fire_rate_timer_timeout(): 
	if is_instance_valid(target): 
		fire() 
	else: find_new_target() 
	
func fire(): 
	if not projectile_scene: return 
	var p = projectile_scene.instantiate() 
	p.global_position = global_position 
	p.rotation = rotation 
	get_tree().get_root().add_child(p)
