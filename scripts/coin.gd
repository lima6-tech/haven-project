extends Area2D


func _on_body_entered(body):
	Global.coins += 1
	Hud.updateCoins()
	queue_free()
