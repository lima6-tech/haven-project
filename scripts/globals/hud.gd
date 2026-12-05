extends CanvasLayer

@onready var heart_nodes: Array[AnimatedSprite2D] = [
	$Heart1,
	$Heart2,
	$Heart3,
	$Heart4,
	$Heart5
]
@onready var pause_button: TextureButton = $TextureButton

func _ready() -> void:
	self.visible = false
	pause_button.mouse_entered.connect(_on_texture_button_mouse_entered)
	pause_button.mouse_exited.connect(_on_texture_button_mouse_exited)
	update_hearts()

func update_hearts() -> void:
	for i in range(heart_nodes.size()):
		if i < Global.max_hearts:
			heart_nodes[i].visible = true
			if i < Global.hearts:
				heart_nodes[i].play("full")
			else:
				heart_nodes[i].play("empty")
		else:
			heart_nodes[i].visible = false

func change_visible(is_visible: bool) -> void:
	self.visible = is_visible
	pause_button.self_modulate = Color(1.0, 1.0, 1.0)


func _on_texture_button_mouse_entered() -> void:
	pause_button.self_modulate = Color(0.75, 0.75, 0.75)


func _on_texture_button_mouse_exited() -> void:
	pause_button.self_modulate = Color(1.0, 1.0, 1.0)
