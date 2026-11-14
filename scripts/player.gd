class_name Player
extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -800.0

var slam_velocity = 1200
var GRAVITY = 1800

var max_health = 3
var health = 3
var healthchange = 0

enum state { JUMP, FALL, SLAM, DEAD }

@export var current_state: state = state.JUMP

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer = $Timer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	health = max_health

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
			if is_on_floor():
				bounce()
		state.DEAD:
			apply_gravity(delta)

	move_and_slide()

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

func gain_health() -> void:
	health += 1
	healthchange = 1
	Hud.updateHealth(health)
	#var container = get_tree().root.find_child("HeartsContainer", true, false)
	#if not container: return
	#for i in range(container.get_child_count()):
		#var heart = container.get_child(i)
		#heart.visible = i < max_health
		#heart.region_rect = full_heart_rect if i < current_health else empty_heart_rect
	
func take_damage() -> void:
	health -= 1
	healthchange = -1
	
	Hud.updateHealth(health)
	
	
	if health <= 0:
		die()
		


func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()

func die() -> void:
	change_state(state.DEAD)
	collision_shape_2d.queue_free()
	Engine.time_scale = 0.5
	timer.start()
