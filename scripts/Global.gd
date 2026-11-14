extends Node

var level = 1 
var max_health = 3

func _finish_level() -> void:
	level += 1
	get_tree().change_scene_to_file("res://scenes/levels/" + str(Global.level) + ".tscn")
