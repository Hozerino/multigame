@tool
extends HoldableModel
class_name Firearm

signal shot

var is_ads = false
var is_lifted = false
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
var can_shoot := true

var trigger_being_pressed = false

@onready var muzzle_raycast: RayCast3D = $MuzzleRaycast
@onready var ads_center_offset: Transform3D = $ADSCenter.global_transform.inverse()

func _ready() -> void:
	top_level = true
	ads_center_offset = $ADSCenter.transform.inverse()

func primary(input: InputData):
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_shot_time >= interval_between_shots:
		last_shot_time = current_time
		shoot()

func secondary(input: InputData):
	is_ads = !is_ads


func _logic_update() -> void:
	if(!holder.current_state.CAN_INTERACT_WITH_HAND_ITEMS):
		is_ads = false
	# Cast a Raycast3D from the holder.area_awareness.ads_position tocolliding with something, set is_lifted to true!
	var raycast_query := _build_obstacle_raycast_with_offset(0.3)
	var collision :=     get_world_3d().direct_space_state.intersect_ray(raycast_query)
	if collision.has("collider") and collision["collider"] != holder.controller:
		is_lifted = true
		is_ads = false
	else:
		is_lifted = false

# TODO mt importante, adicionar DELTA!!!
func _update_dynamic_position(delta: float):
#	handle_recoil()
#	handle_lifted()
	handle_general_position(delta)

func handle_general_position(delta: float):
	var target_transform: Transform3D
	if is_ads and not is_lifted:
		var ads_world := holder.area_awareness.ads_position.global_transform
		target_transform = ads_world * ads_center_offset
	else:
		target_transform = holder.area_awareness.right_hip_position.global_transform

	# Add interpolation for smoother movement
	var interpolation_speed = 20.0  # Adjust this value to control responsiveness
	global_transform = target_transform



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
			damage.impact_normal = muzzle_raycast.get_collision_normal()
			damage.damage_type = "BULLET"
			(collider as Hitbox).hit(damage)
			ignored_hitboxes.append(collider as Hitbox)


func _build_obstacle_raycast_with_offset(offset: float) -> PhysicsRayQueryParameters3D:
	var origin: Vector3 = holder.skeleton.head_bone.global_position
	var target: Vector3 = holder.area_awareness.ads_position.global_position

	# direction from head to ADS
	var dir: Vector3 = (target - origin).normalized()

	# extend the target by some offset (e.g., 0.5 meters)
	var extended_target: Vector3 = target + dir * offset

	return PhysicsRayQueryParameters3D.create(origin, extended_target)


	#func handle_recoil():
	#	var recoil_transform := global_transform
	#	_recoil_offset = _recoil_offset.lerp(Vector2.ZERO, clamp(recoil_recover_speed, 0.0, 1.0))
	#
	#	if _recoil_offset != Vector2.ZERO:
	#		var right_axis: Vector3 = Vector3.RIGHT
	#		var up_axis: Vector3 = Vector3.UP
	#
	#		recoil_transform = global_transform.rotated_local(right_axis, -_recoil_offset.y)
	#		recoil_transform = global_transform.rotated_local(up_axis, _recoil_offset.x)
	#		_lerp_toward(recoil_transform, 0.8)
	#
	#func handle_lifted():
	#	var lifted_transform := global_transform
	#	if is_lifted:
	#	#		_lerp_toward(global_transform.rotated_local(Vector3.RIGHT, deg_to_rad(-75)), 0.5)
	#		lifted_transform = global_transform.rotated_local(Vector3.RIGHT, deg_to_rad(-75))
	#	_lerp_toward(lifted_transform, 0.7)
