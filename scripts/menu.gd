extends Control



func _on_playbutton_pressed() -> void:
	Global.level = 1
	get_tree().change_scene_to_file("res://scenes/levels/1.tscn")
	


func _on_settingsbutton_pressed() -> void:
	print("settings clicked	")
