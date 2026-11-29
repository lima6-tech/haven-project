extends Node

var sounds: Dictionary = {
	"hurt": preload("res://assets/sounds/hurt.wav"),
	"collect": preload("res://assets/sounds/pickup.wav"),
	"click": preload("res://assets/sounds/click.wav"),
	"bounce": preload("res://assets/sounds/bounce.wav"),
	"slam": preload("res://assets/sounds/slam.wav"),
	"death": preload("res://assets/sounds/damage.mp3"),
	"main": preload("res://assets/music/Picture Paradox.wav")
}

var active_music_channels: Dictionary = {}

func _ready() -> void: #plays even when game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS

func play_music(sound_name: String, volume: float = 0.0) -> void:
	if not sounds.has(sound_name): return
	if active_music_channels.has(sound_name): return

	var player = AudioStreamPlayer.new()

	player.bus = "Music"
	player.stream = sounds[sound_name]
	player.volume_db = volume

	active_music_channels[sound_name] = player

	add_child(player)
	player.play()

func stop_music(sound_name: String) -> void:
	if not active_music_channels.has(sound_name): return

	active_music_channels.erase(sound_name)

func play_sfx(sound_name: String, volume: float = 0.0) -> void:
	if not sounds.has(sound_name): return

	var sfx = AudioStreamPlayer.new()
	
	sfx.bus = "SFX"
	sfx.stream = sounds[sound_name]
	sfx.volume_db = volume

	add_child(sfx)
	sfx.play()

	sfx.finished.connect(sfx.queue_free)
