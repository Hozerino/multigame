extends ActorState
class_name Walk

@export var ANIM_SPEED_SCALE: float = 1.0
@export var MOVE_SPEED_MODIFIER: float = 1
@export var SIDEWAYS_INFLUENCE = 0.7
@export var BACKWARDS_INFLUENCE = 0.7

@export var anims = {
	"LEFT": "walk_left",
	"RIGHT": "walk_right",
	"FORWARD": "walk",
	"BACKWARD": "walk_back"
			}

func _enter(input_data: InputData):
	model.animation_player.speed_scale = ANIM_SPEED_SCALE
	# Pick animation depending on dominant axis
	var move_input = input_data.input_direction
	if move_input.length() > 0.1:
		if abs(move_input.x) > abs(move_input.y):
			if move_input.x > 0:
				model.animation_player.play(anims["RIGHT"])
			else:
				model.animation_player.play(anims["LEFT"])
		else:
			if move_input.y > 0:
				model.animation_player.play(anims["FORWARD"])
			else:
				model.animation_player.play(anims["BACKWARD"])

func _exit():
	model.animation_player.speed_scale = 1.0

func _state_transition_logic(input: InputData) -> String:
	if !controller.is_on_floor():
		return "MIDAIR"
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

	# forward/back influence (no ternary)
	var forward_factor := 1.0
	if move_input.y <= 0.0:
		forward_factor = BACKWARDS_INFLUENCE

	var forward_part := forward * (move_input.y * forward_factor)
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

	# animation selection (no ternary)
	var anim = ANIMATION_NAME
	if move_input.length() > 0.1:
		if abs(move_input.x) > abs(move_input.y):
			if move_input.x > 0.0:
				anim = anims["RIGHT"]
			else:
				anim = anims["LEFT"]
		else:
			if move_input.y < 0.0:
				anim = anims["FORWARD"]
			else:
				anim = anims["BACKWARD"]
		if anim != model.animation_player.current_animation:
			model.animation_player.play(anim)

	apply_gravity_and_move(input, delta)


func get_desired_speed(delta: float):
	return model.stats.BASE_WALKING_SPEED * MOVE_SPEED_MODIFIER * delta
