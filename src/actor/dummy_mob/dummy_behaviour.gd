extends InputGatherer
class_name DummyBehaviour

@export var me: ActorController

enum BehaviourState {
	IDLE,
	RUNNING_TOWARDS_PLAYER
}

@export var current_state: BehaviourState = BehaviourState.RUNNING_TOWARDS_PLAYER
var _target: ActorController

func gather_input(delta: float)-> InputData:
	think()
	var input = InputData.new()

	match current_state:
		BehaviourState.RUNNING_TOWARDS_PLAYER:
			run_towards_player(input)
		BehaviourState.IDLE:
			idle(input)
	return input


func think():
	_target = (get_parent() as DummyMobController).target
	if (_target):
		current_state = BehaviourState.RUNNING_TOWARDS_PLAYER
	else:
		current_state = BehaviourState.IDLE


func run_towards_player(input: InputData):
	if _target:
		var dir: Vector3 = (_target.global_position - me.global_position)
		dir.y = 0
		dir = dir.normalized()
		var yaw = atan2(-dir.x, -dir.z) # option A

		# olha pro player
		input.camera_rotation = Vector3(0.0, yaw, 0.0)

		# corre pra frente
		input.input_direction = Vector2(0, -1)
		input.desired_states.append("SPRINT")


func idle(input: InputData):
	input.desired_states.append("IDLE")
	pass
