extends CPUParticles3D

func _ready() -> void:
	emitting = true

func on_finished() -> void:
	queue_free()
