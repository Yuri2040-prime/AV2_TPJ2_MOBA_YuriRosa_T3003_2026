extends Node3D

@onready var camera = $Player/CameraPivot/Camera3D
@onready var player = $Player
@onready var ground_mesh = $Ground/CSGBox3D
var zombie_scene = preload("res://zombie.tscn")
var projectile_scene = preload("res://projectile.tscn")
var marker_scene = preload("res://target_marker.tscn")

var last_click_time = 0.0
var double_click_time = 0.3
var current_marker = null
var holding_left_click = false
var mat

func _ready():
	mat = ground_mesh.material
	mat.emission_enabled = true

	mat.albedo_color = Color(0.2, 0.8, 0.2)
	mat.emission = Color(0, 0, 0)

	player.reached_target.connect(_on_player_reached_target)

	# 🔥 spawn inicial imediato
	for i in range(5):
		spawn_zombie()

	# 🔥 start spawn contínuo
	start_spawning()

func start_spawning():
	while true:
		spawn_zombie()
		await get_tree().create_timer(3.0).timeout

func _process(_delta):

	# 🎯 MOVIMENTO SEGURANDO CLIQUE
	if holding_left_click:
		var pos = get_mouse_position()
		if pos:
			player.target_position = pos

			if current_marker == null:
				current_marker = marker_scene.instantiate()
				add_child(current_marker)

			current_marker.global_position = pos + Vector3(0, 0.1, 0)

	# 🎨 EFEITO VISUAL DO MAPA
	var cor = Color(randf(), randf(), randf())
	mat.albedo_color = cor
	mat.emission = cor

func get_mouse_position():
	var mouse_pos = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_dir = camera.project_ray_normal(mouse_pos)

	var space = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_dir * 1000
	)

	var result = space.intersect_ray(query)

	if result:
		return result.position

	return null

# 🔥 REMOVE MARCADOR quando chega
func _on_player_reached_target():
	if player:
		player.running = false

	if current_marker:
		current_marker.queue_free()

# 🔥 INPUT (CLIQUE ESQUERDO + DIREITO)
func _input(event):
	if event is InputEventMouseButton:

		# 🟢 CLIQUE ESQUERDO (MOVIMENTO)
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			var current_time = Time.get_ticks_msec() / 1000.0
			var is_double_click = current_time - last_click_time < double_click_time
			last_click_time = current_time

			holding_left_click = true

			var mouse_pos = get_mouse_position()

			if mouse_pos:
				player.target_position = mouse_pos
				spawn_marker(mouse_pos)
				player.running = is_double_click

		# 🟡 SOLTAR BOTÃO ESQUERDO
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			holding_left_click = false

			if current_marker:
				current_marker.queue_free()

		# 🔴 CLIQUE DIREITO (PROJÉTIL)
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:

			var mouse_pos = get_mouse_position()

			if mouse_pos:
				spawn_projectile(mouse_pos)

# 🔥 MARCADOR
func spawn_marker(pos):
	if current_marker:
		current_marker.queue_free()

	current_marker = marker_scene.instantiate()
	add_child(current_marker)

	current_marker.global_position = pos
	current_marker.global_position.y += 0.1

# 🔥 PROJÉTIL
func spawn_projectile(target_pos):
	var proj = projectile_scene.instantiate()
	add_child(proj)

	proj.global_position = player.global_position + Vector3(0, 1, 0)

	proj.target_position = target_pos  # 🔥 ESSENCIAL

func spawn_zombie():
	var zombie = zombie_scene.instantiate()
	add_child(zombie)

	var x = randf_range(-25, 25)
	var z = randf_range(-25, 25)

	zombie.global_position = Vector3(x, 0.9, z)
