extends AnimatableBody2D

@export var speed: float = 100.0
@export var rect: ColorRect
@export var platform_width: float = 190.0
@export var platform_height: float = 32.0
@export var move_vertical: bool = false

var pointA: float
var pointB: float
var direction: int = 1

func _ready() -> void:
	if rect:
		if move_vertical == false:
			# Use global_position so parent hierarchy differences don't break the math
			pointA = rect.global_position.x
			# Use the ColorRect's actual width (rect.size.x) for the right boundary
			pointB = rect.global_position.x + rect.size.x
			rect.visible = false
		else:
			pointA = rect.global_position.y
			pointB = rect.global_position.y + rect.size.y
			rect.visible = false
	else:
		push_warning("ColorRect is not assigned to " + name)

func _physics_process(delta: float) -> void:
	if move_vertical == false:
		global_position.x += speed * direction * delta
		
		var half_width = platform_width / 2.0

		# Check right edge
		if global_position.x + half_width >= pointB and direction == 1:
			global_position.x = pointB - half_width
			direction = -1

		# Check left edge
		elif global_position.x - half_width <= pointA and direction == -1:
			global_position.x = pointA + half_width
			direction = 1
	else:
		global_position.y += speed * direction * delta
		
		var half_width = platform_height / 2.0

		# Check right edge
		if global_position.y + half_width >= pointB and direction == 1:
			global_position.y = pointB - half_width
			direction = -1

		# Check left edge
		elif global_position.y - half_width <= pointA and direction == -1:
			global_position.y = pointA + half_width
			direction = 1
