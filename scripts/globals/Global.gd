extends Node

const TOTAL_LEVELS = 10

enum ButtonState { LOCKED, CURRENT, COMPLETED, COMPLETED_ACORN }

var current_level: int = 0
var unlocked_level: int = 0

var collected_acorns: Array[bool] = []
var acorn_found_this_run: bool = false  # Set to true when the player picks up the acorn in a level
var acorn_amount: int = 10

var max_hearts: int = 3
var hearts: int = 3

var congrats_shown: bool = false

const WAKE_ACTIONS: Array[StringName] = ["move_left", "move_right", "press_down"]

func _ready() -> void:
	reset_progress()

func reset_progress() -> void:
	current_level = 0
	unlocked_level = 0

	collected_acorns.resize(TOTAL_LEVELS)
	collected_acorns.fill(false)
	acorn_amount = 10

	congrats_shown = false

func set_difficulty(heart_amount: int) -> void:
	max_hearts = heart_amount
	hearts = heart_amount
	Hud.update_hearts()

func get_button_state(level_index: int) -> ButtonState:
	# prevent levels that are past the bounds
	if level_index < 0 or level_index >= TOTAL_LEVELS:
		return ButtonState.LOCKED

	if level_index < unlocked_level:
		if collected_acorns[level_index]:
			return ButtonState.COMPLETED_ACORN
		return ButtonState.COMPLETED

	if level_index == current_level:
		print("current", level_index)
		return ButtonState.CURRENT

	print("level locked")
	return ButtonState.LOCKED

func _finish_level() -> void:
	await Fade.play("fade_out")

	# Save the acorn for the level you just finished
	if acorn_found_this_run: 
		if current_level >= 0 and current_level < TOTAL_LEVELS:
			collected_acorns[current_level] = true
			acorn_amount += 1
			print("collected acorn set")

	acorn_found_this_run = false

	# Unlock the next level only if you just beat your furthest unlocked level
	unlocked_level = maxi(unlocked_level, current_level + 1)
	current_level = mini(current_level + 1, TOTAL_LEVELS - 1)

	get_tree().change_scene_to_file("res://scenes/menu/level_select.tscn")
