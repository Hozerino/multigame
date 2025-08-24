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
		current_item.queue_free()

	current_item = new_item
	# TODO melhorar esse fix um dia
	if not current_item in self.get_children(): add_child(current_item)
	current_item.global_transform = global_transform
	current_item.holder = actor

func get_item() -> HoldableModel:
	return get_child(0)
