extends ActorState
class_name Move

@export var SPEED: float = 3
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
	model.controller.velocity.x = move_dir.x * SPEED
	model.controller.velocity.z = move_dir.z * SPEED

	apply_gravity_and_move(input, delta)

func process_input_vector(input : InputData, delta : float):
	# Calculate movement direction relative to camera
	var cam_basis = controller.camera_mount.global_transform.basis
	var input_direction = Vector3.ZERO
	input_direction += cam_basis.x * input.input_direction.x
	input_direction -= cam_basis.z * input.input_direction.y
	input_direction.y = 0
	input_direction = input_direction.normalized()

	# Handle character rotation
	#var face_direction = -controller.global_transform.basis.z
	#if input_direction.length() > 0.1:
		#var angle = face_direction.signed_angle_to(input_direction, Vector3.UP)
		#if abs(angle) >= ROTATION_SPEED * delta:
			#controller.rotate_y(sign(angle) * ROTATION_SPEED * delta)
			#controller.velocity = face_direction.rotated(Vector3.UP, sign(angle) * ROTATION_SPEED * delta) * TURNING_MODIFIER
		#else:
			#controller.rotate_y(angle)
			#controller.velocity = input_direction * SPEED
	#else:
		#controller.velocity = Vector3.ZERO
