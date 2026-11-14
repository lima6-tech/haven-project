extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var area: Area2D = $Area2D

func _ready() -> void:
	add_to_group("breakable")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func break_block() -> void:
	collision_shape.set_deferred("disabled", true)
	sprite.visible = false
	queue_free()

func _physics_process(delta: float):
	for body in area.get_overlapping_bodies():
		if body is Player:
			print("player")
			if body.current_state == body.state.SLAM:
				break_block()
