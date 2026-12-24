extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var g = a.game
	var c = g.find(0, "Cart")[0]
	var cart = a.stage.company.actors[c.id]
	var steps = []
	var loaded = false
	var door = a.stage.company.actors[g.castles[0].id].get_child(0)
	var left = door.get_child(0)
	var right = door.get_child(1)
	assert(is_zero_approx(right.rotation.y))
	var swung = false
	for tick in 100:
		a.tick_game()
		a.field.blend = 1.
		a.field.animate(.1)
		assert(absf(right.rotation.y + left.rotation.y) < .0001)
		if right.rotation.y > 1.2:
			swung = true
		var chunks = a.stage.effects.ore.count
		if chunks and not chunks in steps:
			steps.append(chunks)
		if c.cargo > 0:
			assert(chunks == 0 and cart.joints.load.visible and g.income[0] == 0)
			loaded = true
		if g.income[0] > 0:
			break
	assert(not cart.joints.load.visible and loaded)
	assert(g.income[0] == 75 and steps.size() == 8)
	assert(swung and right.rotation.y > 1.2)
	assert(a.stage.effects.atmosphere.transfers.size() == 1 and a.stage.effects.ore.count > 0)
	for i in 15:
		a.tick_game()
		a.field.animate(.1)
	assert(is_zero_approx(right.rotation.y) and a.stage.effects.atmosphere.transfers.is_empty())
	print("Eight loading stages, cargo ride, hinged gates and deposit on arrival passed")
	quit()
