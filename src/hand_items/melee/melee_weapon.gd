extends HoldableModel
class_name MeleeWeapon

var is_attacking = false

@onready var initial_transform: Transform3D = self.transform

func primary(input: InputData):
	input.desired_states.append("SLASH_1")

func secondary(input: InputData):
	pass
