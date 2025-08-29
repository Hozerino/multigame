extends HoldableModel
class_name Firearm

@export var interval_between_shots = 0.2

# Track last shot time
var last_shot_time = 0.0
var is_ads = false

@onready var muzzle_raycast: RayCast3D = $MuzzleRaycast

func primary(input: InputData):
	# Check if enough time has passed since last shot
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_shot_time >= interval_between_shots:
		# Update last shot time and shoot
		last_shot_time = current_time
		shoot()
		var recoil_strength = 0.6
		self.global_transform = self.global_transform.rotated_local(Vector3.RIGHT, -recoil_strength)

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

	_lerp_toward(target_transform, 0.7)

func add_sway_based_on_chest_movement(input: InputData):
	var chest_transform = holder.skeleton.head_bone.global_transform
	var sway_strength = 0.02
	var sway_rot = Basis(Vector3.UP, chest_transform.basis.get_euler().y * sway_strength)
	self.transform.basis = sway_rot * self.transform.basis

func shoot():
	muzzle_raycast.force_raycast_update()
	var ignored_hitboxes = [holder.hitbox]
	if muzzle_raycast.is_colliding():
		var collider = muzzle_raycast.get_collider()
		var collision_point = muzzle_raycast.get_collision_point()
		if collider and collider is Hitbox and !collider in ignored_hitboxes:
			print("acertei %s" % collider.name)
			var damage := DamageData.new()
			damage.amount = 30.0
			damage.position = collision_point
			damage.impact_normal = -muzzle_raycast.get_collision_normal()
			damage.damage_type = DamageData.DamageType.BULLET
			(collider as Hitbox).hit(damage)
			ignored_hitboxes.append((collider as Hitbox))