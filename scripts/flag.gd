extends Node2D

@onready var area_2d: Area2D = $Area2D
@export var spring_velocity = -600

func _on_body_entered(body: Node2D) -> void:
	print("spring_enter")
	if body is Player:
		pass
