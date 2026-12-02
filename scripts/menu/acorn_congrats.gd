extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_acorn_button_pressed() -> void:
	await Fade.play("fade_out")
	get_tree().change_scene_to_file("res://scenes/menu/level_select.tscn")
