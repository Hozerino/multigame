extends Node3D
class_name FPSCameraMount

@onready var controller: ActorController = $".."
@onready var player_camera: Camera3D = $Camera3D
@export var model: ActorModel

@onready var default_fov := player_camera.fov

var mouse_is_captured := false
var yaw := 0.0
var pitch := 0.0

func _enter_tree() -> void:
	top_level = true


func _process(delta: float) -> void:
	global_position = model.skeleton.head_bone.global_position
#	global_position = self.global_position.lerp(model.skeleton.head_bone.global_position, 0.8)

	var target_fov := default_fov  # Default FOV
	var item: HoldableModel =  model.combat_service.right_hand_socket.get_item()

	if item and item is Firearm and item.is_ads:
		target_fov = 40.0  # ADS FOV
	var fov_speed := 5.0
	player_camera.fov = lerp(player_camera.fov, target_fov, fov_speed * delta)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_is_captured:
		yaw -= event.relative.x * 0.002
		pitch -= event.relative.y * 0.002
		pitch = clamp(pitch, -1.2, 1.2)
		self.rotation = Vector3(pitch, yaw, 0)

	if event.is_action_released("mouse_mode_switch"):
		switch_mouse()

func switch_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if mouse_is_captured else Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = not mouse_is_captured
