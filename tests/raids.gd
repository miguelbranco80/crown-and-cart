extends SceneTree
const Lord = preload("res://engine/lord.gd")
const Battle = preload("res://engine/match.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Battle.new(i)
		var ai = Lord.new(1)
		var rider = g.spawn("Rider", 1, Vector2i(47, 17))
		ai.next_wave = 120
		var reached = false
		for t in 300:
			if t % 10 == 0:
				ai.raid_mines(g, [rider])
			g.step()
			if ai.scouts.get(rider.id) == "pursue":
				reached = true
				break
		assert(reached, str(i, " ", rider.pos, " failed to reach enemy cart"))
		print("Flanking raid on ", i, " reached a cart in ", g.tick, " ticks")
	quit()
