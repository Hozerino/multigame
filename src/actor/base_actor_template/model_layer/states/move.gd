extends ActorState
class_name Move

@export var MOVE_SPEED_MODIFIER: float = 1
@export var ROTATION_SPEED: float = 10
@export var TURNING_MODIFIER: float = 2

func _state_transition_logic(input: InputData) -> String:
	if !controller.is_on_floor():
		return "MIDAIR"
	return best_affordable_state(input)

func _update(input : InputData, delta : float):
	#process_input_vector(input, delta)
	var move_input: Vector2 = input.input_direction.normalized()
	var yaw = input.camera_rotation.y  # yaw is stored in X, pitch in Y

	# Convert 2D input (WASD) into 3D direction
	var forward = Vector3(sin(yaw), 0, cos(yaw))
	var right = Vector3(forward.z, 0, -forward.x)  # perpendicular to forward

	var move_dir = (forward * move_input.y + right * move_input.x).normalized()

	# Apply to velocity
	model.controller.velocity.x = move_dir.x * get_desired_speed()
	model.controller.velocity.z = move_dir.z * get_desired_speed()

	apply_gravity_and_move(input, delta)

func get_desired_speed():
	return model.stats.BASE_WALKING_SPEED * MOVE_SPEED_MODIFIER
