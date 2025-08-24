extends Skeleton3D
class_name GeneralSkeleton

@onready var right_hand_ik : SkeletonIK3D= $RightHandIK
@onready var left_hand_ik :SkeletonIK3D= $LeftHandIK

@onready var right_hand_bone : BoneAttachment3D = $RightHand
@onready var head_bone : BoneAttachment3D = $Head
@onready var neck_bone : BoneAttachment3D = $Neck

func enable_hands_ik(right_hand_target: Node3D, left_hand_target: Node3D):
	if right_hand_target:
		right_hand_ik.target_node = right_hand_target.get_path()
		right_hand_ik.start()
	if left_hand_target:
		left_hand_ik.target_node = left_hand_target.get_path()
		right_hand_ik.start()

func disable_hands_ik():
	right_hand_ik.stop()
	left_hand_ik.stop()

func rotate_head_vertically(pitch: float):
	var pose :Transform3D = get_bone_global_pose(head_bone.bone_idx)
	pose = pose.looking_at(
		pose.origin + Vector3(0, sin(pitch), cos(pitch)),
		Vector3.UP,
		true
	)

	set_bone_global_pose_override(head_bone.bone_idx, pose, 1, true)
