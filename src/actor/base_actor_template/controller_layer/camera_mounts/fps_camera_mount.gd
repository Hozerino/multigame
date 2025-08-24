@tool
extends Node3D
class_name FPSCameraMount

@onready var controller: ActorController = $".."
@onready var player_camera = $Camera3D
@export var head: BoneAttachment3D

var mouse_is_captured := false
var yaw := 0.0
var pitch := 0.0

var _position_offset: Vector3

func _enter_tree() -> void:
	top_level = true

func _ready() -> void:
	_position_offset = global_position - head.global_position
	print("offset eh %s " % _position_offset)


func _process(_delta: float) -> void:
	# Rotate controller with yaw (turn body where camera looks)
	#controller.rotation.y = yaw
	global_position = head.global_position


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_is_captured:
		yaw -= event.relative.x * 0.002
		pitch -= event.relative.y * 0.002
		pitch = clamp(pitch, -1.2, 1.2)
		rotation = Vector3(pitch, yaw, 0)

	if event.is_action_released("mouse_mode_switch"):
		switch_mouse()

func switch_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if mouse_is_captured else Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = not mouse_is_captured
