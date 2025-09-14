extends Node3D
class_name ActorModel

@onready var controller: ActorController = $".."
@onready var animation_player: AnimationPlayer = $SkeletonAnimationPlayer
@onready var skeleton: GeneralSkeleton = $GeneralSkeleton
@onready var hitbox: Hitbox = %Hitbox

@onready var combat_service :CombatService = $CombatService
@onready var area_awareness :AreaAwareness = $AreaAwareness

@export var stats: ActorModelStats

var last_known_input_data: InputData

var states_table: Dictionary[String, ActorState]

var states_priority_table: Dictionary[String, int] = {
		"IDLE": 0,
		"CROUCH_IDLE": 1,

		# walking
		"WALK": 1,
		"WALK_LEFT": 2,
		"WALK_RIGHT": 2,
		"WALK_BACK": 3,

		"CROUCH_WALK": 4,

		# sprint
		"SPRINT": 8,
		"SLIDE": 9,
		"CHANGE_ITEM": 10,
		"SLASH_1": 11,
		"RIGHT_PUNCH": 11,
		"LEFT_PUNCH": 11,
		"MIDAIR": 20,
		"DEAD": 1000
	}

var current_state: ActorState

signal on_state_changed
signal on_hit(damage_data: DamageData)

func _ready() -> void:
	for node in Utils.get_all_children($States):
		if(node is ActorState):
			# validation
			if states_table.get(node.name):
				assert(false, "Oops, node with id=%s already registered." % [node.name])
			states_table[node.name] = node
			node.initialize_combos()
	assert(states_table.size() > 0, "No states for the model " + str(get_path()))
	assert(states_priority_table.size() > 0, "Please create a priority table in " + str(get_path()))
	inject_dependencies()
	pass

func tick(input : InputData, delta : float):
	last_known_input_data = input
	combat_service.tick(input, delta)
	var next_state_name :String = current_state.default_transition_logic(input)
	if next_state_name != "" and next_state_name != current_state.name:
		switch_to(next_state_name, input)
	current_state.update(input, delta)
	stats.tick(delta)
	
	combat_service.update_positions(delta)

func switch_to(next_state_name : String, input : InputData = null):
	if current_state:
		print("%s -> %s" % [current_state.name, next_state_name] )
		current_state.exit()
	current_state = states_table[next_state_name]
	if not current_state.RAGDOLL_MODE:
		animation_player.play(current_state.ANIMATION_NAME)
	current_state.enter(input)
	on_state_changed.emit()

func inject_dependencies():
	for state: ActorState in states_table.values():
		state.model = self
		state.controller = self.controller

func sort_by_priority(desired_states: Array[String]):
	desired_states.sort_custom(_custom_priority_sort)

func _custom_priority_sort(a: String, b: String) -> bool:
	return states_priority_table.get(a, 0) > states_priority_table.get(b, 0)

func get_priority(state_name: String):
	return states_priority_table.get(state_name, -1)

func late_state_register(state: ActorState):
	if not states_table[state.name]:
		states_table[state.name] = state
		return true # registrado
	return false # ja existia
