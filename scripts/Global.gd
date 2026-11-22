extends Node

const TOTAL_LEVELS = 10
enum ButtonState { LOCKED, CURRENT, COMPLETED, COMPLETED_ACORN }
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
	if current_level > unlocked_level:
		unlocked_level = current_level
	get_tree().change_scene_to_file("res://scenes/levels/" + str(Global.level) + ".tscn")
	await Fade.play("fade_in")

func set_difficulty(heart_ammount: int) -> void:
	max_hearts = heart_ammount
	hearts = heart_ammount

func reset_progress() -> void:
	collected_levels.resize(TOTAL_LEVELS)
	collected_levels.fill(false)

func mark_level() -> void:
	collected_levels[current_level] = true

func is_level_collected(level_index: int) -> bool:
	if level_index >= 0 and level_index < collected_levels.size():
		return collected_levels[level_index]
	return false

func get_button_state(level_index: int) -> ButtonState:
	if unlocked_level < level_index:
		return ButtonState.LOCKED
	
	if collected_levels[level_index]  == true:
		return ButtonState.COMPLETED_ACORN
	elif unlocked_level >= level_index:
		return ButtonState.COMPLETED
		
	if current_level == level_index:
		return ButtonState.CURRENT
	
	return ButtonState.LOCKED
	
	
