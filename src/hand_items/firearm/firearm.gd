extends HoldableModel
class_name Firearm

var is_ads = false
@export var ADS_DISTANCE = 0.5

func primary(input: InputData):
	# rotate transform up to imitate recoil
	# TODO add some random spread
	var recoil_strength = 0.6
	var recoil_rot = Basis(Vector3.RIGHT, -recoil_strength)
	self.global_transform = self.global_transform.rotated_local(Vector3.RIGHT, -recoil_strength)
	print("pew")

func secondary(input: InputData):
	if not is_ads:
		is_ads = true
	else:
		is_ads = false

func _update(input: InputData) -> void:
	var target_transform: Transform3D
	if is_ads:
		target_transform = holder.area_awareness.ads_position.global_transform
	else:
		target_transform = holder.area_awareness.right_hip_position.global_transform
		target_transform.rotated(Vector3.RIGHT, input.camera_rotation.y)

	_lerp_toward(target_transform, 0.4)


func add_sway_based_on_chest_movement(input: InputData):
	var chest_transform = holder.skeleton.head_bone.global_transform
	# Calcula o sway baseado na rotação do peito
	var sway_strength = 0.02
	var sway_rot = Basis(Vector3.UP, chest_transform.basis.get_euler().y * sway_strength)
	self.transform.basis = sway_rot * self.transform.basis
