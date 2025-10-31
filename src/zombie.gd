extends RigidBody3D
class_name Zombie

const kill_speed := 10.0
const attack_range := 3.0
const cull_dist := 70.0
const walk_speed := 4.0
const damage := 5

@export var gore: PackedScene

enum ZombieState {
	CHASE,
	ATTACK,
}

var state := ZombieState.CHASE

func _ready() -> void:
	Globals.zombie_count += 1
	start_chase()

	# Disable audio from this zombie if there are too many

func _physics_process(delta: float) -> void:
	var d = Globals.player.position - position

	if d.length() > cull_dist:
		Globals.zombie_count -= 1
		queue_free()

	var angle = atan2(d.x, d.z)
	rotation.y = angle

	if state == ZombieState.CHASE:
		linear_velocity = d.normalized() * walk_speed

		if randf() < 0.005 and not $Moan.playing:
			$Moan.play()

		if d.length() < attack_range: start_attack()

	if state == ZombieState.ATTACK:
		if d.length() > attack_range: start_chase()

		if $Timer.is_stopped(): $Timer.start()

func die() -> void:
	Globals.zombie_count -= 1
	Globals.score += 1

	# Spawn gore
	var new_gore = gore.instantiate()
	new_gore.position = position
	get_parent().add_child(new_gore)

	queue_free()

func start_attack() -> void:
	state = ZombieState.ATTACK
	$Model/AnimationPlayer.play("Armature|mixamo_com|Layer0")

func start_chase() -> void:
	state = ZombieState.CHASE
	$Model/AnimationPlayer.play("Armature_001|mixamo_com|Layer0")

func check_attack() -> void:
	if $RayCast.get_collider() == Globals.player:
		Globals.player.get_node("ImpactSound").play()

		Globals.player.health -= damage
