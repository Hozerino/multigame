extends Area3D
class_name Hitbox

@export var model: ActorModel

func _physics_process(_delta):
	if has_overlapping_areas():
		for area in get_overlapping_areas():
			on_area_contact(area)

func on_area_contact(area : Node3D):
	if area is Hurtbox and (area as Hurtbox).is_attacking: # se a area ta atacando msm
		area = area as Hurtbox
		model.current_state.react_on_hit(area.get_damage_data())

func hit(damage: DamageData):
	model.current_state.react_on_hit(damage)