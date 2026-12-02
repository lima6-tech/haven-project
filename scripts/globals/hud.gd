extends CanvasLayer

@onready var heart_nodes: Array[AnimatedSprite2D] = [
	$Heart1,
	$Heart2,
	$Heart3,
	$Heart4,
	$Heart5
]

func _ready() -> void:
	self.visible = false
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
