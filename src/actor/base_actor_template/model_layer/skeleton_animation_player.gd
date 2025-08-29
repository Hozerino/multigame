extends AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for anim_name in get_animation_list():
		for anim_name_2 in get_animation_list():
			if anim_name.begins_with("walk") and anim_name_2.begins_with("walk"):
				set_blend_time(anim_name, anim_name_2, 1.5)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
