extends Control

@onready var label: Label = $Label
@onready var acorn_button: TextureButton = $acorn_button

func _ready() -> void:
	Audio.crossfade_to_music("menu")
	Hud.change_visible(false)
	update_acorn_label()

func update_acorn_label() -> void:
	label.text = str(Global.acorn_amount) + "/10"

	if Global.acorn_amount >= 10:
		acorn_button.disabled = false
	else:
		acorn_button.disabled = true

func _on_acorn_button_pressed() -> void:
	if Global.acorn_amount >= 10:
		print("acorn button")
		pass
