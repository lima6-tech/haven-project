extends CanvasLayer

@onready var heart_1: AnimatedSprite2D = $Heart1
@onready var heart_2: AnimatedSprite2D = $Heart2
@onready var heart_3: AnimatedSprite2D = $Heart3

@onready var label: Label = $Label

var current_health = 3

func updateHealth(health: int) -> void:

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

func updateCoins() -> void:
	label.text = str(Global.coins) + "/" + str(Global.total_coins)
