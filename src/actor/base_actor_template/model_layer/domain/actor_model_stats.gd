class_name ActorModelStats extends Resource

@export var MAX_HEALTH: float = 100.0
@export var MAX_STAMINA: float = 100.0
@export var BASE_WALKING_SPEED: float = 100.0

@export var health_regen_rate: float = 1.0 # por segundo
@export var stamina_regen_rate: float = 5.0 # por segundo

var current_health: float = MAX_HEALTH
var current_stamina: float = MAX_STAMINA
var current_walking_modifier

func can_pay(state: ActorState) -> bool:
	# aqui vc faz tipo:
	# return self.current_stamina >= state.stamina_cost
	return true

func pay(state: ActorState) -> bool:
	if not can_pay(state):
		print("tentou dar pay() em algo q nao podia bro...")
		return false

	# faz o que tem que fazer aqui:
	#current_stamina -= state.stamina_cost
	return true

# regen de vida, stamina, whateva
func tick(delta: float):
	pass

func receive_damage(dmg: float):
	current_health -= dmg
	if current_health < 0:
		current_health = 0
