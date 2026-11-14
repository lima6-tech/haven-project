class_name Player
extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
var slam_velocity = 900
var GRAVITY = 800

enum state { JUMP, FALL, SLAM, DEAD }

@export var current_state: state = state.JUMP

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer = $Timer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")

	if Input.is_action_just_pressed("press_down") and not is_on_floor() and current_state != state.DEAD:
		change_state(state.SLAM) #can slam at any time

	match current_state:
		state.JUMP:
			apply_gravity(delta)
			horizontal_movement(direction)

			if velocity.y >= 0: #If the player stops going higher, fall
				change_state(state.FALL)
		state.FALL:
			apply_gravity(delta)
			horizontal_movement(direction)

			if is_on_floor():
				bounce()
		state.SLAM:
			velocity.x = 0
			velocity.y = slam_velocity
			# Floor/bounce check moved below move_and_slide() to check for breakable blocks
		state.DEAD:
			apply_gravity(delta)

	move_and_slide()

	# Check if the slam landed on a breakable block
	if current_state == state.SLAM and is_on_floor():
		var broke_block := false

		for i in get_slide_collision_count():
			var collision := get_slide_collision(i)
			var collider := collision.get_collider()

			# Normal y < -0.7 confirms the player landed on top of the block
			if collision.get_normal().y < -0.7 and collider.is_in_group("breakable"):
				collider.break_block()
				broke_block = true

		# Bounce only when hitting unbreakable ground
		if not broke_block:
			bounce()

	animate()

func horizontal_movement(direction: float) -> void:
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false

	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func change_state(new_state: state) -> void:
	if current_state == new_state: return
	current_state = new_state

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

func bounce() -> void:
	velocity.y = JUMP_VELOCITY
	change_state(state.JUMP)

func animate() -> void:
	match current_state:
		state.JUMP:
			animated_sprite.play("jump")
		state.FALL:
			animated_sprite.play("fall")
		state.SLAM:
			velocity.y = slam_velocity
			animated_sprite.play("slam")
		state.DEAD:
			animated_sprite.play("die")

func _on_hit(body: Node2D) -> void:
	die()

func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()

func die() -> void:
	change_state(state.DEAD)
	collision_shape_2d.queue_free()
	Engine.time_scale = 0.5
	timer.start()
