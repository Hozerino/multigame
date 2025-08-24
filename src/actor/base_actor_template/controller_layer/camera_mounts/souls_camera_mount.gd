extends Node3D
class_name SoulsCameraMount

@onready var controller: ActorController = $".."
@onready var player_camera = $Camera3D

var mouse_is_captured := false
var yaw := 0.0
var pitch := 0.0

# Orbit distance (set by moving camera in editor, but you can adjust)
var distance := 4.0

func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = true

func _physics_process(_delta: float) -> void:
	# Orbit camera mount (freely spins around controller)
	var pivot = controller.global_transform.origin
	var target_transform = Transform3D.IDENTITY
	target_transform.origin = pivot
	global_transform = target_transform

	# Apply yaw/pitch to mount
	rotation = Vector3(pitch, yaw, 0)

	# Update camera position (simple third-person boom)
	player_camera.position = Vector3(0, 0, distance)

func _input(event: InputEvent) -> void:
	if event.is_action_released("mouse_mode_switch"):
		switch_mouse()

	if event is InputEventMouseMotion and mouse_is_captured:
		var d_hor = event.relative.x
		rotate_y(- d_hor / 1000)

#func _input(event: InputEvent) -> void:
	#if event is InputEventMouseMotion and mouse_is_captured:
		#yaw -= event.relative.x * 0.002
		#pitch -= event.relative.y * 0.002
		#pitch = clamp(pitch, -1.2, 1.2)
#
	#if event.is_action_released("mouse_mode_switch"):
		#switch_mouse()

func switch_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if mouse_is_captured else Input.MOUSE_MODE_CAPTURED
	mouse_is_captured = not mouse_is_captured
