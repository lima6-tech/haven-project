extends StaticBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("breakable")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func break_block(	) -> void:
	collision_shape.set_deferred("disabled", true)
	sprite.visible = false
	queue_free()
