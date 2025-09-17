extends ActorState
class_name Sprint

@export var MOVE_SPEED_MODIFIER: float = 1.5
@export var SIDEWAYS_INFLUENCE = 0.2
@export var BACKWARDS_INFLUENCE = 0

func _state_transition_logic(input: InputData) -> String:
	if !controller.is_on_floor():
		return "MIDAIR"
	if input.input_direction.y < 0:
		return "IDLE"
	return best_affordable_state(input)

func _update(input : InputData, delta : float):
	# clamp input magnitude
	var raw_input := input.input_direction
	var move_input := raw_input
	if move_input.length() > 1.0:
		move_input = move_input.normalized()

	var yaw := input.camera_rotation.y

	# basis
	var forward := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))

	var forward_part := forward * (move_input.y)
	var sideways_part :Vector3 = right * (move_input.x * SIDEWAYS_INFLUENCE)

	var move_dir := forward_part + sideways_part

	if move_dir.length() < 0.0001:
		model.controller.velocity.x = 0.0
		model.controller.velocity.z = 0.0
		apply_gravity_and_move(input, delta)
		return

	var desired := model.stats.BASE_WALKING_SPEED * delta
	model.controller.velocity.x = lerp(model.controller.velocity.x, move_dir.x * desired, 0.1)
	model.controller.velocity.z = lerp(model.controller.velocity.z, move_dir.z * desired, 0.1)

	apply_gravity_and_move(input, delta)
	