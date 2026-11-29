extends Node

var sounds: Dictionary = {
	"hurt": preload("res://assets/sounds/hurt.wav"),
	"collect": preload("res://assets/sounds/collect.mp3"),
	"click": preload("res://assets/sounds/click.wav"),
	"bounce": preload("res://assets/sounds/bounce.wav"),
	"slam": preload("res://assets/sounds/slam.wav"),
	"death": preload("res://assets/sounds/damage.mp3"),
# music
	"main": preload("res://assets/music/Picture Paradox.wav"),
	"title": preload("res://assets/music/Intro Theme.mp3"),
	"menu": preload("res://assets/music/Worldmap Theme.mp3"),
	"game": preload("res://assets/music/Grasslands Theme.mp3")
}

var active_music_channels: Dictionary = {}

var fade_tween: Tween

func _ready() -> void: #plays even when game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS

func play_music(sound_name: String, fade_duration: float = 0.0, volume_boost: float = 0.0) -> void:
	if not sounds.has(sound_name): 
		push_error("AudioManager: Sound name '" + sound_name + "' not found!")
		return

	# don't play if already playing
	if active_music_channels.has(sound_name): return

	# makes a new channel to keep the audio seperated
	var new_player = AudioStreamPlayer.new()
	new_player.bus = "Music"
	new_player.stream = sounds[sound_name]
	add_child(new_player)

	# if finished play again
	new_player.finished.connect(func(): 
		if is_instance_valid(new_player):
			new_player.play()
	)

	active_music_channels[sound_name] = new_player

	# if fade, use tween to reduce the music over time to the new volume
	if fade_duration > 0.0:
		new_player.volume_db = -40.0
		new_player.play()
		var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(new_player, "volume_db", volume_boost, fade_duration)
	else:
		new_player.volume_db = volume_boost
		new_player.play()

func stop_music(sound_name: String, fade_duration: float = 0.0) -> void:
	if not active_music_channels.has(sound_name): return

	var player = active_music_channels[sound_name]
	active_music_channels.erase(sound_name) 

	if fade_duration > 0.0:
		var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(player, "volume_db", -80.0, fade_duration)
		tween.tween_callback(player.queue_free)
	else:
		player.stop()
		player.queue_free()

func crossfade_to_music(sound_name: String, fade_duration: float = 2.0, volume_boost: float = 0.0) -> void:
	# get all the music dictionary and put it into an array
	var tracks_to_fade = active_music_channels.keys()

	for active_track in tracks_to_fade:
		# stop all of the channels that aren't the one fading in
		if active_track != sound_name:
			stop_music(active_track, fade_duration)

	play_music(sound_name, fade_duration, volume_boost)

func play_sfx(sound_name: String, volume: float = 0.0) -> void:
	if not sounds.has(sound_name): return

	var sfx = AudioStreamPlayer.new()
	
	sfx.bus = "SFX"
	sfx.stream = sounds[sound_name]
	sfx.volume_db = volume

	add_child(sfx)
	sfx.play()

	sfx.finished.connect(sfx.queue_free)
