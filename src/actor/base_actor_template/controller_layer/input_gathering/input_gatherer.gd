class_name InputGatherer extends Node

@onready var camera_mount: Node3D = $"../CameraMount"

func gather_input(delta: float) -> InputData:
	var response = InputData.new()
	response._delta = delta
	response.camera_rotation = camera_mount.rotation

	# Gather movement input
	response.input_direction = Input.get_vector("left", "right", "forward", "backward")

	# Process movement states
	_process_movement_states(response)

	# Process combat actions
	_process_combat_actions(response)

	# Process UI/hotbar actions
	_process_ui_actions(response)

	# Always include IDLE as fallback
	if response.desired_states.is_empty():
		response.desired_states.append("IDLE")

	_debug_print(response)
	return response

func _process_movement_states(response: InputData) -> void:
	# Handle stationary states first
	if Input.is_action_pressed("crouch"):
		if response.input_direction == Vector2.ZERO:
			response.desired_states.append("CROUCH_IDLE")
		else:
			response.desired_states.append("CROUCH_WALK")
	elif response.input_direction == Vector2.ZERO:
		response.desired_states.append("IDLE")
		return

	# Handle movement directions
	var forward_amount = -response.input_direction.y
	var right_amount = response.input_direction.x

	# Determine primary movement direction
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

	# Add sprint if applicable (only when moving forward)
	if (Input.is_action_pressed("sprint") and
	forward_amount > 0.1 and
	abs(forward_amount) > abs(right_amount)):
		response.desired_states.append("SPRINT")

func _process_combat_actions(response: InputData) -> void:
	# Primary and secondary attacks
	if Input.is_action_pressed("PRIMARY"):
		response.combat_actions.append("PRIMARY")
	if Input.is_action_just_pressed("SECONDARY"):
		response.combat_actions.append("SECONDARY")

	# Reload action
#	if Input.is_action_just_pressed("reload"):
#		response.combat_actions.append("RELOAD")

	# Weapon switching (handled in combat actions for state transitions)
	if Input.is_action_just_pressed("slot_1") or Input.is_action_just_pressed("slot_2") or Input.is_action_just_pressed("slot_3"):
		response.combat_actions.append("CHANGE_ITEM")

func _process_ui_actions(response: InputData) -> void:
	# Weapon selection
	if Input.is_action_just_pressed("slot_1"):
		response.user_interface.append("hotbar_1")
	elif Input.is_action_just_pressed("slot_2"):
		response.user_interface.append("hotbar_2")
	elif Input.is_action_just_pressed("slot_3"):
		response.user_interface.append("hotbar_3")

	# Interaction
#	if Input.is_action_just_pressed("interact"):
#		response.user_interface.append("INTERACT")
#
#	# Menu/inventory
#	if Input.is_action_just_pressed("inventory"):
#		response.user_interface.append("INVENTORY")

func _debug_print(input_response: InputData) -> void:
	if OS.is_debug_build():  # Only print in debug builds
		var state_names: PackedStringArray = []
		for id: String in input_response.desired_states:
			state_names.append(id)

		var action_names: PackedStringArray = []
		for action: String in input_response.combat_actions:
			action_names.append(action)

		var ui_names: PackedStringArray = []
		for ui: String in input_response.user_interface:
			ui_names.append(ui)

		print("Input - States: %s, Actions: %s, UI: %s" % [
		str(state_names),
		str(action_names),
		str(ui_names)
		])
