extends Control

func _ready() -> void:
	Hud.visible = false
	Parallax2d.visible = false

func _on_playbutton_pressed() -> void:
	Hud.visible = true
	Parallax2d.visible = true
	Global.level = 1
	get_tree().change_scene_to_file("res://scenes/levels/1.tscn")

func _on_settingsbutton_pressed() -> void:
	print("settings clicked")
