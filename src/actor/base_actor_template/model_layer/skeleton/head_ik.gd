extends GodotIK

@onready var effector: GodotIKEffector = $Effector

@export var model: ActorModel

func _physics_process(delta: float) -> void:
	if active and model and model.skeleton and model.skeleton.head_bone:
		var input_data = model.last_known_input_data
		var pitch: float = input_data.camera_rotation.x
		var yaw: float = input_data.camera_rotation.y

		var head_bone: BoneAttachment3D = model.skeleton.head_bone

		# Calculate forward direction based on yaw
		var forward = -Vector3.FORWARD.rotated(Vector3.UP, yaw)

		# Calculate target point for looking
		var target_point = head_bone.global_transform.origin + forward * 2.0
		target_point.y -= sin(pitch) * 2.0

		# Set effector transform
		effector.global_transform = effector.global_transform.interpolate_with(head_bone.global_transform.looking_at(target_point, Vector3.UP), 0.8)
