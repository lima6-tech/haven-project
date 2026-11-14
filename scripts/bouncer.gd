extends Enemy
class_name BouncerEnemy


func _ready() -> void:
	var direction = Vector2(randf(), randf())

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

	check_collisions()

func check_collisions() -> void:
	
