extends Skeleton3D
class_name GeneralSkeleton

@onready var right_hand_ik : HandIK= $RightHandIK
@onready var left_hand_ik :HandIK= $LeftHandIK
@onready var head_ik :GodotIK= $HeadIK

@onready var right_hand_bone : BoneAttachment3D = $RightHand
@onready var head_bone : BoneAttachment3D = $Head
@onready var neck_bone : BoneAttachment3D = $Neck

func enable_hands_ik(right_hand_target: Node3D, left_hand_target: Node3D):
	if right_hand_target:
		right_hand_ik.set_target(right_hand_target)
		right_hand_ik.active = true
	if left_hand_target:
		left_hand_ik.set_target(left_hand_target)
		left_hand_ik.active = true

func disable_hands_ik():
	print("desligando IK das maos")
	right_hand_ik.active = false
	left_hand_ik.active = false
	

func ragdoll():
	disable_hands_ik()
	clear_bones_global_pose_override()
	var simulator: PhysicalBoneSimulator3D = $PhysicalBoneSimulator3D
	simulator.active = true
	simulator.physical_bones_start_simulation()

func stop_ragdoll():
	var simulator: PhysicalBoneSimulator3D = $PhysicalBoneSimulator3D
	if simulator:
		simulator.physical_bones_stop_simulation()
		simulator.reset_physics_interpolation()
