extends Area2D

var speed = 500

func physics_process(delta):
	position += transform.x*speed * delta
	
func on_body_entered(body):
	if body.is_in_group("enemies"):
		body.take_damage(5)
		queue_free()
