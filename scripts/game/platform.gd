extends AnimatableBody2D

@export var speed: float = 100.0
@export var rect: ColorRect
@export var platform_width: float = 190.0
@export var platform_height: float = 32.0
@export var move_vertical: bool = false
@export var one_way: bool = false

var pointA: float
var pointB: float
var direction: int = 1

var half_width = platform_width / 2.0
var half_height = platform_height / 2.0

var moving: bool = true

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

	moving = false if one_way else true

func _physics_process(delta: float) -> void:
	if not moving: return

	var flip = false

	if move_vertical == false:
		global_position.x += speed * direction * delta

		# Check right edge
		if global_position.x + half_width >= pointB and direction == 1:
			global_position.x = pointB - half_width
			flip = true

		# Check left edge
		elif global_position.x - half_width <= pointA and direction == -1:
			global_position.x = pointA + half_width
			flip = true
	else:
		global_position.y += speed * direction * delta

		# Check right edge
		if global_position.y + half_height >= pointB and direction == 1:
			global_position.y = pointB - half_height
			flip = true

		# Check left edge
		elif global_position.y - half_height <= pointA and direction == -1:
			global_position.y = pointA + half_height
			flip = true

	if flip:
		direction *= -1

func _on_area_body_entered(body: Node2D) -> void:
	if body is Player and not moving:
		moving = true
