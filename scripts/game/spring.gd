extends Node2D

@onready var area_2d: Area2D = $Area2D
@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@export var spring_velocity = 1.5

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if body.current_state == body.state.SLAM:
			body.change_state(body.state.JUMP)
			body.current_state = body.state.JUMP
			body.velocity.y = body.JUMP_VELOCITY * spring_velocity
			Audio.play_sfx("bounce")
			animation.play("bounce")

#func _physics_process(delta: float):
	#velocity.y += gravity * delta
#
	#move_and_slide()
