extends Node3D
class_name FirearmView

@onready var firearm_model: Firearm = get_parent() as Firearm
@export var muzzle_flash_scene: PackedScene = preload("res://src/hand_items/firearm/view/muzzle_flash.tscn")

func _ready() -> void:
	firearm_model.shot.connect(_on_firearm_shot)

func _on_firearm_shot():
	pass
	# instantiate muzzle flash as top level node
	#var muzzle_flash_instance = muzzle_flash_scene.instantiate() as GPUParticles3D
	#get_tree().current_scene.add_child(muzzle_flash_instance)
	#muzzle_flash_instance.global_transform = firearm_model.muzzle_raycast.global_transform
	#muzzle_flash_instance.emitting = true
	## queue free after 0.5 seconds
	#muzzle_flash_instance.call_deferred("queue_free", muzzle_flash_instance.lifetime)
