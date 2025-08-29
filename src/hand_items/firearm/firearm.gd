extends HoldableModel
class_name Firearm

var is_ads = false
@export var interval_between_shots = 0.09

# Recoil properties
@export var recoil_strength := 4.0
@export var recoil_speed := 6.0
@export var time_to_recover := 0.5
@export var recover_curve: Curve

# Recoil pattern properties
@export var vertical_recoil_ratio := 0.7  # How much recoil is vertical vs horizontal
@export var position_kick_ratio := 0.15   # How much of recoil is positional vs rotational
@export var upward_bias := 0.8           # How much positional kick is upward vs backward

# Track last shot time and recoil state
var last_shot_time = 0.0
var current_recoil_rotation := Vector2.ZERO
var current_position_offset := Vector3.ZERO
var recoil_progress := 0.0  # 0 to 1, where 1 is fully recovered
var is_recoiling := false
var recoil_direction := Vector2.ZERO  # Current direction of recoil

@onready var muzzle_raycast: RayCast3D = $MuzzleRaycast
@onready var original_position := position

func primary(input: InputData):
	# Check if enough time has passed since last shot
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_shot_time >= interval_between_shots:
		# Update last shot time and shoot
		last_shot_time = current_time
		shoot()
		apply_recoil()

func secondary(input: InputData):
	if not is_ads:
		is_ads = true
	else:
		is_ads = false

func _process(delta):
	# Update recoil state
	update_recoil(delta)

func _update(input: InputData) -> void:
	var target_transform: Transform3D
	if is_ads:
		target_transform = holder.area_awareness.ads_position.global_transform
	else:
		target_transform = holder.area_awareness.right_hip_position.global_transform
		target_transform.rotated(Vector3.RIGHT, input.camera_rotation.y)

	# Apply current recoil rotation to the target transform
	target_transform = target_transform.rotated_local(Vector3.RIGHT, -current_recoil_rotation.x)
	target_transform = target_transform.rotated_local(Vector3.UP, current_recoil_rotation.y)

	# Apply position offset
	target_transform.origin += target_transform.basis.y * current_position_offset.y
	target_transform.origin += target_transform.basis.z * current_position_offset.z

	_lerp_toward(target_transform, 0.7)

func apply_recoil():
	# Calculate recoil intensity (reduced when ADS)
	var intensity = recoil_strength * (0.6 if is_ads else 1.0)

	# Determine recoil direction with some randomness but mostly upward
	var random_angle = randf_range(-0.3, 0.3)  # Small random angle variation
	recoil_direction = Vector2(0, -1).rotated(random_angle)  # Mostly upward with slight variation

	# Calculate rotational recoil
	var rotational_recoil = intensity * (1.0 - position_kick_ratio)
	var vertical_recoil = rotational_recoil * vertical_recoil_ratio
	var horizontal_recoil = rotational_recoil * (1.0 - vertical_recoil_ratio) * (1.0 if randf() > 0.5 else -1.0)

	# Calculate positional kick (recoil)
	var positional_recoil = intensity * position_kick_ratio
	var upward_kick = positional_recoil * upward_bias
	var backward_kick = positional_recoil * (1.0 - upward_bias)

	# Reset recoil progress and start new recoil cycle
	recoil_progress = 0.0
	is_recoiling = true

	# Apply recoil immediately based on recoil_speed
	current_recoil_rotation.x += vertical_recoil * recoil_speed * 0.01
	current_recoil_rotation.y += horizontal_recoil * recoil_speed * 0.01

	# Apply position offset (mostly upward with some backward movement)
	current_position_offset.y += upward_kick * recoil_speed * 0.01  # Up
	current_position_offset.z -= backward_kick * recoil_speed * 0.01  # Back

func update_recoil(delta):
	if is_recoiling:
		# Update recoil progress
		recoil_progress += delta / time_to_recover
		recoil_progress = clamp(recoil_progress, 0.0, 1.0)

		# Calculate recovery factor from curve
		var recovery_factor = 1.0
		if recover_curve:
			recovery_factor = recover_curve.sample(recoil_progress)
		else:
			# Default linear recovery if no curve is provided
			recovery_factor = 1.0 - recoil_progress

		# Apply recovery to rotation
		current_recoil_rotation.x = lerp(current_recoil_rotation.x, 0.0, recovery_factor * delta * recoil_speed)
		current_recoil_rotation.y = lerp(current_recoil_rotation.y, 0.0, recovery_factor * delta * recoil_speed)

		# Apply recovery to position
		current_position_offset.y = lerp(current_position_offset.y, 0.0, recovery_factor * delta * recoil_speed * 0.8)
		current_position_offset.z = lerp(current_position_offset.z, 0.0, recovery_factor * delta * recoil_speed * 0.8)

		# Check if recoil is complete
		if recoil_progress >= 1.0 and current_recoil_rotation.length() < 0.01 and current_position_offset.length() < 0.01:
			is_recoiling = false
			current_recoil_rotation = Vector2.ZERO
			current_position_offset = Vector3.ZERO

func shoot():
	muzzle_raycast.force_raycast_update()
	var ignored_hitboxes = [holder.hitbox]
	if muzzle_raycast.is_colliding():
		var collider = muzzle_raycast.get_collider()
		var collision_point = muzzle_raycast.get_collision_point()
		if collider and collider is Hitbox and !collider in ignored_hitboxes:
			print("acertei %s" % collider.name)
			var damage := DamageData.new()
			damage.amount = 0.0
			damage.position = collision_point
			damage.impact_normal = -muzzle_raycast.get_collision_normal()
			damage.damage_type = DamageData.DamageType.BULLET
			(collider as Hitbox).hit(damage)
