extends SceneTree
## Two autonomous Knight opponents must be able to finish on every battlefield.
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Battle.new(i)
		var blue = Lord.new(1, 0)
		var red = Lord.new(1)
		for t in 13500:
			blue.think(g)
			red.think(g)
			g.step()
			if g.winner >= 0:
				break
		print(
			g.land.TITLES[i],
			" winner ",
			g.winner,
			" ticks ",
			g.tick,
			" kills ",
			g.kills,
			" recruits ",
			blue.recruited,
			" and ",
			red.recruited
		)
		assert(g.winner >= 0 and g.castles[1 - g.winner].hp <= 0)
		assert(g.kills.min() > 0 and blue.recruited > 0 and red.recruited > 0)
	quit()
