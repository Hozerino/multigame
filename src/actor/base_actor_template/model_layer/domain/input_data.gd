class_name InputData extends Resource

var desired_states: Array[String] = []
var combat_actions: Array[String] = []

# [x, y, z, yaw, pitch etc]
var input_direction : Vector2 = Vector2.ZERO
var camera_rotation : Vector3 = Vector3.ZERO

var user_interface: Array[String] =[] # hotbar_1, hotbar_2, inventory_opened, etc
