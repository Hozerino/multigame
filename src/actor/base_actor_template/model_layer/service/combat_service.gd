extends Node
class_name CombatService

@onready var model: ActorModel = $".."
@onready var model_stats: ActorModelStats = model.stats

@onready var right_hand_socket: ItemSocket = %RightHandSocket
@onready var left_hand_socket: ItemSocket = %LeftHandSocket

func tick(input_data: InputData, delta: float) -> void:
	var right_item: HoldableModel = right_hand_socket.get_item()
	if right_item:
		right_item.update(input_data)
		if input_data.combat_actions.has("PRIMARY"):
			# Handle primary combat action
			right_hand_socket.get_item().primary(input_data)
		if input_data.combat_actions.has("SECONDARY"):
			# Handle secondary combat action
			right_hand_socket.get_item().secondary(input_data)



	# if combat_actions has "melee": desired_states.add("punch") ta ligado?

func equip(weapon: HoldableModel):
	right_hand_socket.set_item(weapon, model)
