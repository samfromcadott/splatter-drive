extends VehicleBody3D
class_name Car

const STEER_SPEED = 2.5
const STEER_LIMIT = deg_to_rad(65)

var health := 100
var impact_threshold := 5.0
var impact_damage := 1.1
const kill_speed := 10.0
const zombie_slow_down := 1.0
var zombie_near := false
var alive := true

var start_time : int
var current_time : int

@export var engine_force_value := 40.0

var previous_speed := linear_velocity.length()

@onready var desired_engine_pitch: float = $EngineSound.pitch_scale

func _ready() -> void:
	$/root/Globals.player = self
	@warning_ignore("integer_division")
	start_time = Time.get_ticks_msec() / 1000

func _process(_delta: float) -> void:
	if alive:
		@warning_ignore("integer_division")
		current_time = Time.get_ticks_msec() / 1000 - start_time

	zombie_near = false

	# Update HUD
	$HUD/MarginContainer/Health.text = "HEALTH\n" + str(  max(health,0) )
	$HUD/MarginContainer/Score.text = "KILLS\n" + str(Globals.score)
	$HUD/MarginContainer/FPS.text = str( Engine.get_frames_per_second() )
	@warning_ignore("integer_division")
	$HUD/MarginContainer/TimeDisplay.text = "%02d:%02d" % [current_time / 60, current_time % 60]

	# Check if the player should die
	if alive and health <= 0:
		die()

	# Check for zombies in the NearZone
	# Kill them if you're going fast or push them out of the way
	for body in $NearZone.get_overlapping_bodies():
		if body is not Zombie: continue
		zombie_near = true

		if previous_speed > kill_speed:
			body.die()
			$ImpactSound.play()
			vibrate(0.5, 0.1)

			# Slow the player down a bit
			linear_velocity -= linear_velocity.normalized() * zombie_slow_down

func _physics_process(delta: float):
	# Engine sound simulation (not realistic, as this car script has no notion of gear or engine RPM).
	desired_engine_pitch = 0.05 + linear_velocity.length() / (engine_force_value * 0.5)
	# Change pitch smoothly to avoid abrupt change on collision.
	$EngineSound.pitch_scale = lerpf($EngineSound.pitch_scale, desired_engine_pitch, 0.2)

	# Check for a sudden change in speed
	var speed_change = abs(linear_velocity.length() - previous_speed)
	if speed_change > 1.0:
		$ImpactSound.play()
		vibrate(1.0, 1.0)

	# Impact damage
	if speed_change > impact_threshold and not zombie_near:
		health -= speed_change * impact_damage

	# Acceleration/decceleration
	if Input.is_action_pressed(&"move_forward") and alive:
		engine_force = engine_force_value * Input.get_action_strength(&"move_forward")
	else:
		engine_force = 0.0

	if Input.is_action_pressed(&"move_back") and alive:
		engine_force = -engine_force_value * Input.get_action_strength(&"move_back")

	var camera_angle = $CameraBase.rotation.y
	var car_angle = rotation.y

	# This prevents unexpected change of direction
	var steer_target = fposmod(camera_angle - car_angle, TAU)
	if steer_target > PI: steer_target = -abs(camera_angle - car_angle)

	# Clamp wheel turning
	steer_target = clampf(steer_target, -STEER_LIMIT, STEER_LIMIT)

	# Reverse steering
	if Input.is_action_pressed(&"move_back"): steer_target *= -1

	# Ease towards steering direction
	if alive:
		steering = move_toward(steering, steer_target, STEER_SPEED * delta)

	previous_speed = linear_velocity.length()

func die() -> void:
	alive = false
	$HUD/MarginContainer/DeathMessage.visible = true

func vibrate(strength: float, duration: float) -> void:
	Input.vibrate_handheld(duration * 1000)
	for joypad in Input.get_connected_joypads():
		Input.start_joy_vibration(joypad, 0.0, strength, duration)
