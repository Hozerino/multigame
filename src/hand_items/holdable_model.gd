extends Node3D
class_name HoldableModel


@export_group("IK Settings")
@export var USES_IK := false
@export var KEEP_IK_ON_ACTIONS := false

@export_group("Actions")
@export_enum("TAP", "HOLD") var PRIMARY_MODE: String = "TAP"
@export_enum("TAP", "HOLD") var SECONDARY_MODE: String = "TAP"

@export_group("")
@export var SLOT := "BOTH_HANDS" # or LEFT_HAND or RIGHT_HAND
@onready var right_hand_grip = $RightHandGrip
@onready var left_hand_grip = $LeftHandGrip

@export var holder: ActorModel

@onready var right_grip_offset: Transform3D = transform * right_hand_grip.transform.affine_inverse()
@onready var left_grip_offset: Transform3D = transform * left_hand_grip.transform.affine_inverse()

var _current_mode := "RIGGED" # or "DYNAMIC"
var _holding_primary := false
var _holding_secondary := false

# INTERFACE quando setta o bonheco
func _set_holder(new_holder: ActorModel):
	pass

# INTERFACE atira, toma suco, whatever
func primary(input: InputData):
	# shoot something maybe?
	pass

# INTERFACE
func secondary(input: InputData):
	# defend something maybe?
	pass
		
func update(input: InputData, delta: float) -> void:
	_update_current_mode()
	if holder.current_state.CAN_INTERACT_WITH_HAND_ITEMS:
		_process_input(input)
	match _current_mode:
		"RIGGED": self.global_transform = get_parent().global_transform * right_grip_offset
		"DYNAMIC": _update_dynamic_position(delta)
	_logic_update()

func _lerp_toward(target_transform: Transform3D, weight: float):
	self.global_transform = self.global_transform.interpolate_with(target_transform, weight)

func _process_input(input_data: InputData):
	if input_data.combat_actions.has("PRIMARY"):
		if !(PRIMARY_MODE == "TAP" and _holding_primary):
			primary(input_data)
		_holding_primary = true
	else:
		_holding_primary = false
		if input_data.combat_actions.has("SECONDARY"):
			if !(SECONDARY_MODE == "TAP" and _holding_secondary):
				secondary(input_data)
			_holding_secondary = true
		else: _holding_secondary = false


func set_holder(new_holder: ActorModel):
	self.holder = new_holder
	_set_holder(new_holder)

func _update_current_mode():
	if USES_IK and (holder.current_state.CAN_INTERACT_WITH_HAND_ITEMS or KEEP_IK_ON_ACTIONS):
		_current_mode = "DYNAMIC"
	else:
		_current_mode = "RIGGED"

# defaults to hip position
func _update_dynamic_position(delta: float):
	global_transform = holder.area_awareness.right_hip_position.global_transform

func _logic_update():
	pass
#func _process(_delta):
#	if Engine.is_editor_hint():
#		self.global_transform = get_parent().global_transform * right_grip_offset
