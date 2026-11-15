extends Node

var level = 1 
var max_health = 3
var coins = 0
var total_coins = 100

func _finish_level() -> void:
	await Fade.play("fade_out")
	level += 1
	get_tree().change_scene_to_file("res://scenes/levels/" + str(Global.level) + ".tscn")
	await Fade.play("fade_in")
