extends SceneTree
const Battle = preload("res://engine/match.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var game = Battle.new(i)
		assert(game.train(0, "Bow") == "Needs Hall")
		assert(game.build(0, "Hall", Vector2i(8, 20)) != "")
		assert(game.build(0, "Hall", Vector2i(4, 17)) == "")
		assert(game.gold[0] == 590)
		for t in 100:
			game.step()
			var wagon = game.find(0, "Cart")[0]
			assert(not game.land.mines.has(Vector2i(wagon.pos.round())))
			if wagon.loading > 0:
				assert(game.land.field(wagon.mine, 0)[Vector2i(wagon.pos.round())] == 0)
		assert(game.income[0] >= 75)
		assert(game.income[1] >= 75)
		assert(game.train(0, "Pike") == "")
		game.cancel(game.find(0, "Hall")[0])
		assert(game.gold[0] == 590 + game.income[0])
		assert(game.train(0, "Bow") == "")
		for t in 60:
			game.step()
		assert(game.find(0, "Bow").size() == 2)
		var mine = Vector2i(7, 28)
		game.order([game.castles[0]], "harvest", mine)
		assert(game.train(0, "Cart") == "")
		for t in 62:
			game.step()
		var cart = game.find(0, "Cart").back()
		assert(cart.mine == mine)
		game.order([cart, game.find(0, "Pike")[0]], "march", Vector2i(23, 18))
		assert(cart.mode == "harvest" and cart.mine == mine)
		game.order([game.castles[0]], "move", Vector2i(16, 15))
		assert(game.castles[0].rally == null)
	print("Construction, training, mine assignment and hauling passed")
	quit()
