extends ActorState
class_name AttackState

@export var damage_curve: Curve

var is_hurting = false

# os metodos enter() e exit() ja existem, se mexer neles vai ferrar a logica de get_progress
func _enter(input_data: InputData):
	model.controller.velocity = Vector3.ZERO

func _exit():
	pass

func _update(input_data: InputData, delta: float):
	apply_gravity_and_move(input_data, delta)

func _state_transition_logic(input_data: InputData) -> String:
	return ""
