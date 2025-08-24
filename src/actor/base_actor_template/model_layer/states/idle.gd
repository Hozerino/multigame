extends ActorState
class_name Idle

func _state_transition_logic(input : InputData) -> String:
	return best_affordable_state(input)

func _enter():
	controller.velocity = Vector3.ZERO
