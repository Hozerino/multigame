extends ActorView
class_name DummyMobView


func _process(_delta):
	super._process(_delta)
	$Label3D.text = DummyBehaviour.BehaviourState.keys()[(model.controller.input_gatherer_service as DummyBehaviour).current_state]
