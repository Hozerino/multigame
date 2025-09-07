extends Node
class_name CombatService

@onready var model: ActorModel = $".."
@onready var model_stats: ActorModelStats = model.stats

@onready var right_hand_socket: ItemSocket = %RightHandSocket
@onready var left_hand_socket: ItemSocket = %LeftHandSocket

@onready var sockets: Dictionary = {
	"LEFT_HAND" : left_hand_socket,
	"RIGHT_HAND" : right_hand_socket
	}

func tick(input_data: InputData, delta: float) -> void:
	parse_input(input_data)
	update_character_ik()

func equip(weapon: HoldableModel, override: bool = false) -> bool:
	if not can_equip(weapon) and not override:
		push_error("Cannot equip weapon %s, slot occupied" % weapon.name)
		weapon.queue_free()
		return false

	var target_socket: ItemSocket = choose_hand(weapon)

	if weapon.SLOT == "BOTH_HANDS":
		right_hand_socket.remove_item()
		left_hand_socket.remove_item()
	elif weapon.SLOT == "RIGHT_HAND":
		right_hand_socket.remove_item()
	elif weapon.SLOT == "LEFT_HAND":
		left_hand_socket.remove_item()

	if target_socket:
		target_socket.set_item(weapon, model)
	return true

func choose_hand(weapon: HoldableModel) -> ItemSocket:
	if weapon.SLOT == "BOTH_HANDS":
		return right_hand_socket
	# check for free hand, prefer weapon.SLOT
	return right_hand_socket

func can_equip(weapon: HoldableModel) -> bool:
	if weapon.SLOT == "BOTH_HANDS":
		return not right_hand_socket.has_item() and not left_hand_socket.has_item()
	elif weapon.SLOT == "RIGHT_HAND":
		return not right_hand_socket.has_item()
	elif weapon.SLOT == "LEFT_HAND":
		return not left_hand_socket.has_item()
	return false


func update_character_ik():
	var current_item: HoldableModel = right_hand_socket.get_item()
	if current_item:
		if current_item.USES_IK and (model.current_state.CAN_INTERACT_WITH_HAND_ITEMS or current_item.SLOT == "BOTH_HANDS"):
			current_item.top_level = true
			model.skeleton.enable_hands_ik(current_item.right_hand_grip, current_item.left_hand_grip)
			return
		current_item.top_level = false
	model.skeleton.disable_hands_ik()



func parse_input(input_data: InputData):
	if input_data.combat_actions.has("CHANGE_ITEM"):
		input_data.desired_states.append("CHANGE_ITEM")

	var right_item: HoldableModel = right_hand_socket.get_item()
	if model.current_state.CAN_INTERACT_WITH_HAND_ITEMS and right_item:
		right_item.INTERACTABLE = true
		right_item.process_input(input_data)
		return

	# tipo um 'finally'
	if right_item:
		right_item.INTERACTABLE = false
		right_item.update(input_data)
