extends SceneTree
const Battle = preload("res://engine/match.gd")
const Archive = preload("res://engine/archive.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Battle.new(i)
		var troop = g.find(0, "Pike")[0]
		var patrol = [Vector2i(16, 19), Vector2i(18, 10), Vector2i(21, 6)]
		g.order([troop], "move", patrol[0])
		g.order([troop], "march", patrol[1], 0, true)
		g.order([troop], "attack", null, 9088, true)
		g.order([troop], "move", patrol[2], 0, true)
		assert(troop.orders.size() == 3)
		var restored = Archive.world(Archive.snapshot(g, Lord.new()))[0]
		assert(restored.actors[troop.id].orders == troop.orders)
		var passed = []
		for tick in 244:
			g.step()
			for tile in patrol:
				if tile not in passed and troop.pos.distance_to(Vector2(tile)) < .25:
					passed.append(tile)
		assert(troop.orders.is_empty() and troop.mode == "guard")
		assert(passed == patrol, str(i, passed))
		g.order([troop], "move", patrol[0])
		for j in g.MAX_ORDERS:
			assert(g.order([troop], "move", patrol[j % 3], 0, true))
		assert(not g.order([troop], "move", patrol[1], 0, true))
		g.order([troop], "hold")
		assert(troop.mode == "hold" and troop.orders.is_empty())
		var cart = g.find(0, "Cart")[0]
		var mine = Vector2i(7, 28)
		g.order([cart], "move", Vector2i(15, 21))
		g.order([cart], "harvest", mine, 0, true)
		for tick in 145:
			g.step()
		assert(cart.mode == "harvest" and cart.mine == mine and g.income[0] >= 75)
	print("Waypoints, ordered march, skipped dead targets, save, interruption and cart dispatch passed")
	quit()
