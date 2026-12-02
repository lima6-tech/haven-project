extends TextureButton

@export var level_index: int = 0  # 0 = Level 1, 9 = Level 10
@export_file("*.tscn") var level_scene_path: String

@export_group("State Textures")
@export var locked_texture: Texture2D
@export var current_texture: Texture2D
@export var completed_texture: Texture2D
@export var completed_acorn_texture: Texture2D

func _ready() -> void:
	pressed.connect(_on_pressed)
	update_visuals()

func update_visuals() -> void:
	var state := Global.get_button_state(level_index)

	match state:
		Global.ButtonState.LOCKED:
			disabled = true
			texture_normal = locked_texture

		Global.ButtonState.CURRENT:
			disabled = false
			texture_normal = current_texture

		Global.ButtonState.COMPLETED:
			disabled = false
			texture_normal = completed_texture

		Global.ButtonState.COMPLETED_ACORN:
			disabled = false
			texture_normal = completed_acorn_texture

func _on_pressed() -> void:
	await Fade.play("fade_out")

	Global.current_level = level_index
	Global.acorn_found_this_run = false

	Hud.change_visible(true)

	if level_scene_path != "":
		get_tree().change_scene_to_file("res://scenes/levels/" + str(level_index + 1) + ".tscn")

	await Fade.play("fade_in")
