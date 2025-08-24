class_name InputGatherer extends Node

@onready var camera_mount: Node3D = $".."/CameraMount

func gather_input() -> InputData:
	var response = InputData.new()
	response.camera_rotation = camera_mount.rotation

	response.input_direction = Input.get_vector("left", "right", "forward", "backward")
	response.desired_states.append("IDLE")

	if Input.is_action_pressed("crouch"):
		response.desired_states.append("CROUCH_IDLE")

	if response.input_direction != Vector2.ZERO:
		response.desired_states.append("WALK")
		if Input.is_action_pressed("crouch"):
			response.desired_states.append("CROUCH_WALK")
		else:
			if Input.is_action_pressed("sprint"):
				response.desired_states.append("SPRINT")
	#if Input.is_action_just_pressed("jump"):
		#if(response.desired_states.has("RUN")):
			#response.desired_states.append(JUMP_RUN)
		#else:
			#response.desired_states.append(JUMP_WALK)

	if Input.is_action_pressed("PRIMARY"):
		response.combat_actions.append("PRIMARY")

	if Input.is_action_just_pressed("SECONDARY"):
		response.combat_actions.append("SECONDARY")


	if response.desired_states.is_empty():
		response.desired_states.append("IDLE")
	_debug_print(response)
	return response


func _debug_print(input_response: InputData):
	if not input_response.desired_states.is_empty() and input_response.desired_states[0] != "IDLE":
		var state_names: Array[String] = []
		for id: String in input_response.desired_states:
			state_names.append(id)
		print("[%s] - %s" % [multiplayer.get_unique_id(), str(state_names)])
