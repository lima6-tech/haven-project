extends Enemy

@onready var area_2d: Area2D = $Area2D

@export var SLAM_BOUNCE_MULT = 1.25

func _init():
	speed = 80.0
	health = 3

func handle_behavior(_delta):
	if is_on_floor():
		if turn_at_ledges and not floor_raycast.is_colliding():
			_perform_flip()

	if is_on_wall() or ray_cast.is_colliding():
		_perform_flip()

	velocity.x = direction * speed
	animated_sprite.play("default")

func _on_body_entered(body: Node2D) -> void:
	print("enter")
	if body is Player:
		print("player")
		if body.current_state == body.state.SLAM:
			take_damage(1, body.position)
			body.current_state = body.state.JUMP
			body.velocity.y = body.JUMP_VELOCITY * SLAM_BOUNCE_MULT
		else:
			body.take_damage()
