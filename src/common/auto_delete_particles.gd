extends GPUParticles3D
class_name AutoDeleteParticles

var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	add_child(_timer)
	_timer.set_wait_time(self.get_lifetime())
	_timer.timeout.connect(_on_timer_timeout)
	_timer.start()

func _on_timer_timeout():
	queue_free()
