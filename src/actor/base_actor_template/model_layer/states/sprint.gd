extends Move
class_name Sprint

func _state_transition_logic(input: InputData) -> String:
	if !controller.is_on_floor():
		return "MIDAIR"
	return best_affordable_state(input)

func _update(input : InputData, delta : float):
	var move_input: Vector2 = input.input_direction.normalized() # x and y
	var yaw := input.camera_rotation.y

	# Basis vectors from yaw (flattened, only horizontal plane)
	var forward := Vector3(sin(yaw), 0, cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))

	# Convert input into world space
	var move_dir := (forward * move_input.y) + (right * move_input.x)
	move_dir = move_dir.normalized()

	# Apply to velocity
	model.controller.velocity.x = move_dir.x * get_desired_speed(delta)
	model.controller.velocity.z = move_dir.z * get_desired_speed(delta)

	apply_gravity_and_move(input, delta)
	
	