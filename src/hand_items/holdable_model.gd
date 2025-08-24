extends Node3D
class_name HoldableModel

@export var USES_IK := false
@onready var right_hand_grip = $RightHandGrip
@onready var left_hand_grip = $LeftHandGrip

# am i using ik right now
var is_ik_enabled := false

var holder: ActorModel

# atira, toma suco, whatever
func primary(input: InputData):
	# shoot something maybe?
	pass

func secondary(input: InputData):
	# defend something maybe?
	pass

func update(input: InputData) -> void:
	if not USES_IK or not is_ik_enabled: return
	_update(input)

func _lerp_toward(target_transform: Transform3D, weight: float):
	self.global_transform = self.global_transform.interpolate_with(target_transform, weight)

func enable_ik():
	if USES_IK:
		is_ik_enabled = true
		top_level = true

func disable_ik():
	is_ik_enabled = false
	top_level = false


### Interface

func _update(input: InputData):
	return
