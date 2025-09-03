# Provavelmente vc nao precisa mexer nesse script
# a nao ser na injecao de dependencias
extends CharacterBody3D
class_name ActorController

# A magia acontece aqui, ce escolhe as implementacoes que quiser <3
# (mas se for mudar, muda o node no editor ne)
@onready var input_gatherer_service: InputGatherer = $InputGatherer
@onready var model: ActorModel = $ActorModel
@onready var view: ActorView = $ActorView
@onready var camera_mount = $CameraMount

func _ready():
	view.model = model
	model.switch_to("IDLE")
	assert(model.current_state != null, "Please be sure to set an initial state for the model. If you already did that, sorry")

func _physics_process(delta: float) -> void:
	var input: InputData = input_gatherer_service.gather_input(delta)
	model.tick(input, delta)
