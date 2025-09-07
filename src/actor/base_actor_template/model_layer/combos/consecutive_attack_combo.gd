extends Combo
class_name ConsecutiveAttackCombo

@export var INPUT_TRIGGER: String

func meets_trigger_requirements(input: InputData) -> bool:
	return input.desired_states.has(INPUT_TRIGGER)

