extends CanvasLayer

@onready var text_label: Label = $Control/Text

var typewriter: Typewriter
var lines: Array[String]
var line_index: int = 0
var dialogue_active: bool = false

signal dialogue_finished

func _ready() -> void:
	self.layer = 10

	# creates a typewriter and connects the label and when it finishes typing signal
	typewriter = Typewriter.new()
	add_child(typewriter)
	typewriter.setup(text_label)
	typewriter.typing_finished.connect(_on_line_finished)

	dialogue_active = false
	$Control.visible = false

	start_dialogue(["Hello there!", "Testing line two.", "Final line!"])

	#dialog_shown_y = $Control.position.y
	#dialog_hidden_y = dialog_shown_y + 300.0

func start_dialogue(dialogue_lines: Array[String]) -> void:
	if dialogue_lines.is_empty():
		print("empty dialogue")
		dialogue_finished.emit()
		return

	lines = dialogue_lines
	line_index = 0
	dialogue_active = true
	$Control.visible = true
	display_current_line()

func display_current_line() -> void:
	if line_index >= lines.size():
		dialogue_active = false
		$Control.visible = false
		print("finished dialgoue")
		dialogue_finished.emit()
		return

	typewriter.start_typing(lines[line_index])

func _on_line_finished() -> void:
	# activate indicator?

	line_index += 1

func _process(delta: float) -> void:
	if dialogue_active == false: return
	
	if Input.is_action_just_pressed("press_down"):
		if typewriter.is_typing:
			print("typing") 
			# here add dialogue skipping
		else:
			display_current_line()
