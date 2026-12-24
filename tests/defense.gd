extends SceneTree
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		for difficulty in [1, 2]:
			var g = Battle.new(i)
			var lord = Lord.new(difficulty)
			var keep = g.castles[1]
			var rider = g.spawn("Rider", 1, Vector2i(48, 19))
			var gun = g.spawn("Onager", 0, Vector2i(39, 19))
			var army = g.find(1, "Pike") + g.find(1, "Bow") + [rider]
			assert(lord.sortie(g, army).is_empty())
			gun.pos = Vector2(41, 19)
			g.order([gun], "attack", null, keep.id)
			assert(lord.sortie(g, army).size() == difficulty + 1)
			assert(rider.mode == "attack" and rider.target == gun.id)
			gun.pos.x = 38
			assert(lord.sortie(g, army).is_empty())
			assert(rider.mode == "march" and rider.target == 0)
			gun.pos.x = 41
			for t in 145:
				lord.think(g)
				g.step()
			assert(not g.actors.has(gun.id))
			assert(keep.hp >= g.DATA.Castle.hp - 2 * g.DATA.Onager.damage)
	print("Knight and Baron spot and intercept distant artillery on all maps")
	quit()
