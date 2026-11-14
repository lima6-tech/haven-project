extends CharacterBody2D

@export var speed: float = 100.0
@export var stop_distance: float = 20.0

var player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
	player = get_tree().get_first_node_in_group("player")
	if not player:
		return

	var distance = global_position.distance_to(player.global_position)

	if distance > stop_distance:
		# Calculate normalized direction toward the player
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()

func trackPlayer(delta: float) -> void:
	var player = get_tree().get_first_in_group("player")
	var diff = abs(player.position.x - player.postion.x)
