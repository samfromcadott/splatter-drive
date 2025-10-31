extends Node3D

@export var zombie_spawner: PackedScene

const spawn_dist = 384.0

func _ready() -> void:
	pass
	$Roads.generate_maze() # Create the city maze
	make_spawners() # Create the zombie spawners

func _process(delta: float) -> void:
	if $Music.playing and not Globals.player.alive:
		$Music.stop()

	if Input.is_action_just_pressed("restart"):
		Globals.zombie_count = 0
		Globals.score = 0
		get_tree().reload_current_scene()

func make_spawners() -> void:
	for i in range(10000):
		var new_spawner = zombie_spawner.instantiate()
		new_spawner.position = Vector3( randf_range(0, spawn_dist), 0.0, randf_range(0, spawn_dist) )
		add_child(new_spawner)
