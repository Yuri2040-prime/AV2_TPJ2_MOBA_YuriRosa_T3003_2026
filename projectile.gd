extends CharacterBody3D


var speed = 25.0
var gravity = -30.0
var target_position = Vector3.ZERO
var exploded = false

func _ready():
	print("🔥 PROJÉTIL SPAWNADO")

func _physics_process(delta):
	if exploded:
		return

	# gravidade (queda da parábola)
	velocity.y += gravity * delta

	# direção horizontal fixa até o alvo
	var dir = (target_position - global_position)
	dir.y = 0
	dir = dir.normalized()

	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

	move_and_slide()

	# rotação suave (MOBA feel)
	var target_y = atan2(-dir.x, -dir.z)
	var turn_speed = 10.0
	rotation.y = lerp_angle(rotation.y, target_y, turn_speed * delta)

	# explode ao chegar perto do alvo
	if global_position.distance_to(target_position) < 1.2:
		explode()

	# segurança caso caia no chão
	if is_on_floor():
		explode()

func _on_area_3d_body_entered(body):
	if exploded:
		return

	if body.is_in_group("Zombie"):
		body.take_damage(1)
		explode()

func explode():
	if exploded:
		return

	exploded = true

	print("💥 EXPLOSÃO ATIVADA")

	queue_free()
