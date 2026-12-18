extends Node

signal inventory_changed(inv: Resource)
signal inventory_toggled(is_open: bool)

@export var inv: Resource # Assign your Inv resource or create one in _ready()

var is_open: bool = false

func _ready() -> void:
	if inv == null and ResourceLoader.exists("res://inventory.tres"):
		inv = load("res://inventory.tres")

func toggle_inventory() -> void:
	is_open = not is_open
	inventory_toggled.emit(is_open)

func set_inventory_open(open: bool) -> void:
	if is_open == open:
		return
	is_open = open
	inventory_toggled.emit(is_open)

func add_item(item: Resource, amount: int = 1) -> bool:
	if inv == null or item == null or amount <= 0:
		return false

	var changed := false
	if inv.has_method("add_item"):
		changed = bool(inv.call("add_item", item, amount))
	elif "slots" in inv and inv.slots is Array:
		changed = _add_to_slots(inv.slots, item, amount)

	if changed:
		inventory_changed.emit(inv)
	return changed

func remove_item(item: Resource, amount: int = 1) -> bool:
	if inv == null or item == null or amount <= 0:
		return false

	var changed := false
	if inv.has_method("remove_item"):
		changed = bool(inv.call("remove_item", item, amount))
	elif "slots" in inv and inv.slots is Array:
		changed = _remove_from_slots(inv.slots, item, amount)

	if changed:
		inventory_changed.emit(inv)
	return changed

func notify_changed() -> void:
	inventory_changed.emit(inv)

func _add_to_slots(slots: Array, item: Resource, amount: int) -> bool:
	var remaining := amount

	# 1. Stack onto existing matching slots if stackable
	for slot in slots:
		if slot == null or remaining <= 0:
			continue
		if "item" in slot and slot.item == item:
			var max_stack := _get_max_stack(item)
			var current_amount := _get_slot_amount(slot)
			if max_stack > 1 and current_amount < max_stack:
				var add_here := mini(remaining, max_stack - current_amount)
				_set_slot_amount(slot, current_amount + add_here)
				remaining -= add_here

	# 2. Fill empty slots
	for slot in slots:
		if slot == null or remaining <= 0:
			continue
		if "item" in slot and slot.item == null:
			var max_stack := _get_max_stack(item)
			var put_here := mini(remaining, max_stack) if max_stack > 0 else remaining
			slot.item = item
			_set_slot_amount(slot, put_here)
			remaining -= put_here

	return remaining < amount

func _remove_from_slots(slots: Array, item: Resource, amount: int) -> bool:
	var remaining := amount

	for slot in slots:
		if slot == null or remaining <= 0:
			continue
		if "item" in slot and slot.item == item:
			var current_amount := _get_slot_amount(slot)
			var take_here := mini(remaining, current_amount)
			current_amount -= take_here
			remaining -= take_here
			if current_amount <= 0:
				_set_slot_amount(slot, 0)
				slot.item = null
			else:
				_set_slot_amount(slot, current_amount)

	return remaining < amount

func _get_max_stack(item: Resource) -> int:
	if "max_stack" in item:
		return int(item.max_stack)
	return 99

func _get_slot_amount(slot: Object) -> int:
	if "amount" in slot:
		return int(slot.amount)
	if "count" in slot:
		return int(slot.count)
	return 1

func _set_slot_amount(slot: Object, value: int) -> void:
	if "amount" in slot:
		slot.amount = value
	elif "count" in slot:
		slot.count = value
