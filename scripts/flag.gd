extends Node2D

@onready var area: Area2D = $Area2D
@export var spring_velocity = -600
@export var marker_2d: Marker2D
@export var flipped: bool = false

@export_multiline var end_dialogue: Array[String] = []

func _ready() -> void:
	$AnimatedSprite2D.flip_h = flipped

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		area.set_deferred("disabled", true)
		body.win_bounce(marker_2d.global_position, spring_velocity, end_dialogue)
		#Global._finish_level.call_deferred()
