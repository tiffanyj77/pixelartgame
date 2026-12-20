extends Area2D

@export_file("*.tscn") var target_scene: String = "res://playground.tscn"
@export var return_position: Vector2 = Vector2(40, -425)

var _player_in_range: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player or body.is_in_group("player"):
		_player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player or body.is_in_group("player"):
		_player_in_range = false

func _input(event: InputEvent) -> void:
	if not _player_in_range:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
		var shape_node = get_node_or_null("CollisionShape2D")
		if shape_node and shape_node.shape is RectangleShape2D:
			var half_size: Vector2 = shape_node.shape.size / 2.0
			var rect := Rect2(-half_size, shape_node.shape.size)
			if rect.has_point(shape_node.to_local(get_global_mouse_position())):
				Player.spawn_position = return_position
				get_tree().call_deferred("change_scene_to_file", target_scene)
