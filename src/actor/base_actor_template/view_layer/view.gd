extends Node3D
class_name ActorView

##### INJECTION! #####
@export var model: ActorModel

@export var blood_scene: PackedScene = preload("res://src/actor/base_actor_template/view_layer/blood_effect.tscn")

func _ready() -> void:
	$Alpha_Joints.skeleton = model.skeleton.get_path()
	$Alpha_Surface.skeleton = model.skeleton.get_path()
	model.on_hit.connect(emit_blood)

# pega as info do model (skeleton, resources, whatever) e apresenta
# seja na skin do boneco ou no HUD
func _process(_delta):
	pass

func emit_blood(dmg: DamageData):
	print("sangrando")
	var blood: GPUParticles3D = blood_scene.instantiate()
	get_tree().current_scene.add_child(blood)
	blood.global_position = dmg.position
	blood.global_transform.basis.z = dmg.impact_normal.normalized()
	blood.global_transform = blood.global_transform.orthonormalized()
