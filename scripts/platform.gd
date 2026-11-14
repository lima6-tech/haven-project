extends AnimatableBody2D

@export var pointA: float = 10.0   # Left boundary
@export var pointB: float = 100.0  # Right boundary
@export var speed: float = 100.0

var direction: int = 1
var length: int = 32

func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta

	var half_length = length / 2

	if position.x + (length / 2) >= pointB: #right edge
		position.x = pointB - (length / 2)  # Prevents overshooting and getting stuck
		direction = -1
		print("flip b")
	elif position.x - (length / 2) <= pointA: #left edge
		position.x = pointA + (length / 2)
		direction = 1
		
		print("flip a")
