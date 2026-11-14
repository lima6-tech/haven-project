extends CharacterBody2D
class_name Enemy

@export var speed: float = 60.0
@export var health: int = 3
@export var recoil = 200
@export var recoil_timer_length = 0.1
#@export var gem_count: int = 1

var direction = Vector2.ZERO
var is_dead = false

var recoil_timer = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var ray_cast = $RayCast
@onready var killzone = $Killzone

signal monster_died

var player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float):
	if is_dead: return

	if recoil_timer > 0:
		recoil_timer -= delta
		velocity.x = move_toward(velocity.x, 0, 400 * delta)
		move_and_slide()
		return

	handle_behavior(delta)

	velocity = direction * speed

	move_and_slide()

func handle_behavior(_delta):
	pass 

func take_damage(amount: int, source_position: Vector2):
	if is_dead: return
	
	health -= 1
	flash_white()
	#spawn_hit_effects()
	#SFX.play("Damage")

	if player:
		var player_direction = source_position.direction_to(global_position)
		recoil_timer = recoil_timer_length
		velocity += Vector2(player_direction * recoil)

	if health <= 0:
		die(source_position)

func flash_white():
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color(10, 10, 10, 1), 0.05)
	tween.tween_property(animated_sprite, "modulate", Color(1, 1, 1, 1), 0.05)

func die(fling_dir: Vector2):
	is_dead = true
	velocity = fling_dir

	monster_died.emit()

	collision_layer = 0 
	collision_mask = 1 

	if animated_sprite.sprite_frames.has_animation("dead"):
		animated_sprite.play("dead")
		animated_sprite.stop()

	#spawn_gems()

	if killzone:
		killzone.set_deferred("monitoring", false)

#func spawn_gems():
	#if gem_scene:
		#for i in range(gem_count):
			#var gem = gem_scene.instantiate() 
#
			#get_parent().add_child(gem) 
			#gem.global_position = global_position
#
			#if gem is CharacterBody2D:
				#gem.is_popped = true 
				#gem.velocity = Vector2(randf_range(-50, 50), randf_range(-10, -50))

#func spawn_hit_effects():
	#var center_pos = global_position + Vector2(0, -12)
	#var sides = [-1, 1] 
	#for side in sides:
		#for i in range(2):
			#var slash = SLASH_SCENE.instantiate()
			#get_parent().add_child(slash)
			#
			#var offset = Vector2(side * randf_range(5, 12), randf_range(-8, 8))
			#slash.global_position = center_pos + offset
			#
			#if slash.has_method("setup_slash"):
				#slash.setup_slash(offset, Color.WHITE)
