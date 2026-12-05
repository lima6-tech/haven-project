extends Control

@onready var label: Label = $Label
@onready var acorn_button: TextureButton = $acorn_button

func _ready() -> void:
	Audio.crossfade_to_music("menu")
	Hud.change_visible(false)
	update_acorn_label()
	await Fade.play("fade_in")

func update_acorn_label() -> void:
	label.text = str(Global.acorn_amount) + "/8"

	if Global.acorn_amount >= 8:
		acorn_button.disabled = false
		if Global.congrats_shown == false:
			Global.congrats_shown = true
			get_tree().change_scene_to_file("res://scenes/menu/acorn_congrats.tscn")
	else:
		acorn_button.disabled = true

func _on_acorn_button_pressed() -> void:
	if Global.acorn_amount >= 8:
		await Fade.play("fade_out")

		Global.acorn_found_this_run = false

		Hud.change_visible(true)

		get_tree().change_scene_to_file("res://scenes/levels/10.tscn")
		await Fade.play("fade_in")
