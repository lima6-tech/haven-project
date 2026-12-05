extends CanvasLayer

const MUSIC_BUS := "Music"
const SFX_BUS := "SFX"
const PAUSED_MUSIC_DB := -20.0
const UNPAUSED_MUSIC_DB := -9.0

@export_group("SFX Textures")
@export var sfx_on_tex: Texture2D
@export var sfx_on_hover_tex: Texture2D
@export var sfx_off_tex: Texture2D
@export var sfx_off_hover_tex: Texture2D

@export_group("Music Textures")
@export var music_on_tex: Texture2D
@export var music_on_hover_tex: Texture2D
@export var music_off_tex: Texture2D
@export var music_off_hover_tex: Texture2D

@onready var music_button: TextureButton = $music_mute
@onready var sfx_button: TextureButton = $sfx_mute
@onready var resume_button: BaseButton = $Resume
@onready var settings_panel: Panel = $settingspanel
@onready var level_select_button: TextureButton = $level_select

var _music_bus_idx: int
var _sfx_bus_idx: int

func _ready() -> void:
	hide()
	$settingspanel.visible = false

	_music_bus_idx = AudioServer.get_bus_index(MUSIC_BUS)
	_sfx_bus_idx = AudioServer.get_bus_index(SFX_BUS)

	music_button.toggled.connect(_on_music_toggled)
	sfx_button.toggled.connect(_on_sfx_toggled)
	resume_button.pressed.connect(toggle_pause)
	if  Input.is_action_pressed("pause"):
		toggle_pause()

	_setup_hover_darken(resume_button)
	_setup_hover_darken(level_select_button)

	var hud_pause_btn := get_tree().get_first_node_in_group("pause") as BaseButton
	if hud_pause_btn:
		hud_pause_btn.pressed.connect(toggle_pause)

	_update_audio_ui()

func _setup_hover_darken(btn: TextureButton) -> void:
	btn.mouse_entered.connect(func(): btn.self_modulate = Color(0.75, 0.75, 0.75))
	btn.mouse_exited.connect(func(): btn.self_modulate = Color(1.0, 1.0, 1.0))

func toggle_pause() -> void:
	var is_paused := not get_tree().paused
	get_tree().paused = is_paused
	visible = is_paused
	# SFX.play("Click")

	if is_paused:
		print("paused")
		_update_audio_ui()
		AudioServer.set_bus_volume_db(_music_bus_idx, PAUSED_MUSIC_DB)
	else:
		AudioServer.set_bus_volume_db(_music_bus_idx, UNPAUSED_MUSIC_DB)

func _on_music_toggled(toggled_on: bool) -> void:
	# SFX.play("Click")
	AudioServer.set_bus_mute(_music_bus_idx, toggled_on)
	_update_music_icon(toggled_on)

func _on_sfx_toggled(toggled_on: bool) -> void:
	# SFX.play("Click")
	AudioServer.set_bus_mute(_sfx_bus_idx, toggled_on)
	_update_sfx_icon(toggled_on)

func _update_audio_ui() -> void:
	var music_muted := AudioServer.is_bus_mute(_music_bus_idx)
	music_button.set_pressed_no_signal(music_muted)
	_update_music_icon(music_muted)

	var sfx_muted := AudioServer.is_bus_mute(_sfx_bus_idx)
	sfx_button.set_pressed_no_signal(sfx_muted)
	_update_sfx_icon(sfx_muted)

func _update_music_icon(is_muted: bool) -> void:
	_apply_button_textures(
		music_button, is_muted,
		music_off_tex, music_off_hover_tex,
		music_on_tex, music_on_hover_tex
	)

func _update_sfx_icon(is_muted: bool) -> void:
	_apply_button_textures(
		sfx_button, is_muted,
		sfx_off_tex, sfx_off_hover_tex,
		sfx_on_tex, sfx_on_hover_tex
	)

func _apply_button_textures(
	btn: TextureButton, is_muted: bool,
	off_tex: Texture2D, off_hover: Texture2D,
	on_tex: Texture2D, on_hover: Texture2D
) -> void:
	var main_tex := off_tex if is_muted else on_tex
	var hover_tex := off_hover if is_muted else on_hover

	btn.texture_normal = main_tex
	btn.texture_pressed = main_tex
	btn.texture_hover = hover_tex

func _on_home_pressed() -> void:
	get_tree().paused = false

	await Fade.play("fade_out")
	self.visible = false

	get_tree().change_scene_to_file("res://scenes/menu/level_select.tscn")
	print(Global.current_level)

func _on_settingsbutton_pressed() -> void:
	settings_panel.visible = !settings_panel.visible

func _on_easy_pressed() -> void:
	Global.set_difficulty(5)
	settings_panel.visible = false

func _on_medium_pressed() -> void:
	Global.set_difficulty(3)
	settings_panel.visible = false

func _on_hard_pressed() -> void:
	Global.set_difficulty(1)
	settings_panel.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
