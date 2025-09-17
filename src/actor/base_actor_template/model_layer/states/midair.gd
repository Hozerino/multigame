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


func process_input_vector(input : InputData, delta : float):
	# clamp input magnitude
	var raw_input := input.input_direction
	var move_input := raw_input
	if move_input.length() > 1.0:
		move_input = move_input.normalized()

	var yaw := input.camera_rotation.y

	# basis
	var forward := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	
	var sideways_part :Vector3 = right * (move_input.x * 0.5)

	var move_dir := (forward * move_input.x) + sideways_part

	var desired := model.stats.BASE_WALKING_SPEED * delta
	model.controller.velocity.x = lerp(model.controller.velocity.x, move_dir.x * desired, 0.1)
	model.controller.velocity.z = lerp(model.controller.velocity.z, move_dir.z * desired, 0.1)

	apply_gravity_and_move(input, delta)

#func on_enter_state():
	## the clamp construction is here to
	## 1) prevent look_at annoying errors when our velocity is zero and it can't look_at properly
	## 3) have a way to scale from velocity. The longer the vector is, the harder it is to modify it by adding a delta.
	##    Scaling jump_direction with velocity is giving us that natural behaviour of faster jumps (sprints)
	##    being less controllable, and jumps from standing position being more volatile.
	##    The dependance on velocity paramter is not critical, delete this if you don't like the approach.
	#jump_direction = Vector3(controller.basis.z) * clamp(controller.velocity.length(), 1, 999999)
	#jump_direction.y = 0
