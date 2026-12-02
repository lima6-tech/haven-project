extends Control

@onready var label: Label = $Label

func _ready() -> void:
	Audio.crossfade_to_music("menu")
	Hud.change_visible(false)
	update_acorn_label()

func update_acorn_label() -> void:
	label.text = str(Global.acorn_amount) + "/10"
