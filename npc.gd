class_name NPC extends CharacterBody2D

@export var wander_distance: float = 100.0
var starting_position: Vector2

var cardinal_direction: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO
var move_speed: float = 50.0
var state: String = "idle"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D

@export var background: Sprite2D
# @export var boundary_margin: float = 8.0

@export var tilemap: TileMapLayer
@export var boundary_margin: float = 8.0

var map_bounds: Rect2

var move_timer: float = 0.0
var is_active: bool = false # Stays false until double-clicked

# ---------------------------------------------------------------------------
# Dialogue settings (tweak these in the Inspector, no code diving needed)
# ---------------------------------------------------------------------------
@export_group("Dialogue")
## Everything Chad says. Each entry is its own bubble, so press E to flip to the next one.
@export var dialogue_lines: Array[String] = [
	"Hi, my name is Chad. Nice to meet you!",
	"If you tap on me, I can give you a key for your inventory.",
	"If you tap on me again, you'll get a sword.",
	"If you tap on me more, I can give you unlimited apple juice!",
	"There's a pothole nearby that leads down into the sewer.",
	"I heard there's a treasure chest waiting down there. Good luck!"
]
## How close you gotta be to start chatting. Bigger number = Chad notices you from farther away.
@export var interact_radius: float = 32.0
## How fast the text types out. Lower = faster, 0 = whole line shows up instantly.
@export var typing_speed: float = 0.03
## How wide the bubble is. Wider = fewer lines, narrower = taller bubble.
@export var bubble_width: float = 100.0
## How high the bubble floats above Chad. More negative = higher. Bump it if it's clipping his head.
@export var bubble_bottom_offset: float = -22.0

# Dialogue state (basically keeping track of what's going on in the convo)
var player_in_range: bool = false
var is_talking: bool = false
var line_index: int = 0
var player_ref: Node2D
var typing_tween: Tween

# The bubble + hint UI. Built in code so you don't have to touch the scene at all
var bubble: PanelContainer
var dialogue_label: Label
var hint_label: Label


func _ready():
	starting_position = global_position
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer |= 16

	var tile_rect = tilemap.get_used_rect()
	var tile_size = Vector2(tilemap.tile_set.tile_size)

	var local_top_left = Vector2(tile_rect.position) * tile_size
	var local_bottom_right = Vector2(tile_rect.end) * tile_size

	var world_top_left = tilemap.to_global(local_top_left)
	var world_bottom_right = tilemap.to_global(local_bottom_right)

	map_bounds = Rect2(
		world_top_left.min(world_bottom_right),
		(world_bottom_right - world_top_left).abs()
	)

	_ensure_interact_action()
	_build_interaction_area()
	_build_bubble()
	_build_hint()

	updateAnimation()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if sprite_2d.get_rect().has_point(sprite_2d.to_local(get_global_mouse_position())):
			if event.double_click:
				if not is_active:
					is_active = true
					print(" activated")
			else:
				var inv_ui = get_tree().current_scene.get_node_or_null("Inv_UI")
				if inv_ui and inv_ui.has_method("add_key_slot"):
					var item_name: String = inv_ui.add_key_slot()
					_show_received_item_dialogue(item_name)


func _physics_process(delta):
	# If we're mid-convo or not activated yet, Chad stays still
	if is_talking or not is_active:
		velocity = Vector2.ZERO
		return

	move_timer -= delta

	# Every 1-3 seconds Chad decides where to wander next (or just stands there)
	if move_timer <= 0:
		choose_direction()
		move_timer = randf_range(1.0, 3.0)

	velocity = direction * move_speed

	var state_changed = set_State()
	var direction_changed = set_Direction()

	if state_changed || direction_changed:
		updateAnimation()

	var prev_pos := global_position
	move_and_slide()

	global_position = global_position.clamp(
		map_bounds.position - sprite_2d.position + Vector2.ONE * boundary_margin,
		map_bounds.end - sprite_2d.position - Vector2.ONE * boundary_margin
	)

	if direction != Vector2.ZERO and (is_on_wall() or global_position.distance_squared_to(prev_pos) < 0.01):
		direction = Vector2.ZERO
		velocity = Vector2.ZERO
		if set_State():
			updateAnimation()


func choose_direction():
	var directions = [
		Vector2.UP,
		Vector2.DOWN,
		Vector2.LEFT,
		Vector2.RIGHT,
		Vector2.ZERO
	]

	direction = directions.pick_random()

	# Leash so he doesn't wander off to another zip code
	if global_position.x >= starting_position.x + wander_distance:
		direction = Vector2.LEFT
	elif global_position.x <= starting_position.x - wander_distance:
		direction = Vector2.RIGHT

	if global_position.y >= starting_position.y + wander_distance:
		direction = Vector2.UP
	elif global_position.y <= starting_position.y - wander_distance:
		direction = Vector2.DOWN


func set_Direction() -> bool:
	var new_dir: Vector2 = cardinal_direction

	if direction == Vector2.ZERO:
		return false

	if abs(direction.x) > abs(direction.y):
		new_dir = Vector2.LEFT if direction.x < 0 else Vector2.RIGHT
	else:
		new_dir = Vector2.UP if direction.y < 0 else Vector2.DOWN

	if new_dir == cardinal_direction:
		return false

	cardinal_direction = new_dir
	return true


func set_State() -> bool:
	var new_state: String = "idle" if direction == Vector2.ZERO else "walk"

	if new_state == state:
		return false

	state = new_state
	return true


func updateAnimation() -> void:
	if state == "walk":
		# Walking, so play the walk animation
		animation_player.play("walk_" + AnimDirection())

	elif state == "idle":
		# Standing around, so stop animating
		animation_player.stop()

		# Freeze on the idle frame for whichever way he was last facing
		match cardinal_direction:
			Vector2.DOWN:
				sprite_2d.frame_coords = Vector2i(0, 0)
			Vector2.UP:
				sprite_2d.frame_coords = Vector2i(0, 3)
			Vector2.LEFT:
				sprite_2d.frame_coords = Vector2i(3, 4)
			Vector2.RIGHT:
				sprite_2d.frame_coords = Vector2i(3, 1)


func AnimDirection() -> String:
	if cardinal_direction == Vector2.UP:
		return "back"
	elif cardinal_direction == Vector2.DOWN:
		return "front"
	elif cardinal_direction == Vector2.LEFT:
		return "left"
	else:
		return "right"


# ===========================================================================
# DIALOGUE SYSTEM (where the talking magic happens)
# ===========================================================================

# Sets up an "interact" button (E) if the project doesn't have one yet.
# You can also add it yourself in Project Settings > Input Map if you'd rather.
func _ensure_interact_action() -> void:
	if InputMap.has_action("interact"):
		return
	InputMap.add_action("interact")
	var key_event := InputEventKey.new()
	key_event.physical_keycode = KEY_E
	InputMap.action_add_event("interact", key_event)


# Invisible circle around Chad that notices when you walk up to him
func _build_interaction_area() -> void:
	var area := Area2D.new()
	area.position = sprite_2d.position
	area.collision_layer = 0
	area.collision_mask = 16  # Same layer the Player lives on, otherwise it'll never see you

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = interact_radius
	shape.shape = circle
	area.add_child(shape)
	add_child(area)

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _build_bubble() -> void:
	bubble = PanelContainer.new()
	bubble.z_index = 100
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Classic white speech bubble: rounded corners, thin black outline
	var style := StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.border_color = Color.BLACK
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(4)
	bubble.add_theme_stylebox_override("panel", style)

	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.custom_minimum_size = Vector2(bubble_width, 0)
	dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_label.add_theme_font_size_override("font_size", 8)
	dialogue_label.add_theme_color_override("font_color", Color.BLACK)
	bubble.add_child(dialogue_label)

	# Re-center the bubble above Chad's head every time it changes size
	bubble.resized.connect(_reposition_bubble)
	add_child(bubble)
	bubble.hide()


# Little "[E] Talk" tip that pops up when you're close enough to chat
func _build_hint() -> void:
	hint_label = Label.new()
	hint_label.text = "[E] Talk"
	hint_label.z_index = 100
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label.add_theme_font_size_override("font_size", 8)
	hint_label.add_theme_color_override("font_color", Color.WHITE)
	hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	hint_label.add_theme_constant_override("outline_size", 3)
	add_child(hint_label)

	var label_size := hint_label.get_minimum_size()
	hint_label.position = sprite_2d.position + Vector2(
		roundf(-label_size.x / 2.0),
		bubble_bottom_offset - label_size.y
	)
	hint_label.hide()


func _reposition_bubble() -> void:
	bubble.position = sprite_2d.position + Vector2(
		roundf(-bubble.size.x / 2.0),
		roundf(bubble_bottom_offset - bubble.size.y)
	)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		player_ref = body
		if not is_talking:
			hint_label.show()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		hint_label.hide()
		# Walked away mid-sentence? Convo's over, no hard feelings
		if is_talking:
			_end_dialogue()


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_on_interact()


func _on_interact() -> void:
	_face_player()
	if not is_talking:
		_start_dialogue()
	elif typing_tween and typing_tween.is_running():
		# Still typing? Skip ahead and show the whole line
		typing_tween.kill()
		dialogue_label.visible_ratio = 1.0
	else:
		# Line's done, so move on to the next one, or close the bubble if that was it
		line_index += 1
		if line_index >= dialogue_lines.size():
			_end_dialogue()
		else:
			_show_line()


func _start_dialogue() -> void:
	if dialogue_lines.is_empty():
		return
	is_talking = true
	line_index = 0
	hint_label.hide()
	_face_player()
	bubble.show()
	_show_line()


func _show_line() -> void:
	var line: String = dialogue_lines[line_index]
	dialogue_label.text = line
	dialogue_label.visible_ratio = 0.0

	# Resize the bubble to fit this line, then put it back above his head
	bubble.reset_size()
	_reposition_bubble()

	# Typewriter effect so it feels like he's actually talking
	if typing_tween:
		typing_tween.kill()
	var duration: float = line.length() * typing_speed
	if duration <= 0.0:
		dialogue_label.visible_ratio = 1.0
		return
	typing_tween = create_tween()
	typing_tween.tween_property(dialogue_label, "visible_ratio", 1.0, duration)


func _show_received_item_dialogue(item_name: String) -> void:
	var msg := "You got apple juice!" if item_name == "apple juice" else "You got a " + item_name + "!"
	is_talking = true
	hint_label.hide()
	_face_player()
	bubble.show()
	dialogue_label.text = msg
	dialogue_label.visible_ratio = 1.0
	bubble.reset_size()
	_reposition_bubble()

func _end_dialogue() -> void:
	is_talking = false
	line_index = 0
	if typing_tween:
		typing_tween.kill()
	bubble.hide()
	move_timer = 0.5  # Chill for a sec before wandering off again
	if player_in_range:
		hint_label.show()


# Chad turns to look at you (manners) and switches to his idle pose
func _face_player() -> void:
	direction = Vector2.ZERO
	if player_ref:
		var diff := player_ref.global_position - sprite_2d.global_position
		if absf(diff.x) > absf(diff.y):
			cardinal_direction = Vector2.RIGHT if diff.x > 0 else Vector2.LEFT
		else:
			cardinal_direction = Vector2.DOWN if diff.y > 0 else Vector2.UP
	set_State()
	updateAnimation()
