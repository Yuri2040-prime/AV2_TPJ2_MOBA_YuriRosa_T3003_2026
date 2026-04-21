extends Node3D

@onready var player = $".."

@export var distance := 2.5
@export var height := 2.0

func _process(delta):
	var forward = -player.transform.basis.z
	forward.y = 0
	forward = forward.normalized()

	var target_pos = player.global_position - forward * distance
	target_pos.y += height

	global_position = global_position.lerp(target_pos, 10 * delta)
