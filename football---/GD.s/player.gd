extends CharacterBody3D

@export var walk_speed := 5.0
@export var sprint_speed := 9.0

@export var control_distance := 2.0
@export var control_strength := 1.0

@export var max_shot_power := 100.0
@export var charge_speed := 50.0

var shot_power := 0.0
var is_charging := false

@onready var camera = get_node("../Camera3D")
@onready var ball = get_node("../Ball")
@onready var shot_bar = get_node("../CanvasLayer/shotbar")

func _physics_process(delta):
	var current_speed = walk_speed

	if Input.is_action_pressed("sprint"):
		current_speed = sprint_speed

	var input_dir = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	var cam_forward = camera.global_transform.basis.z
	var cam_right = camera.global_transform.basis.x

	var direction = (cam_right * input_dir.x + cam_forward * input_dir.y)
	direction.y = 0

	if direction.length() > 0:
		direction = direction.normalized()

		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed

		var target_rotation = atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, 13.0 * delta)
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()

	dribble_ball()

	# ===== SHOOT CHARGE =====
	if Input.is_action_pressed("shoot"):
		is_charging = true

		shot_bar.visible = true

		var speed_multiplier = 1.0
		if Input.is_action_pressed("sprint"):
			speed_multiplier = 1.3

		shot_power += charge_speed * speed_multiplier * delta
		shot_power = clamp(shot_power, 0.0, max_shot_power)

		shot_bar.value = shot_power

	if Input.is_action_just_released("shoot"):
		kick_ball()

		shot_bar.visible = false
		shot_bar.value = 0

func dribble_ball():
	if ball == null:
		return

	var distance = global_position.distance_to(ball.global_position)

	if distance < control_distance:
		var forward = global_transform.basis.z

		var ball_offset = 1.3
		if Input.is_action_pressed("sprint"):
			ball_offset = 1.8

		var target_pos = global_position + forward * ball_offset
		target_pos.y = ball.global_position.y

		var follow_strength = 0.25
		if is_charging:
			follow_strength = 0.12

		ball.linear_velocity = ball.linear_velocity.lerp(Vector3.ZERO, 0.2)

		ball.global_position = ball.global_position.lerp(target_pos, follow_strength)

func kick_ball():
	if ball == null:
		return

	var distance = global_position.distance_to(ball.global_position)

	if distance > control_distance:
		return

	var forward = global_transform.basis.z

	var final_power = shot_power
	if Input.is_action_pressed("sprint"):
		final_power *= 1.25

	ball.linear_velocity = Vector3.ZERO
	ball.apply_central_impulse(forward * final_power)

	shot_power = 0.0
	is_charging = false
