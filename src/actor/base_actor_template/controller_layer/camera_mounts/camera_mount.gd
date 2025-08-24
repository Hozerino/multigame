extends Node3D

@onready var controller: ActorController = $".."
@onready var player_camera = $Camera3D

var mouse_is_captured := false
var head_bone_index := -1
var offset: Vector3 = Vector3.ZERO

var yaw := 0.0
var pitch := 0.0
var _inited := false

func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = true
	_init_late()

func _init_late() -> void:
	if controller.model and controller.model.skeleton:
		var skel: Skeleton3D = controller.model.skeleton
		head_bone_index = skel.find_bone("Head")
		if head_bone_index != -1:
			var head_pose := skel.get_bone_global_pose(head_bone_index)
			var head_global := skel.global_transform * head_pose
			offset = global_position - head_global.origin
		_inited = true

func _physics_process(_delta: float) -> void:
	if not _inited and controller.model and controller.model.skeleton:
		_init_late()
	if not _inited:
		return

	# Rotate the whole controller (yaw)
	#controller.rotation.y = yaw

	# Follow only head position, ignore rotation (no head bob)
	var skel: Skeleton3D = controller.model.skeleton
	if skel and head_bone_index != -1:
		var head_pose := skel.get_bone_global_pose(head_bone_index)
		var head_global := skel.global_transform * head_pose
		global_position = head_global.origin + offset

	# Apply pitch/yaw to the camera mount
	rotation = Vector3(pitch, yaw, 0)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_is_captured:
		yaw -= event.relative.x * 0.002
		pitch -= event.relative.y * 0.002
		pitch = clamp(pitch, -1.2, 1.2)

	if event.is_action_released("mouse_mode_switch"):
		switch_mouse()

func switch_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if mouse_is_captured else Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = not mouse_is_captured
