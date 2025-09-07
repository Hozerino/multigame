extends HoldableModel
class_name MeleeWeapon

var is_attacking = false

@onready var initial_transform: Transform3D = self.transform

@export var primary_attack_state: String = "SLASH_1"
@export var secondary_attack_state: String = ""

# TODO transformar em Dict de Hurtbox -> Curve
@export var hurtbox: Hurtbox
@export var hurtbox_activation: Curve = Curve.new()

func _set_holder(new_holder: ActorModel):
	hurtbox.ignore_hitboxes.append(new_holder.hitbox)

func primary(input: InputData):
	if primary_attack_state != "":
		input.desired_states.append(primary_attack_state)

func secondary(input: InputData):
	if secondary_attack_state != "":
		input.desired_states.append(secondary_attack_state)

func _update(input: InputData) -> void:
	if(USES_IK):
		global_transform = holder.area_awareness.right_hip_position.global_transform

	if holder.current_state.name in [primary_attack_state, secondary_attack_state]:
		var attack: bool = false
		if hurtbox_activation.sample(holder.current_state.execution_progress_percent()) > 0.99:
			attack = true
		hurtbox.is_attacking = attack

func reset_hitbox():
	hurtbox.ignore_hitboxes.clear()
	hurtbox.ignore_hitboxes.append(holder.hitbox)
