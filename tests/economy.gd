extends SceneTree
const Battle = preload("res://engine/match.gd")


func _init():
	for i in 4:
		var game = Battle.new(i)
		assert(game.train(0, "Bow") == "Needs Hall")
		assert(game.build(0, "Hall", Vector2i(8, 20)) != "")
		assert(game.build(0, "Hall", Vector2i(4, 17)) == "")
		assert(game.gold[0] == 590)
		for t in 100:
			game.step()
		assert(game.income[0] >= 75)
		assert(game.income[1] >= 75)
		assert(game.train(0, "Pike") == "")
		game.cancel(game.find(0, "Hall")[0])
		assert(game.gold[0] == 590 + game.income[0])
		assert(game.train(0, "Bow") == "")
		for t in 60:
			game.step()
		assert(game.find(0, "Bow").size() == 2)
	print("Construction, training and hauling passed")
	quit()
