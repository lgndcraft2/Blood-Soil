# Enemy.gd
extends PathFollow2D

@export var speed: float = 75.0
var health: int = 10

func _process(delta: float) -> void:
	# Move along the parent Path2D
	set_progress(get_progress() + speed * delta)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
