extends Node3D
class_name HoldableModel

@export var USES_IK := false
@export var SLOT := "BOTH_HANDS" # or LEFT_HAND or RIGHT_HAND
@export var INTERACTABLE := true
@export_enum("TAP", "HOLD") var PRIMARY_MODE: String = "TAP"
@export_enum("TAP", "HOLD") var SECONDARY_MODE: String = "TAP"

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
# INTERFACE
func _update(input: InputData):
	if(_current_mode == "RIGGED"):
		return

func update(input: InputData) -> void:
	if not USES_IK or not top_level:
		_current_mode = "RIGGED"
		self.global_transform = get_parent().global_transform * right_grip_offset
	else:
		_current_mode = "DYNAMIC"
	_update(input)

func _lerp_toward(target_transform: Transform3D, weight: float):
	self.global_transform = self.global_transform.interpolate_with(target_transform, weight)

func process_input(input_data: InputData):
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

#func _process(_delta):
#	if Engine.is_editor_hint():
#		self.global_transform = get_parent().global_transform * right_grip_offset
