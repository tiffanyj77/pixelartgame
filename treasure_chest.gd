extends Sprite2D

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not event.double_click:
		if get_rect().has_point(to_local(get_global_mouse_position())):
			var inv_ui = get_tree().current_scene.get_node_or_null("Inv_UI")
			if inv_ui and inv_ui.has_method("add_chest_slot"):
				inv_ui.add_chest_slot()
				queue_free()
