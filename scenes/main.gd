# Main.gd
extends Node2D

@export var enemy_scene: PackedScene

# --- Node References ---
@onready var path_left = $PathLeft
@onready var path_right = $PathRight
@onready var path_center = $PathCenter
@onready var spawn_timer = $SpawnTimer
@onready var wave_delay_timer = $WaveDelayTimer

# --- Wave Management ---
var current_wave = 0
var enemies_left_to_spawn = 0
# This array holds the paths that are currently active for spawning
var active_spawn_paths = []

func _ready():
	# Connect the timer signals to our functions
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	wave_delay_timer.timeout.connect(start_next_wave)
	
	# Start the first wave immediately
	start_next_wave()

func start_next_wave():
	current_wave += 1
	print("Starting Wave ", current_wave)
	
	# --- CONFIGURE THE WAVE ---
	# This is where you define how each wave behaves.
	match current_wave:
		1:
			enemies_left_to_spawn = 10 # 10 enemies this wave
			spawn_timer.wait_time = 1.5 # Spawn one every 1.5 seconds
			
			# WAVE 1 LOGIC: Start with only left and right paths
			active_spawn_paths = [path_left, path_right]
			
			# After 5 seconds, add the center path to the attack
			var center_path_timer = get_tree().create_timer(5.0)
			center_path_timer.timeout.connect(enable_center_path)
			
		2:
			enemies_left_to_spawn = 20
			spawn_timer.wait_time = 1.0
			# In wave 2, all paths are active from the start
			active_spawn_paths = [path_left, path_right, path_center]
			
		_:
			# For any later waves, just make them harder
			enemies_left_to_spawn = 20 + (current_wave * 5)
			spawn_timer.wait_time = max(0.2, 1.0 - (current_wave * 0.1))
			active_spawn_paths = [path_left, path_right, path_center]

	# Start spawning enemies for the configured wave
	spawn_timer.start()

func _on_spawn_timer_timeout():
	if enemies_left_to_spawn <= 0:
		spawn_timer.stop()
		# All enemies for this wave are spawned. Wait for the next wave.
		print("Wave ", current_wave, " complete. Waiting for next wave...")
		wave_delay_timer.start(10.0) # 10 second delay until next wave
		return

	# If we are here, there are still enemies to spawn.
	enemies_left_to_spawn -= 1
	
	# Pick a random path from the currently active ones
	if active_spawn_paths.is_empty():
		return # Safety check
		
	var random_path = active_spawn_paths.pick_random()
	
	# Spawn the enemy
	var enemy = enemy_scene.instantiate()
	random_path.add_child(enemy)

func enable_center_path():
	print("THE CENTER PATH IS NOW ACTIVE!")
	if not path_center in active_spawn_paths:
		active_spawn_paths.append(path_center)
