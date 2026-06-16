extends CharacterBody3D

@export var speed := 4.5
@export var chase_distance := 15.0
@export var tackle_distance := 1.8

@onready var player = get_node("../Player")
@onready var ball = get_node("../Ball")

func _physics_process(delta):
	if player == null or ball == null:
		return

	var target = ball.global_position
	var distance_to_ball = global_position.distance_to(ball.global_position)


	if distance_to_ball < chase_distance:
		move_towards(target)
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()

	tackle_ball()


func move_towards(target):
	var dir = (target - global_position)
	dir.y = 0

	if dir.length() > 0:
		dir = dir.normalized()

	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

func tackle_ball():
	var dist = global_position.distance_to(ball.global_position)

	if dist < tackle_distance:
		var goal = get_node("../GOAL2")

		var shoot_dir = goal.global_position - ball.global_position
		shoot_dir.y = 0
		shoot_dir = shoot_dir.normalized()

		ball.linear_velocity = Vector3.ZERO
		ball.apply_central_impulse(shoot_dir * 35.0)
