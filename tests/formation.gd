extends SceneTree
const Battle = preload("res://engine/match.gd")


func cross(index, target):
	var g = Battle.new(index)
	var units = []
	for i in 48:
		var p = Vector2i(11 + i % 8, 16 + i / 8)
		assert(g.land.free_tile(p))
		units.append(g.spawn("Pike", 0, p))
	g.order(units, "move", target)
	var assigned = {}
	for u in units:
		assigned[u.id] = Vector2(u.goal)
	var worst = 0
	for i in 420:
		var time = Time.get_ticks_msec()
		g.step()
		worst = maxi(worst, Time.get_ticks_msec() - time)
		for u in units:
			assert(g.land.free_tile(Vector2i(u.pos.round())), str(u.id, " inside obstacle at ", u.pos))
	for u in units:
		assert(u.pos.x >= 30.75 and u.mode == "guard", str("Stalled at ", u.pos, " for ", target))
		# The forest-edge formation can provoke the castle garrison. Soldiers
		# stop using their assigned station once they intercept an enemy.
		if u.has("station"):
			assert(u.pos.distance_to(assigned[u.id]) < .25, str(u.pos, " missed ", assigned[u.id]))
	print(g.land.TITLES[index], " 48 soldiers to ", target, ", slowest step ", worst, "ms")


func _init():
	for index in Battle.Land.TITLES.size():
		for target in [Vector2i(42, 22), Vector2i(36, 5), Vector2i(37, 31)]:
			cross(index, target)
	quit()
