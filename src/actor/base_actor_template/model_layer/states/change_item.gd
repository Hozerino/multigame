extends ActorState
class_name ChangeItem

var change_to_item: PackedScene

func _state_transition_logic(input : InputData) -> String:
	if execution_time() <= MINIMUM_DURATION:
		return ""
	return best_affordable_state(input)

func _enter(input_data: InputData):
	controller.velocity = Vector3.ZERO

	# TODO criar um model.inventory_service
	if input_data.user_interface.has("hotbar_1"):
		change_to_item = preload("res://src/hand_items/firearm/assault_rifle.tscn")
	elif input_data.user_interface.has("hotbar_2"):
		change_to_item = preload("res://src/hand_items/melee/sword.tscn")
	elif input_data.user_interface.has("hotbar_3"):
		change_to_item = preload("res://src/hand_items/firearm/revolver.tscn")

func _update(input: InputData, delta: float):
	pass

func _exit():
	model.combat_service.equip(change_to_item.instantiate(), true)
