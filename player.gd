extends CharacterBody3D

signal reached_target

var target_position = null
var speed = 5
var running = false
var life = 5
@onready var sphere = $CSGSphere3D

func _ready():
	add_to_group("Player")

func _physics_process(delta):
	# 🔥 intangibilidade ao correr (corrigido)
	if running:
		set_collision_layer_value(1, false)
		set_collision_mask_value(1, false)
	else:
		set_collision_layer_value(1, true)
		set_collision_mask_value(1, true)

	if target_position:
		var direction = (target_position - global_transform.origin).normalized()

		var current_speed = speed * 5 if running else speed
		velocity = direction * current_speed

		move_and_slide()
		var dir = direction
		rotation.y = atan2(-dir.x, -dir.z)

		# 🔥 ROTAÇÃO REALISTA (tipo bola de verdade)
		var radius = 0.5
		var distance = velocity.length() * delta
		var angle = distance / radius

		var axis = direction.cross(Vector3.UP).normalized()
		sphere.rotate(axis, angle)

		if global_transform.origin.distance_to(target_position) < 0.5:
			target_position = null
			velocity = Vector3.ZERO
			emit_signal("reached_target")

func take_damage(amount):
	life -= amount

	flash_red()

	if life <= 0:
		die()

func flash_red():
	var mat = sphere.material

	if mat:
		mat = mat.duplicate()
		sphere.material = mat

	mat.albedo_color = Color(1, 0, 0)

	await get_tree().create_timer(0.1).timeout

	# 🔥 volta cor normal
	mat.albedo_color = Color(1, 1, 1)

func die():
	set_physics_process(false)
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	call_deferred("_reload_scene")

func _reload_scene():
	get_tree().call_deferred("reload_current_scene")
