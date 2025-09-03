class_name InputData extends Resource

var desired_states: Array[String]
var combat_actions: Array[String]

# [x, y, z, yaw, pitch etc]
var input_direction : Vector2
var camera_rotation : Vector3

var user_interface: Array[String] # hotbar_1, hotbar_2, inventory_opened, etc

var _delta: float