class_name Player extends CharacterBody2D

static var spawn_position: Variant = null

var cardinal_direction : Vector2 = Vector2.DOWN
var direction : Vector2 = Vector2.ZERO
var move_speed : float = 100.0
var state : String = "idle"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready():
	if spawn_position != null:
		global_position = spawn_position
		spawn_position = null
	var tilemap = get_parent().get_node_or_null("TileMapLayer")
	var cam = get_node_or_null("Camera2D")
	if tilemap and cam:
		var tile_rect = tilemap.get_used_rect()
		var tile_size = Vector2(tilemap.tile_set.tile_size)
		var top_left = tilemap.to_global(Vector2(tile_rect.position) * tile_size)
		var bottom_right = tilemap.to_global(Vector2(tile_rect.end) * tile_size)
		var bounds = Rect2(top_left.min(bottom_right), (bottom_right - top_left).abs())

		for sprite_name in ["connecting_png", "town_png"]:
			var spr = get_parent().get_node_or_null(sprite_name) as Sprite2D
			if spr and spr.texture:
				var r = spr.get_rect()
				var s_top_left = spr.to_global(r.position)
				var s_bottom_right = spr.to_global(r.end)
				bounds = bounds.merge(Rect2(s_top_left.min(s_bottom_right), (s_bottom_right - s_top_left).abs()))

		cam.limit_left = int(bounds.position.x)
		cam.limit_top = int(bounds.position.y)
		cam.limit_right = int(bounds.end.x)
		cam.limit_bottom = int(bounds.end.y)
	elif cam:
		var bg = get_parent().get_node_or_null("Sprite2D") as Sprite2D
		if bg and bg.texture:
			var r = bg.get_rect()
			var top_left = bg.to_global(r.position)
			var bottom_right = bg.to_global(r.end)
			cam.limit_left = int(min(top_left.x, bottom_right.x))
			cam.limit_top = int(min(top_left.y, bottom_right.y))
			cam.limit_right = int(max(top_left.x, bottom_right.x))
			cam.limit_bottom = int(max(top_left.y, bottom_right.y))
	
func _process(delta):
	#use vectors for coordinates (x,y)
	direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	
	velocity = direction * move_speed #otherwise it would be really slow
	if set_State() == true || set_Direction() == true:
		updateAnimation()
	pass
func _physics_process(delta):
	move_and_slide()

func set_Direction() -> bool:
	var new_dir: Vector2 = cardinal_direction
	if direction == Vector2.ZERO:
		return false;
	
	if direction.y == 0:
		new_dir = Vector2.LEFT if direction.x < 0 else Vector2.RIGHT
	elif direction.x == 0:
		new_dir = Vector2.UP if direction.y < 0 else Vector2.DOWN
	
	if new_dir == cardinal_direction:
		return false
	
	cardinal_direction = new_dir
	return true

func set_State() -> bool:
	var new_state: String = "idle" if direction == Vector2.ZERO else "walk"
	if new_state == state :
		return false
	state = new_state
	return true

func updateAnimation() -> void:
	animation_player.play(state + "_" + AnimDirection())
	pass
	
func AnimDirection() -> String:
	if cardinal_direction == Vector2.UP:
		return "back"
	elif cardinal_direction == Vector2.DOWN:
		return "front"
	elif cardinal_direction == Vector2.LEFT:
		return "left"
	else:
		return "right"
		
	
	
