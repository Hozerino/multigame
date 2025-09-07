extends ActorState
class_name Idle

func _state_transition_logic(input : InputData) -> String:
	var best_candidate: String = best_affordable_state(input)
	if best_candidate == "IDLE":
		return ""
	return best_candidate

func _enter(input_data: InputData):
	controller.velocity = Vector3.ZERO

func _update(input: InputData, delta: float):
	apply_gravity_and_move(input, delta)