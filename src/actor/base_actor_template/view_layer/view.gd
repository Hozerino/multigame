extends Node3D
class_name ActorView

##### INJECTION! #####
@export var model: ActorModel

func _ready() -> void:
	$Alpha_Joints.skeleton = model.skeleton.get_path()
	$Alpha_Surface.skeleton = model.skeleton.get_path()

# pega as info do model (skeleton, resources, whatever) e apresenta
# seja na skin do boneco ou no HUD
func _process(_delta):
	pass
