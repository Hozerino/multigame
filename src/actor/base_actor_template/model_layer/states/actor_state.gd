class_name ActorState
extends Node

@export var MINIMUM_DURATION: int = -1
@export var ANIMATION_NAME: String = "dance"
@export var CAN_ROTATE_CHARACTER: bool = true
@export var CAN_MANAGE_WEAPON := true
@export var RAGDOLL_MODE: bool = false

@export var priority: int = 0


#region Dependency Injection
var backend_animation_database: BackendAnimationDatabase
var model: ActorModel
var controller: ActorController
#endregion

######## Core ########
func default_transition_logic(input_data: InputData) -> String:
	if(self.MINIMUM_DURATION > 0 and self.execution_time() > self.MINIMUM_DURATION):
#		print("total duration reached for state %s, changing" % self.name)
		return best_affordable_state(input_data)

	check_combos(input_data)

	if has_forced_state:
		has_forced_state = false
		return forced_state

	return self._state_transition_logic(input_data)

func enter():
	_state_enter_time = Time.get_unix_time_from_system()
	model.stats.pay(self)
	# TODO ao inves de esconder a arma, prende ela na maozinha
	var item_socket: ItemSocket = model.combat_service.right_hand_socket
	var has_item_equipped = model.combat_service.right_hand_socket.has_item()

	if CAN_MANAGE_WEAPON and has_item_equipped:
		var current_item = model.combat_service.right_hand_socket.get_item()
		if current_item.USES_IK:
			model.combat_service.right_hand_socket.get_item().enable_ik()
			model.skeleton.enable_hands_ik(current_item.right_hand_grip, current_item.left_hand_grip)

	elif has_item_equipped:
		item_socket.get_item().disable_ik()
		model.skeleton.disable_hands_ik()
	self._enter()

func exit():
	self._exit()


func best_affordable_state(input : InputData) -> String:
	model.sort_by_priority(input.desired_states)
	for state_name in input.desired_states:
		if model.stats.can_pay(model.states_table[state_name]):
			return state_name
	assert(false, "broke ass mf, cant pay ANY state???")
	return self.name

######## Movement ########
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func apply_gravity_and_move(input: InputData, delta: float):
	controller.velocity.y -= gravity * delta
	controller.move_and_slide()

######## Combos ########
var combos: Array[Combo] = []

func initialize_combos():
	for child in Utils.get_all_children(self):
		if child is Combo:
			print(self.name +  " -> Registering combo")
			combos.append(child)
			child.from_state = self

func check_combos(input: InputData) -> String:
	for combo: Combo in combos:
		if combo.meets_trigger_requirements(input) and model.stats.can_pay(combo.to_state):
			# TODO usar queue no lugar de forced, mas ai precisa fazer queue timing etc
			try_force_state(combo.to_state.name)
	return self.name

######## Forced state ########
var forced_state: String
var has_forced_state: bool
func try_force_state(new_forced_state: String):
	var new_priority = model.get_priority(new_forced_state)
	if not has_forced_state:
		has_forced_state = true
		forced_state = new_forced_state
	elif new_priority >= model.get_priority(forced_state):
		forced_state = new_forced_state
	else:
		print("didnt force, actual forced state too stronk")

######## Execution time ########
var _state_enter_time: float = 0.0
func execution_time() -> float:
	return Time.get_unix_time_from_system() - _state_enter_time

func execution_already_passed(seconds: float) -> bool:
	return execution_time() >= seconds

func execution_still_before(seconds: float) -> bool:
	return execution_time() < seconds

func execution_is_between(start_time: float, end_time: float) -> bool:
	var t: float = execution_time()
	return t >= start_time and t <= end_time

func update(input: InputData, delta: float):
	if RAGDOLL_MODE:
		controller.get_node("CollisionShape").disabled = true
		if model.animation_player.is_playing():
			model.animation_player.stop()
		model.skeleton.ragdoll()
		return

	model.skeleton.stop_ragdoll()
	controller.get_node("CollisionShape").disabled = false
	model.skeleton.clear_bones_global_pose_override()
	if CAN_ROTATE_CHARACTER:
		var target_rotation := input.camera_rotation.y + PI
		var current_quat := Quaternion.from_euler(controller.rotation)
		var target_quat := Quaternion.from_euler(Vector3(0, target_rotation, 0))
		var new_quat := current_quat.slerp(target_quat, 5.0 * delta)
		controller.rotation = new_quat.get_euler()

		model.skeleton.rotate_head(input.camera_rotation.x, input.camera_rotation.y)
	
	self._update(input, delta)

######## Combat ########
func react_on_hit(hit: DamageData):
	model.stats.receive_damage(hit.amount)
	model.on_hit.emit(hit)
	if controller.is_on_floor():
		controller.velocity = Vector3.ZERO
	if model.stats.current_health <= 0:
		try_force_state("DEAD")

######## Interface ########
func _state_transition_logic(input_data: InputData) -> String:
	return self.name

func _enter():
	pass

func _exit():
	pass

func _update(input: InputData, delta: float):
	pass
