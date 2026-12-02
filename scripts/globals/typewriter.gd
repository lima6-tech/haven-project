extends Node
class_name Typewriter

signal typing_finished

@export var type_speed: float = 0.035

var target_label: Label
var full_text: String = ""
var is_typing: bool = false
var elapsed: float = 0.0

var is_character_voice: bool = false

var single_beep_player: AudioStreamPlayer

var voice_pool: Array[AudioStream] = [
	preload("res://assets/sounds/Voice/Voice1.wav"),
	preload("res://assets/sounds/Voice/Voice2.wav"),
	preload("res://assets/sounds/Voice/Voice3.wav"),
	preload("res://assets/sounds/Voice/Voice4.wav"),
	preload("res://assets/sounds/Voice/Voice5.wav"),
]

func _ready() -> void:
	# sets up a new Audio player to play sound effects.
	single_beep_player = AudioStreamPlayer.new()
	single_beep_player.bus = "SFX"
	add_child(single_beep_player)

func setup(label_node: Label):
	# gets the lable it is updating
	target_label = label_node

func start_typing(text_to_type: String):
	if not target_label:
		push_error("Typewriter error: Target label node not set up!")
		return

	# sets the full text it is going to type out 
	full_text = text_to_type
	# sets the label with the text type
	target_label.text = full_text
	# hides all characters of the text
	target_label.visible_characters = 0
	#resets variables
	is_typing = true
	elapsed = 0.0
	# starts process
	set_process(true)

func _process(delta):
	if not is_typing:
		set_process(false)
		return

	# increases the time
	elapsed += delta
	# sets the characters visible index to the time past (rounded)
	var target_char_index = int(elapsed / type_speed)

	# if the all characters have been typed, clean up and finished
	if target_char_index >= full_text.length():
		target_label.visible_characters = full_text.length()
		is_typing = false
		set_process(false)
		typing_finished.emit()
	else:
		while target_label.visible_characters < target_char_index:
					var current_char: String = full_text[target_label.visible_characters]
					target_label.visible_characters += 1
					if current_char != " " and current_char != "\n": #play sound if not empty
						_play_type_sound()

func _play_type_sound() -> void:
	if voice_pool.is_empty(): return
	single_beep_player.stop()
	single_beep_player.stream = voice_pool.pick_random()
	single_beep_player.play()

func skip_typing() -> bool:
	if not is_typing: return false

	# finish up everything (same as process above)
	is_typing = false
	set_process(false)
	target_label.visible_characters = full_text.length()

	# cut out sound
	if single_beep_player.playing:
		single_beep_player.stop()

	typing_finished.emit()
	return true
	
