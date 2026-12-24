extends SceneTree
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


# Win using public commands alone, with no unit spawning or economy adjustments.
func play(index):
	var game = Battle.new(index)
	var lord = Lord.new(0)
	var castle = game.castles[1]
	for t in 2200:
		lord.think(game)
		match t:
			0:
				game.build(0, "Hall", Vector2i(4, 17))
				game.train(0, "Cart")
				game.train(0, "Cart")
			85:
				game.build(0, "Stable", Vector2i(8, 14))
			210:
				game.build(0, "Works", Vector2i(4, 21))
			370:
				game.build(0, "Farm", Vector2i(11, 25))
			910:
				var army = game.find(0, "Pike") + game.find(0, "Bow") + game.find(0, "Ram")
				print("Sending ", army.size(), " troops with ", game.find(0, "Ram").size(), " rams")
				game.order(army, "attack", null, castle.id)
		if t >= 340 and t < 840 and t % 100 == 40:
			game.train(0, "Ram")
		if t >= 380 and t < 850 and t % 50 == 30:
			game.train(0, "Pike")
		game.step()
		if game.winner >= 0:
			break
	print(index, " winner ", game.winner, " tick ", game.tick, " rival hp ", castle.hp)
	return game.winner == 0


func _init():
	var passed = true
	for i in preload("res://engine/land.gd").TITLES.size():
		if not play(i):
			passed = false
	quit(0 if passed else 1)
