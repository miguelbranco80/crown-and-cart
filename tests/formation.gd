extends SceneTree
const Battle = preload("res://engine/match.gd")


func _init():
	var g = Battle.new(0)
	var units = []
	for i in 48:
		var p = Vector2i(11 + i % 8, 16 + i / 8)
		units.append(g.spawn("Pike", 0, p))
	g.order(units, "move", Vector2i(42, 22))
	var start = Time.get_ticks_msec()
	var worst = 0
	for i in 400:
		var time = Time.get_ticks_msec()
		g.step()
		worst = maxi(worst, Time.get_ticks_msec() - time)
	for u in units:
		assert(u.pos.x > 37 and u.mode == "guard")
	print(
		"48 troops, 400 ticks ",
		Time.get_ticks_msec() - start,
		"ms max ",
		worst,
		"ms arrived ",
		units.filter(func(u): return u.pos.x > 37).size(),
		" guarding ",
		units.filter(func(u): return u.mode == "guard").size()
	)
	quit()
