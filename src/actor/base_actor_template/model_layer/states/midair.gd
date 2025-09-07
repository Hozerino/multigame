extends ActorState

## TODO implementar midair + jumps


@export var DELTA_VECTOR_LENGTH: int = 6
var jump_direction : Vector3

var landing_height : float = 1.163

func _update(input: InputData, delta: float):
	process_input_vector(input, delta)
	apply_gravity_and_move(input, delta)

func _state_transition_logic(input : InputData) -> String:
	if controller.is_on_floor():
		return best_affordable_state(input)
	else:
		return ""
	#var floor_distance: float = area_awareness.get_floor_distance()
	#if floor_distance < landing_height:
		#var xz_velocity: Vector3 = controller.velocity
		#xz_velocity.y = 0
		#if xz_velocity.length_squared() >= 10:
			#return State.Id.LAND_RUN
		#return State.Id.LAND_WALK
	#else:
		#return self.identifier

# the Walk moves like this:
#func _update(input : InputData, delta : float):
#	#process_input_vector(input, delta)
#	var move_input: Vector2 = input.input_direction.normalized()
#	var yaw = input.camera_rotation.y  # yaw is stored in X, pitch in Y
#
#	# Convert 2D input (WASD) into 3D direction
#	var forward = Vector3(sin(yaw), 0, cos(yaw))
#	var right = Vector3(forward.z, 0, -forward.x)  # perpendicular to forward
#
#	var move_dir = (forward * move_input.y + right * move_input.x).normalized()
#
#	# Apply to velocity
#	model.controller.velocity.x = move_dir.x * get_desired_speed()
#	model.controller.velocity.z = move_dir.z * get_desired_speed()
#
#	apply_gravity_and_move(input, delta)

func process_input_vector(input : InputData, delta : float):
	if input.input_direction == Vector2.ZERO:
		return

	var input_direction: Vector3 = (controller.basis * Vector3(-input.input_direction.x, 0, -input.input_direction.y)).normalized()
	var input_delta_vector: Vector3 = input_direction * DELTA_VECTOR_LENGTH

	var new_velocity: Vector3 = (controller.velocity + input_delta_vector * delta).limit_length(controller.velocity.length())
	controller.velocity = new_velocity
	controller.look_at(controller.velocity, Vector3.UP)
#	var input_direction: Vector3 = (controller.camera_mount.basis * Vector3(-input.input_direction.x, 0, -input.input_direction.y)).normalized()
#	var input_delta_vector: Vector3 = input_direction * DELTA_VECTOR_LENGTH
#
#	jump_direction = (jump_direction + input_delta_vector * delta).limit_length(clamp(controller.velocity.length(), 1, 999999))
#	controller.look_at(controller.global_position - jump_direction)
#
#	var new_velocity: Vector3 = (controller.velocity + input_delta_vector * delta).limit_length(controller.velocity.length())
#	controller.velocity = new_velocity

#func on_enter_state():
	## the clamp construction is here to
	## 1) prevent look_at annoying errors when our velocity is zero and it can't look_at properly
	## 3) have a way to scale from velocity. The longer the vector is, the harder it is to modify it by adding a delta.
	##    Scaling jump_direction with velocity is giving us that natural behaviour of faster jumps (sprints)
	##    being less controllable, and jumps from standing position being more volatile.
	##    The dependance on velocity paramter is not critical, delete this if you don't like the approach.
	#jump_direction = Vector3(controller.basis.z) * clamp(controller.velocity.length(), 1, 999999)
	#jump_direction.y = 0
