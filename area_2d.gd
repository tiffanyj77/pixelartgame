extends Area2D

@export_file("*.tscn") var target_scene: String = "res://sewer.tscn"

var _player_in_range: bool = false
var _hint_label: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_hint_label()

func _build_hint_label() -> void:
	_hint_label = Label.new()
	_hint_label.text = "Talk to the NPC to get a key!"
	_hint_label.z_index = 100
	_hint_label.add_theme_font_size_override("font_size", 8)
	_hint_label.add_theme_color_override("font_color", Color.WHITE)
	_hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint_label.add_theme_constant_override("outline_size", 3)
	var sprite = get_node_or_null("Sprite2D")
	if sprite:
		_hint_label.position = sprite.position + Vector2(-60, -24)
	add_child(_hint_label)
	_hint_label.hide()

func _input(event: InputEvent) -> void:
	if not _player_in_range:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var sprite = $Sprite2D
			if sprite.get_rect().has_point(sprite.to_local(get_global_mouse_position())):
				var inv_ui = get_tree().current_scene.get_node_or_null("Inv_UI")
				if inv_ui and inv_ui.has_method("has_key") and inv_ui.has_key():
					_enter_sewer()
				else:
					_hint_label.show()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		_hint_label.hide()


func _enter_sewer() -> void:
	if target_scene.is_empty():
		push_warning("Target scene is empty on " + name)
		return
	get_tree().change_scene_to_file(target_scene)
