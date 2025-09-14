extends Move
class_name Slide

func _state_transition_logic(input: InputData) -> String:
	if execution_time() <= MINIMUM_DURATION:
		return ""
	return best_affordable_state(input)

func _update(input : InputData, delta : float):
#	super._update(input, delta)
	var move_dir := model.controller.basis.z.normalized()

	# Apply to velocity
	model.controller.velocity.x = move_dir.x * get_desired_speed(delta)
	model.controller.velocity.z = move_dir.z * get_desired_speed(delta)
#
	apply_gravity_and_move(input, delta)