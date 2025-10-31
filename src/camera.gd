extends Node3D

@export_range(0.0, 1.0) var mouse_sensitivity = 0.01
@export_range(0.0, 10.0) var joy_stick_sensitivity = 0.01
@export var tilt_limit = deg_to_rad(25)

var mouse_captured := false

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("mouse_capture"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mouse_captured = true

	if Input.is_action_just_pressed("mouse_release"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		mouse_captured = false

	# Mouse aim
	if event is InputEventMouseMotion:
		rotation.x += event.relative.y * mouse_sensitivity
		# Prevent the camera from rotating too far up or down.
		rotation.x = clampf(rotation.x, 0, tilt_limit)
		rotation.y += -event.relative.x * mouse_sensitivity

	# Joystick aim
	var look = Vector2(
		Input.get_action_strength("aim_right") - Input.get_action_strength("aim_left"),
		Input.get_action_strength("aim_down") - Input.get_action_strength("aim_up")
	).limit_length(1.0)
	rotation.x += look.y * mouse_sensitivity
	# Prevent the camera from rotating too far up or down.
	rotation.x = clampf(rotation.x, 0, tilt_limit)
	rotation.y += -look.x * mouse_sensitivity
