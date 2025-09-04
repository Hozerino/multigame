extends Node3D
class_name HoldableModel

@export var USES_IK := false
@export var SLOT := "BOTH_HANDS" # or LEFT_HAND or RIGHT_HAND

@onready var right_hand_grip = $RightHandGrip
@onready var left_hand_grip = $LeftHandGrip

@export var holder: ActorModel

@onready var right_grip_offset: Transform3D = transform * right_hand_grip.transform.affine_inverse()
@onready var left_grip_offset: Transform3D = transform * left_hand_grip.transform.affine_inverse()

func _ready() -> void:
	top_level = true

# atira, toma suco, whatever
func primary(input: InputData):
	# shoot something maybe?
	pass

func secondary(input: InputData):
	# defend something maybe?
	pass

	# TODO ARMA - esse if nao devia estar aqui... talvez deixar tudo de IK no combat
func update(input: InputData) -> void:
	if not USES_IK or not top_level: # toplevel = arma rigged
		self.global_transform = get_parent().global_transform * right_grip_offset
		return
	_update(input)

func _lerp_toward(target_transform: Transform3D, weight: float):
	self.global_transform = self.global_transform.interpolate_with(target_transform, weight)

### Interface

func _update(input: InputData):
	return
