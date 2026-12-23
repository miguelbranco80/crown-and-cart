extends SceneTree
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in 4:
		var game = Battle.new(i)
		var lord = Lord.new(i % 3)
		for n in 4500:
			lord.think(game)
			game.step()
			if game.winner >= 0:
				break
		print(
			i,
			"  waves ",
			lord.raids,
			"  recruits ",
			lord.recruited,
			"  tick ",
			game.tick,
			"  winner ",
			game.winner,
			"  gold ",
			game.gold
		)
		if game.winner != 1:
			for u in game.actors.values():
				print(u.kind, " ", u.pos, " ", u.mode)
			quit(1)
			return
	quit()
