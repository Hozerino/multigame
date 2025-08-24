class_name ActorModelStats extends Resource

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
