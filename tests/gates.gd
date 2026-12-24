extends SceneTree

const Battle = preload("res://engine/match.gd")


func run_delivery(g, side, name):
	var cart = g.find(side, "Cart")[0]
	var deposit = 0
	var walked = 0.
	var income = g.income[side]
	var old = cart.pos
	for i in 125:
		var loaded = cart.cargo > 0
		g.step()
		if loaded:
			walked += cart.pos.distance_to(old)
		old = cart.pos
		if g.income[side] > income:
			deposit = g.income[side] - income
			break
	assert(deposit == 75, str(name, " stalled near ", cart.pos))
	return walked


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		for side in 2:
			var g = Battle.new(i)
			var cart = g.find(side, "Cart")[0]
			var gates = g.receiving_gates(g.castles[side])
			var distance = run_delivery(g, side, "normal route")
			assert(distance > 2.8 and Vector2i(cart.pos.round()) == gates[0])
			# Let the cart leave, then close both castle gates.
			for j in 10:
				g.step()
			assert(Vector2i(cart.pos.round()) not in gates)
			for gate in gates:
				g.spawn("Tower", side, gate)
			run_delivery(g, side, "alternative route")
			assert(g.land.field(Vector2i(g.castles[side].pos), 2)[Vector2i(cart.pos.round())] == 0)
			var h = Battle.new(i)
			var p = Vector2i(16, 15) if side == 0 else h.land.mirror(Vector2i(16, 15))
			var depot = h.spawn("Depot", side, p)
			var c = h.find(side, "Cart")[0]
			c.pos = Vector2(14, 15) if side == 0 else Vector2(h.land.mirror(Vector2i(14, 15)))
			c.cargo = 75
			h.step()
			assert(h.actors.has(depot.id) and h.income[side] == 75 and c.cargo == 0)
	print("Gates, blocked approaches and depot deliveries for both lords on all maps passed")
	quit()
