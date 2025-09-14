extends Node3D
class_name FirearmView

@export var MUZZLE_LIGHT_DURATION := 0.2

@onready var firearm_model: Firearm = get_parent() as Firearm
@export var muzzle_smoke_scene: PackedScene = preload("res://src/hand_items/firearm/view/muzzle_smoke.tscn")
@onready var muzzle_light = $MuzzleLight

func _ready() -> void:
	top_level = true
	firearm_model.shot.connect(_on_firearm_shot)

func _on_firearm_shot():
	# instantiate muzzle flash as top level node
#	var muzzle_smoke: GPUParticles3D = muzzle_smoke_scene.instantiate() as GPUParticles3D
#	get_tree().current_scene.add_child(muzzle_smoke)
#	muzzle_smoke.global_transform = firearm_model.muzzle_raycast.global_transform
#	muzzle_smoke.emitting = true
	# light muzzle_light for MUZZLE_LIGHT_DURATION
	muzzle_light.visible = true
	await get_tree().create_timer(MUZZLE_LIGHT_DURATION).timeout
	muzzle_light.visible = false

func _process(delta: float) -> void:
	self.global_transform = self.global_transform.interpolate_with(firearm_model.global_transform, 0.9)
