extends ActorState
class_name AttackState

var is_hurting = false

var weapon_on_enter: MeleeWeapon

# os metodos enter() e exit() ja existem, se mexer neles vai ferrar a logica de get_progress
func _enter(input_data: InputData):
	model.controller.velocity = Vector3.ZERO
	weapon_on_enter = model.combat_service.right_hand_socket.get_item()

func _exit():
	var current_item: HoldableModel = model.combat_service.right_hand_socket.get_item()
	if current_item and current_item is MeleeWeapon and current_item == weapon_on_enter:
		current_item.reset_hitbox()
	pass

func _update(input_data: InputData, delta: float):
	apply_gravity_and_move(input_data, delta)

func _state_transition_logic(input_data: InputData) -> String:
	if execution_time() <= MINIMUM_DURATION:
		return ""
	return best_affordable_state(input_data)
