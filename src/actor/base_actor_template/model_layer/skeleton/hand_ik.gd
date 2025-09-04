extends GodotIK
class_name HandIK

@onready var effector: GodotIKEffector = $Effector

var _target: Node3D

func set_target(target: Node3D):
	_target = target

func _physics_process(delta: float) -> void:
	if _target:
		effector.global_transform = _target.global_transform
