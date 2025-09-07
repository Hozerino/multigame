@tool
extends HoldableModel
class_name Firearm

signal shot

var is_ads = false
@export_group("Shooting Settings")
@export var interval_between_shots := 0.09

# Recoil configuration
@export_group("Recoil Settings")
@export var h_recoil_strength: float = .2 # (radians)
@export var v_recoil_strength: float = .5 # vertical kick per shot (radians)
@export_range(0.0, 1.0, 0.01) var ads_recoil_modifier: float = 0.6  # 0..1, lower = tighter ADS
@export var recoil_recover_speed: float = 6.0        # how quickly recoil returns to zero (1/s)
@export var h_recoil_randomness: float = 0.5         # 0..1 random spread to L/R

var last_shot_time := 0.0
var _recoil_offset: Vector2 = Vector2.ZERO           # x = horizontal (yaw), y = vertical (pitch)
var _last_update_time := 0.0
var can_shoot := true

var trigger_being_pressed = false

@onready var muzzle_raycast: RayCast3D = $MuzzleRaycast
@onready var ads_center_offset: Transform3D = transform * $ADSCenter.transform.affine_inverse()

func _ready() -> void:
	top_level = true

func primary(input: InputData):
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_shot_time >= interval_between_shots:
		last_shot_time = current_time
		shoot()

func secondary(input: InputData):
	is_ads = !is_ads


func _update(input: InputData) -> void:
	if(!INTERACTABLE):
		is_ads = false
	# --- keep your existing base transform logic untouched ---
	var target_transform: Transform3D
	if is_ads:
		target_transform = holder.area_awareness.ads_position.global_transform * ads_center_offset
	else:
		target_transform = holder.area_awareness.right_hip_position.global_transform
#		target_transform.rotated(Vector3.RIGHT, input.camera_rotation.y)

	# --- recoil recovery (time-based, independent of engine processing flags) ---
	var now := Time.get_ticks_msec() / 1000.0
	var dt := 0.016
	if _last_update_time > 0.0:
		dt = clamp(now - _last_update_time, 0.0, 0.05)
	_last_update_time = now

	_recoil_offset = _recoil_offset.lerp(Vector2.ZERO, clamp(recoil_recover_speed * dt, 0.0, 1.0))

	# --- apply recoil as LOCAL rotations ---
	if _recoil_offset != Vector2.ZERO:
#		var right_axis: Vector3 = target_transform.basis.x.normalized() # pitch
#		var up_axis: Vector3 = target_transform.basis.y.normalized()    # yaw
		var right_axis: Vector3 = Vector3.RIGHT
		var up_axis: Vector3 = Vector3.UP

		# Flip vertical sign so recoil kicks weapon upward instead of downward
		target_transform = target_transform.rotated_local(right_axis, -_recoil_offset.y)
		target_transform = target_transform.rotated_local(up_axis, _recoil_offset.x)


	# --- smooth blend toward the final transform ---
	_lerp_toward(target_transform, 0.5)


func shoot():
	# Recoil impulse - FIXED: Now properly generates both left and right recoil
	var mult := (ads_recoil_modifier if is_ads else 1.0)

	# Generate random value between -1 and 1, then scale by randomness factor
	var h_rand := (randf() - 0.5) * 2.0 * h_recoil_randomness

	_recoil_offset.x += h_recoil_strength * mult * h_rand
	_recoil_offset.y += v_recoil_strength * mult

	# Existing shot logic
	shot.emit()
	muzzle_raycast.force_raycast_update()
	var ignored_hitboxes = [holder.hitbox]
	if muzzle_raycast.is_colliding():
		var collider = muzzle_raycast.get_collider()
		var collision_point = muzzle_raycast.get_collision_point()
		if collider and collider is Hitbox and !collider in ignored_hitboxes:
			print("acertei %s" % collider.name)
			var damage := DamageData.new()
			damage.amount = 8.0
			damage.position = collision_point
			damage.impact_normal = -muzzle_raycast.get_collision_normal()
			damage.damage_type = "BULLET"
			(collider as Hitbox).hit(damage)
			ignored_hitboxes.append(collider as Hitbox)
			
#func _process(delta: float) -> void:
#	super._process(delta)
#	if Engine.is_editor_hint() and get_parent() is Node3D and top_level:
#		print("dynamic")
#		var target_transform = get_parent().global_transform * ads_center_offset
#		target_transform.rotated(Vector3.RIGHT, 0) # (left as-is)
#		global_transform = target_transform
