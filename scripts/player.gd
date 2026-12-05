class_name Player
extends CharacterBody2D

const SPEED = 330.0
const ACCELERATION = 1200.0      # New: Smoothly increases up to max speed

const AIR_DRAG = 600.0           # A little bit of low friction so momentum carries across bounces
const JUMP_VELOCITY = -1040
const SLAM_BOUNCE_MULT = 1.25
const SLAM_VELOCITY = 1200
const GRAVITY = 2400

const DEATH_BOUNCE_VX = 220.0
const DEATH_BOUNCE_VY = -500.0

var death_phase: int = 0 # 0 = bouncing backwards, 1 = sinking through floor
var death_air_timer: float = 0.0

var can_move = true

enum state { JUMP, FALL, SLAM, DEAD, SLEEP, WIN }

@export var current_state: state = state.SLEEP

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer = $Timer
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var arrow = $Label

var victory_target: Vector2 = Vector2.ZERO
var has_landed_win: bool = false
var win_delay: float = 2.00
var pending_dialogue: Array[String] = []

func _ready() -> void:
	Global.hearts = Global.max_hearts
	Hud.update_hearts()
	animated_sprite.flip_h = true

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")

	if Input.is_action_just_pressed("press_down") and not is_on_floor():
		if current_state != state.DEAD and current_state != state.WIN:
			change_state(state.SLAM) #can slam at any time

	match current_state:
		state.JUMP:
			apply_gravity(delta)
			horizontal_movement(direction, delta)

			if velocity.y >= 0: #If the player stops going higher, fall
				change_state(state.FALL)
		state.FALL:
			apply_gravity(delta)
			horizontal_movement(direction, delta)

			if is_on_floor():
				bounce()
		state.SLAM:
			velocity.x = 0
			velocity.y = SLAM_VELOCITY
			if is_on_floor():
				bounce(SLAM_BOUNCE_MULT)
			elif is_on_wall(): #If the player slams onto the edge of a wall
				change_state(state.FALL)
		state.DEAD:
			apply_gravity(delta)
		state.SLEEP:
			apply_gravity(delta)

			apply_gravity(delta)
		state.WIN:
			if not has_landed_win:
				# Use constant gravity so the calculated arc lands dead-center on the marker
				velocity.y += GRAVITY * delta

				if velocity.y > 0.0 and is_on_floor():
					Audio.play_sfx("bounce")
					
					has_landed_win = true
					global_position.x = victory_target.x
					velocity = Vector2.ZERO
					await dialogue()
					Global._finish_level()
			else:
				velocity = Vector2.ZERO

	# Save horizontal speed before colliding so we can bounce off walls
	var pre_slide_vx := velocity.x

	move_and_slide()

	if is_on_wall() and current_state != state.SLAM:
		velocity.x = -pre_slide_vx * 0.8

	animate()

func horizontal_movement(direction: float, delta: float) -> void:
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false

	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, AIR_DRAG * delta)

func change_state(new_state: state) -> void:
	if current_state == new_state: return
	current_state = new_state

func apply_gravity(delta: float) -> void:
	if is_on_floor(): return

	var gravity_scale := 1.0

	if current_state != state.DEAD:
		if abs(velocity.y) < 150.0: #lower than a certain velocity
			gravity_scale = 0.6
		elif velocity.y > 0.0: #falling
			gravity_scale = 1.3

	velocity.y += GRAVITY * gravity_scale * delta

func bounce(multiplier: float = 1.0) -> void:
	if current_state == state.FALL:
		Audio.play_sfx("bounce")
	else:
		Audio.play_sfx("slam")
	velocity.y = JUMP_VELOCITY * multiplier
	change_state(state.JUMP)

func win_bounce(target_pos: Vector2, launch_vy: float, dialogue: Array[String]) -> void:
	if current_state in [state.SLEEP, state.WIN, state.DEAD]:
		return

	pending_dialogue = dialogue

	victory_target = target_pos
	has_landed_win = false

	var dx := target_pos.x - global_position.x
	var dy := target_pos.y - global_position.y

	# Ensure launch_vy is strong enough to arc above the marker even if the marker is higher than the flag
	var vy := launch_vy
	if dy < 0.0:
		var min_vy := -sqrt(2.0 * GRAVITY * (abs(dy) + 48.0))
		vy = min(vy, min_vy)

	# Solve y = vy*t + 0.5*g*t^2 for total flight time t
	var discriminant := maxf(0.0, vy * vy + 2.0 * GRAVITY * dy)
	var flight_time := (-vy + sqrt(discriminant)) / GRAVITY

	velocity.y = vy
	velocity.x = dx / flight_time if flight_time > 0.0 else 0.0

	if velocity.x > 0.0:
		animated_sprite.flip_h = false
	elif velocity.x < 0.0:
		animated_sprite.flip_h = true

	change_state(state.WIN)

func animate() -> void:
	match current_state:
		state.JUMP:
			animated_sprite.play("jump")
		state.FALL:
			animated_sprite.play("fall")
		state.SLAM:
			velocity.y = SLAM_VELOCITY
			animated_sprite.play("slam")
		state.DEAD:
			animated_sprite.play("die")
		state.SLEEP:
			animated_sprite.play("sleep")
		state.WIN:
			animated_sprite.play("idle")
	
	if current_state == state.SLEEP:
		arrow.visible = true
	else:
		arrow.visible = false

func _on_hit(body: Node2D) -> void:
	die()

func dialogue() -> void:
	var dialogue_box := get_tree().get_first_node_in_group("dialogue")
	print("dialogue")
	if dialogue_box != null and not pending_dialogue.is_empty():
		print("found")
		dialogue_box.start_dialogue(pending_dialogue)
		await dialogue_box.dialogue_finished
	else:
		await get_tree().create_timer(win_delay).timeout

func take_damage() -> void:
	if current_state == state.DEAD:
		return

	Global.hearts -= 1
	Hud.update_hearts()
	Audio.play_sfx("hurt")

	if Global.hearts <= 0:
		die()

func _on_timer_timeout() -> void:
	await Fade.play("fade_out")

	Engine.time_scale = 1
	get_tree().reload_current_scene()
	await Fade.play("fade_in")

func die() -> void:
	if current_state == state.DEAD:
		return

	change_state(state.DEAD)

	Audio.play_sfx("death")
	Audio.stop_music("game")
	collision.set_deferred("disabled", true)

	var knockback_dir := -1.0 if animated_sprite.flip_h else 1.0
	velocity = Vector2(knockback_dir * DEATH_BOUNCE_VX, DEATH_BOUNCE_VY)

	Engine.time_scale = 0.5

	timer.start()

func _unhandled_input(event: InputEvent) -> void:
	if current_state != state.SLEEP:
		return

	if event.is_pressed() and not event.is_echo():
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
			if event.is_action("pause"):
				return
			change_state(state.JUMP)
			Audio.crossfade_to_music("game")
