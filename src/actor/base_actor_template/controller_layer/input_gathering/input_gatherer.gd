class_name InputGatherer extends Node

@onready var camera_mount: Node3D = $".."/CameraMount

func gather_input() -> InputData:
	var response = InputData.new()
	response.camera_rotation = camera_mount.rotation

	response.input_direction = Input.get_vector("left", "right", "forward", "backward")
	response.desired_states.append("IDLE")

	# Handle directional states
	if response.input_direction != Vector2.ZERO:
		# Analyze input direction components
		var forward_amount = -response.input_direction.y  # Forward is negative y
		var right_amount = response.input_direction.x     # Right is positive x

		# Determine if movement is purely horizontal, vertical, or diagonal
		var is_purely_horizontal = abs(right_amount) > 0.1 and abs(forward_amount) < 0.1
		var is_purely_vertical = abs(forward_amount) > 0.1 and abs(right_amount) < 0.1

		# Set movement state based on primary direction
		if is_purely_vertical:
			if forward_amount > 0.1:
				response.desired_states.append("WALK")
			elif forward_amount < -0.1:
				response.desired_states.append("WALK_BACK")
		elif is_purely_horizontal:
			if right_amount > 0.1:
				response.desired_states.append("WALK_RIGHT")
			elif right_amount < -0.1:
				response.desired_states.append("WALK_LEFT")
		else:
			# For diagonal movement, use forward/back as primary state
			if abs(forward_amount) > abs(right_amount):
				if forward_amount > 0.1:
					response.desired_states.append("WALK")
				elif forward_amount < -0.1:
					response.desired_states.append("WALK_BACK")
			else:
				if right_amount > 0.1:
					response.desired_states.append("WALK_RIGHT")
				elif right_amount < -0.1:
					response.desired_states.append("WALK_LEFT")

		# Handle crouch and sprint
		if Input.is_action_pressed("crouch"):
			response.desired_states.append("CROUCH_WALK")
		elif Input.is_action_pressed("sprint"):
			response.desired_states.append("SPRINT")

	# Handle combat actions
	if Input.is_action_pressed("PRIMARY"):
		response.combat_actions.append("PRIMARY")
	if Input.is_action_just_pressed("SECONDARY"):
		response.combat_actions.append("SECONDARY")

	# Fallback to IDLE if no other states
	if response.desired_states.is_empty():
		response.desired_states.append("IDLE")
	
	if Input.is_action_pressed("crouch"):
		response.desired_states.append("CROUCH_IDLE")
		
	_debug_print(response)
	return response




func _debug_print(input_response: InputData):
	if not input_response.desired_states.is_empty() and input_response.desired_states[0] != "IDLE":
		var state_names: Array[String] = []
		for id: String in input_response.desired_states:
			state_names.append(id)
		print("[%s] - %s" % [multiplayer.get_unique_id(), str(state_names)])
