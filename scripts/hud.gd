extends CanvasLayer

@onready var heart_1: AnimatedSprite2D = $Heart1
@onready var heart_2: AnimatedSprite2D = $Heart2
@onready var heart_3: AnimatedSprite2D = $Heart3

var current_health = 3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func updateHealth(health: int) -> void:
	#for i in Global.max_health:
		#if health >= i:

	
	if health >= 1: 
		heart_1.play("full") 
	else:
		heart_1.play("empty") 
	if health >= 2:
		heart_2.play("full") 
	else:
		heart_2.play("empty") 
	if health >= 3: 
		heart_3.play("full")
	else:
		heart_3.play("empty") 
