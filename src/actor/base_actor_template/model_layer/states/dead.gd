extends ActorState
class_name Dead

func _state_transition_logic(input : InputData) -> String:
	return ""

func _enter(input_data: InputData):
	model.skeleton.ragdoll()
