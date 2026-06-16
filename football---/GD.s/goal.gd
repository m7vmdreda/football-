extends Area3D

@export var is_enemy_goal := false

@onready var ball = get_node("../Ball")
@onready var score_label = get_node("../CanvasLayer/Label")

func _on_body_entered(body):
	if body.name != "Ball":
		return

	var score = get_node("../score")

	if is_enemy_goal:
		score.player_score += 1

	else:
		score.enemy_score += 1


	score_label.text = str(score.player_score) + " - " + str(score.enemy_score)

	reset_ball()

func reset_ball():
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	ball.global_position = Vector3(0, 1, 5.863)

	var player = get_node("../Player")
	var enemy = get_node("../Enemy")

	player.global_position = Vector3(4.197, 1.148, 5.782)
	enemy.global_position = Vector3(-4.464, 1.104, 6.092)
