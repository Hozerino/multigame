extends Area3D
class_name Hurtbox

var is_attacking : bool = false
var ignore_hitboxes: Array[Hitbox] = []

@export var DAMAGE := 0.0
@export_enum("BULLET", "SLASH", "BLUNT") var DAMAGE_TYPE := "BLUNT"

func get_damage_data() -> DamageData:
	# set var position: Vector3
	#var impact_normal: Vector3
	var dmg = DamageData.new()
	dmg.position = global_transform.origin
	# TODO fix normal
	dmg.impact_normal = -global_transform.basis.z.normalized()
	dmg.damage_type = DAMAGE_TYPE
	dmg.amount = DAMAGE
	return dmg
