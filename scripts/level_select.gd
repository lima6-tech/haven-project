extends Control

@onready var label: Label = $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Audio.crossfade_to_music("menu")
	update_acorn_label()

func update_acorn_label() -> void:
	label.text = str(Global.acorn_amount) + "/10"
