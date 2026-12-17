extends Area2D

@export_file("*.tscn") var target_scene: String = "res://sewer.tscn"

var _player_in_range: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	input_event.connect(_on_input_event)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not _player_in_range:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.double_click and event.pressed:
			_enter_sewer()

func _enter_sewer() -> void:
	if target_scene.is_empty():
		push_warning("Target scene is empty on " + name)
		return
	get_tree().change_scene_to_file(target_scene)
