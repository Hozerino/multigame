@tool
extends CSGCombiner3D

@export_enum("LEFT", "RIGHT", "DEBUG_ALL") var side = "DEBUG_ALL"

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		for c: CSGBox3D in get_children():
			if side == "DEBUG_ALL":
				c.visible = true
				return
			if side == "LEFT" and not c.name.contains("LEFT"):
				c.visible = false

			if side == "RIGHT" and not c.name.contains("RIGHT"):
				c.visible = false
	else:
		queue_free()
		pass