extends CharacterBody3D

var speed = 2.5
var life = 10
var alive = true
var player = null
var can_attack = true
var attack_cooldown = 0.0

@onready var mesh = $CSGBox3D

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _physics_process(delta):
	if player == null or not is_instance_valid(player):
		return

	if attack_cooldown > 0:
		attack_cooldown -= delta

	if player == null:
		player = get_tree().get_first_node_in_group("Player")
		return

	var dir = (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()

	rotation.y = atan2(-dir.x, -dir.z)

	if global_position.distance_to(player.global_position) < 1.5:
		if attack_cooldown <= 0:
			player.take_damage(1)
			attack_cooldown = 1.0

func _on_attack_player():
	if player and can_attack:
		player.take_damage(1)
		can_attack = false
		await get_tree().create_timer(1.0).timeout
		can_attack = true

func take_damage(amount):
	print("☠️ TAKE_DAMAGE CHAMADO")
	life -= amount
	if life <= 0:
		queue_free()

func _on_area_3d_body_entered(body):
	print("ENTROU:", body.name)
	if body.is_in_group("Player"):
		player = body

func _on_area_3d_body_exited(body):
	if body == player:
		player = null
