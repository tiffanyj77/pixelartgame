extends Sprite2D

var hp: int = 5
var _hint_label: Label

func _ready() -> void:
	_hint_label = Label.new()
	_hint_label.z_index = 100
	_hint_label.add_theme_font_size_override("font_size", 8)
	_hint_label.add_theme_color_override("font_color", Color.WHITE)
	_hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint_label.add_theme_constant_override("outline_size", 3)
	add_child(_hint_label)
	_hint_label.hide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not event.double_click:
		if get_rect().has_point(to_local(get_global_mouse_position())):
			var inv_ui = get_tree().current_scene.get_node_or_null("Inv_UI")
			if inv_ui and inv_ui.has_method("has_sword") and inv_ui.has_sword():
				hp -= 1
				if hp <= 0:
					queue_free()
				else:
					_show_hint("-1 hp")
			else:
				_show_hint("you cannot fight the slime without a sword")

func _show_hint(msg: String) -> void:
	_hint_label.text = msg
	_hint_label.reset_size()
	_hint_label.position = Vector2(roundf(-_hint_label.size.x / 2.0), -24)
	_hint_label.show()
