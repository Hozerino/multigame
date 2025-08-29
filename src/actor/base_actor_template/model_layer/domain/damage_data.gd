extends Resource
class_name DamageData

enum DamageType {
	BULLET,
	SLASH
}

var damage_type: DamageType
var amount: float
var position: Vector3
var impact_normal: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
