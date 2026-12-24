extends SceneTree
const Battle = preload("res://engine/match.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var game = Battle.new(i)
		var group = []
		for n in 5:
			group.append(game.spawn("Ram", 0, Vector2i(16, 17 + n)))
		game.order(group, "attack", null, game.castles[1].id)
		for t in 850:
			game.step()
			if game.winner >= 0:
				break
		assert(game.winner == 0, str("Rams stalled on map ", i))
		assert(game.kills[0] == 1)
		print("Siege on map ", i, " won at ", game.tick)
	quit()
