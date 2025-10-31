extends Node3D

@export var zombie: PackedScene

const max_zombies = 150

const range_min = 20.0
const range_max = 50.0

const timer_min = 1.0
const timer_max = 30.0

func _ready() -> void:
	$Timer.start( randf_range(timer_min, timer_max) )

func _process(delta: float) -> void:
	if not $RayCast.is_colliding(): queue_free()
	if $Timer.is_stopped(): $Timer.start( randf_range(timer_min, timer_max) )

func spawn_zombie() -> void:
	# If the spawner is too close or too far then skip spawning
	var dist = position.distance_to(Globals.player.position)
	if dist < range_min or dist > range_max: return

	# If there are too many zombie skip
	if Globals.zombie_count >= max_zombies: return

	# Spawn a zombie
	var new_zombie = zombie.instantiate()
	new_zombie.position = position + Vector3(0,1,0)
	get_parent().add_child(new_zombie)
