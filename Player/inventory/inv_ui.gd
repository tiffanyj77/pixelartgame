extends Control

const INV_SLOT_SCENE = preload("res://Player/inventory/inv_ui_slot.tscn")
const KEY_TEXTURE = preload("res://Player/inventory/inventory item images/treasure_chest_key.png")
const SWORD_TEXTURE = preload("res://Player/inventory/inventory item images/sword.png")
const APPLE_JUICE_TEXTURE = preload("res://Player/inventory/inventory item images/inventory-apple-juice2.png")
const CHEST_TEXTURE = preload("res://Player/Sprites/treasure_chest.png")

static var collected_items: Array[Texture2D] = []

const SLOT_START = Vector2(12, 12)
const SLOT_STEP = Vector2(20, 20)
const SLOTS_PER_ROW = 13

var is_open = false
var slot_count = 0

func _ready():
	close()
	for item_texture in collected_items:
		_create_slot_visual(item_texture)
	
func _process(delta):
	if Input.is_action_just_pressed("i"):
		if is_open :
			close()
		else :
			open()

func open():
	_center_on_screen()
	visible = true;
	is_open = true;

func _center_on_screen():
	var screen_center = get_viewport().get_canvas_transform().affine_inverse() * (get_viewport_rect().size / 2.0)
	var bg = $NinePatchRect
	var bg_center_offset = bg.position + bg.size / 2.0
	global_position = screen_center - bg_center_offset
	
func close():
	visible = false;
	is_open = false;

func add_key_slot() -> String:
	var item_texture: Texture2D
	var item_name: String
	if not collected_items.has(KEY_TEXTURE):
		item_texture = KEY_TEXTURE
		item_name = "key"
	elif not collected_items.has(SWORD_TEXTURE):
		item_texture = SWORD_TEXTURE
		item_name = "sword"
	else:
		item_texture = APPLE_JUICE_TEXTURE
		item_name = "apple juice"
	_add_item_slot(item_texture)
	return item_name

func has_key() -> bool:
	return collected_items.has(KEY_TEXTURE)

func has_sword() -> bool:
	return collected_items.has(SWORD_TEXTURE)

func add_chest_slot():
	_add_item_slot(CHEST_TEXTURE)

func _add_item_slot(item_texture: Texture2D):
	collected_items.append(item_texture)
	_create_slot_visual(item_texture)

func _create_slot_visual(item_texture: Texture2D):
	var slot = INV_SLOT_SCENE.instantiate()
	var col = slot_count % SLOTS_PER_ROW
	var row = slot_count / SLOTS_PER_ROW
	slot.position = SLOT_START + Vector2(col, row) * SLOT_STEP
	$NinePatchRect.add_child(slot)

	var item_sprite = Sprite2D.new()
	item_sprite.texture = item_texture
	item_sprite.position = slot.size / 2.0
	if item_texture == APPLE_JUICE_TEXTURE:
		item_sprite.position.y += 1.0
	slot.add_child(item_sprite)

	slot_count += 1
