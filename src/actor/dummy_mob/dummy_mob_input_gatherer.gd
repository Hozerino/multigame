extends InputGatherer

func gather_input(delta: float) -> InputData:
	var res: InputData = InputData.new()
	res.camera_rotation = Vector3.FORWARD
	res.desired_states.append("IDLE")
	return res