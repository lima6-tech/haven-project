extends CanvasLayer



@export var volume_on_tex: Texture2D
@export var volume_on_hover_tex: Texture2D
@export var volume_off_tex: Texture2D
@export var volume_off_hover_tex: Texture2D

@onready var mute_button = $Mute 
@onready var resume_button = $Resume

func _ready():
	hide() 

	mute_button.pressed.connect(_on_mute_toggled)
	resume_button.pressed.connect(toggle_pause)
	update_mute_icon()

	var hud_pause_btn = get_tree().get_first_node_in_group("pause")
	if hud_pause_btn:
		hud_pause_btn.pressed.connect(toggle_pause)

func toggle_pause():
	var new_pause_state = !get_tree().paused
	get_tree().paused = new_pause_state
	visible = new_pause_state
	#SFX.play("Click")

	if new_pause_state:
		update_mute_icon()

	var music_bus_index = AudioServer.get_bus_index("Music")
	if new_pause_state:
		AudioServer.set_bus_volume_db(music_bus_index, -20.0)
	else:
		AudioServer.set_bus_volume_db(music_bus_index, -9.0)

func _on_mute_toggled():
	#SFX.play("Click")
	var is_muted = mute_button.button_pressed 
	AudioServer.set_bus_mute(0, is_muted)
	
	if "is_muted" in Global:
		Global.is_muted = is_muted
		
	update_mute_icon()

func update_mute_icon() -> void:
	var is_muted = AudioServer.is_bus_mute(0)
	mute_button.button_pressed = is_muted

	if is_muted:
		mute_button.texture_normal = volume_off_tex
		mute_button.texture_pressed = volume_off_tex
		mute_button.texture_hover = volume_off_hover_tex
	else:
		mute_button.texture_normal = volume_on_tex
		mute_button.texture_pressed = volume_on_tex
		mute_button.texture_hover = volume_on_hover_tex

func _input(event):
	if event.is_action_pressed("pause"):
		#SFX.play("Click")
		toggle_pause()


func _on_home_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
	toggle_pause()
