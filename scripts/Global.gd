extends Node

const TOTAL_LEVELS = 10
var current_level = 1 
var unlocked_level = 1

var collected_levels: Array[bool] = []

var max_hearts: int = 3
var hearts: int = 3

var coins = 0

func _ready() -> void:
	reset_progress()

func _finish_level() -> void:
	await Fade.play("fade_out")
	current_level += 1
	get_tree().change_scene_to_file("res://scenes/levels/" + str(Global.level) + ".tscn")
	await Fade.play("fade_in")

func set_difficulty(heart_ammount: int) -> void:
	max_hearts = heart_ammount
	hearts = heart_ammount

func reset_progress() -> void:
	collected_levels.resize(TOTAL_LEVELS)
	collected_levels.fill(false)

func mark_level(level_index: int) -> void:
	if level_index >= 0 and level_index < collected_levels.size():
		collected_levels[level_index] = true

func is_level_collected(level_index: int) -> bool:
	if level_index >= 0 and level_index < collected_levels.size():
		return collected_levels[level_index]
	return false
