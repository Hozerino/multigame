extends SkeletonModifier3D
class_name ArmIKModifier

@export var ik_tip: BoneAttachment3D
@export var ik_root: BoneAttachment3D
@export var target: Node3D
@export var pole_target: Node3D

@export var ik_iterations: int = 10
@export var ik_precision: float = 0.01
@export var weight: float = 1.0

var bone_chain: Array[int] = []
var bone_lengths: Array[float] = []
var total_chain_length: float = 0.0

func _setup_modification():
	var skeleton = get_skeleton()
	if not ik_tip or not ik_root:
		return

	# Build the bone chain from tip to root
	bone_chain = []
	bone_lengths = []
	total_chain_length = 0.0

	var current_bone = ik_tip.bone_idx
	var root_bone = ik_root.bone_idx

	while current_bone != -1 and current_bone != root_bone:
		bone_chain.append(current_bone)

		# Get bone length (distance to parent)
		var parent_bone = skeleton.get_bone_parent(current_bone)
		if parent_bone != -1:
			var bone_pose = skeleton.get_bone_rest(current_bone)
			var parent_pose = skeleton.get_bone_rest(parent_bone)
			var bone_length = bone_pose.origin.distance_to(parent_pose.origin)
			bone_lengths.append(bone_length)
			total_chain_length += bone_length
		else:
			bone_lengths.append(0.0)

		current_bone = parent_bone

	# Add the root bone
	if current_bone == root_bone:
		bone_chain.append(root_bone)
		bone_lengths.append(0.0)  # Root has no length

	# Reverse the arrays to go from root to tip
	bone_chain.reverse()
	bone_lengths.reverse()

	print("IK Chain: ", bone_chain)
	print("Bone Lengths: ", bone_lengths)
	print("Total Length: ", total_chain_length)

func _execute_modification():
	if not active or weight <= 0.0 or not target:
		return

	if bone_chain.size() < 2:
		return

	# Get target position in skeleton local space
	var skeleton_global_inverse = get_skeleton().global_transform.affine_inverse()
	var target_global_pos = target.global_transform.origin
	var target_local_pos = skeleton_global_inverse * target_global_pos

	# Solve IK using FABRIK algorithm
	var positions = _fabrik_solve(target_local_pos)

	# Apply the new positions with weight
	for i in range(bone_chain.size()):
		var bone_idx = bone_chain[i]
		var current_pose = get_skeleton().get_bone_pose(bone_idx)
		var new_position = positions[i]

		# Blend based on weight
		var blended_position = current_pose.origin.lerp(new_position, weight)
		get_skeleton().set_bone_pose_position(bone_idx, blended_position)

		# Calculate and apply rotations if we have a pole target
		if pole_target and i < bone_chain.size() - 1:
			var next_bone_idx = bone_chain[i + 1]
			var next_position = positions[i + 1]
			var bone_direction = (next_position - blended_position).normalized()

			# Calculate desired rotation based on pole target
			var pole_global_pos = pole_target.global_transform.origin
			var pole_local_pos = skeleton_global_inverse * pole_global_pos

			var rotation = _calculate_bone_rotation(bone_idx, blended_position, next_position, pole_local_pos)
			if rotation != Quaternion.IDENTITY:
				var current_rotation = current_pose.basis.get_rotation_quaternion()
				var blended_rotation = current_rotation.slerp(rotation, weight)
				get_skeleton().set_bone_pose_rotation(bone_idx, blended_rotation)

func _fabrik_solve(target_pos: Vector3) -> Array[Vector3]:
	# Get current bone positions
	var positions = []
	for bone_idx in bone_chain:
		positions.append(get_skeleton().get_bone_pose(bone_idx).origin)

	# Check if target is reachable
	var root_pos = positions[0]
	var distance_to_target = root_pos.distance_to(target_pos)

	if distance_to_target > total_chain_length:
		# Target is unreachable - fully extend toward target
		for i in range(1, bone_chain.size()):
			var direction = (target_pos - positions[i - 1]).normalized()
			positions[i] = positions[i - 1] + direction * bone_lengths[i - 1]
	else:
		# Target is reachable - use FABRIK algorithm
		var original_root_pos = positions[0]

		# Backward reaching (from tip to root)
		positions[-1] = target_pos
		for i in range(bone_chain.size() - 2, -1, -1):
			var direction = (positions[i] - positions[i + 1]).normalized()
			positions[i] = positions[i + 1] + direction * bone_lengths[i]

		# Forward reaching (from root to tip)
		positions[0] = original_root_pos
		for i in range(1, bone_chain.size()):
			var direction = (positions[i] - positions[i - 1]).normalized()
			positions[i] = positions[i - 1] + direction * bone_lengths[i - 1]

	return positions

func _calculate_bone_rotation(bone_idx: int, bone_pos: Vector3, next_bone_pos: Vector3, pole_pos: Vector3) -> Quaternion:
	var bone_direction = (next_bone_pos - bone_pos).normalized()

	# Calculate the reference direction from the bone's rest pose
	var bone_rest = get_skeleton().get_bone_rest(bone_idx)
	var rest_direction = bone_rest.basis.xform(Vector3.FORWARD).normalized()

	# If rest direction is zero, use a default forward
	if rest_direction.length_squared() < 0.001:
		rest_direction = Vector3.FORWARD

	# Calculate rotation from rest direction to current direction
	var rotation = Quaternion(rest_direction, bone_direction)

	# Apply pole target influence
	if pole_pos != Vector3.ZERO:
		var pole_vector = (pole_pos - bone_pos).normalized()
		var cross = bone_direction.cross(pole_vector)
		var pole_rotation = Quaternion(bone_direction, cross.normalized())
		rotation = pole_rotation * rotation

	return rotation

func set_target(new_target: Node3D):
	target = new_target

func set_pole_target(new_pole_target: Node3D):
	pole_target = new_pole_target

func set_weight(new_weight: float):
	weight = clamp(new_weight, 0.0, 1.0)
