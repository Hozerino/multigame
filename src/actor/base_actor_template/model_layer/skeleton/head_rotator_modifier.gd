extends SkeletonModifier3D
class_name HeadRotatorModifier

@export var model: ActorModel

func _process_modification() -> void:
	if model.last_known_input_data:
		var pitch: float                = model.last_known_input_data.camera_rotation.x
		var head_bone: BoneAttachment3D = model.skeleton.head_bone
		# rotate the head to make it match the camera pitch without flying in the air disconnected to the skeleton
		var pose: Transform3D = model.skeleton.get_bone_global_pose(head_bone.bone_idx)
		pose = pose.looking_at(
			pose.origin + Vector3(0, sin(pitch), cos(pitch)),
			Vector3.UP,
			true
		)
		model.skeleton.set_bone_global_pose_override(head_bone.bone_idx, pose,
