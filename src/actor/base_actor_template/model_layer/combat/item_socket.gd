extends Node3D
class_name ItemSocket

func has_item() -> bool:
	return get_child_count() > 0

func set_item(new_item: HoldableModel, actor: ActorModel):
	if not new_item:
		push_error("passed null item to set_item")
		return
	var current_item: HoldableModel = get_item()
	if current_item and current_item != new_item:
		push_error("Trying to set item on occupied socket, removing current item first")
		remove_item()

	current_item = new_item
	# TODO melhorar esse fix um dia
	if not current_item in self.get_children(): add_child(current_item)
	current_item.global_transform = global_transform
	current_item.set_holder(actor)

func get_item() -> HoldableModel:
	if get_child_count() > 0:
		if get_child_count() > 1:
			push_error("ItemSocket has more than one child, returning the first one")
		return get_child(0)

	return null

func remove_item() -> void:
	var current_item: HoldableModel = get_item()
	if current_item:
		current_item.free()
