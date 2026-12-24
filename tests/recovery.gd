extends SceneTree
const Battle = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Battle.new(i)
		var rival = Lord.new(1)
		for tick in 500:
			rival.think(g)
			g.step()
		for cart in g.find(1, "Cart"):
			g.damage(0, cart, 1200)
		var before = g.income[1]
		for t in 300:
			rival.think(g)
			g.step()
		assert(g.income[1] > before and g.find(1, "Cart").size() > 0)
	var g = Battle.new()
	var ai = Lord.new(1)
	g.damage(0, g.find(1, "Cart")[0], 1200)
	var tower = g.spawn("Tower", 1, Vector2i(45, 19))
	g.gold[1] = 0
	assert(not ai.restart_trade(g))
	assert(g.actors.has(tower.id) and g.gold[1] == 0)
	var site = g.spawn("Hall", 1, Vector2i(55, 24))
	g.gold[1] = g.DATA.Pike.cost + g.DATA.Bow.cost
	assert(g.train(1, "Pike") == "" and g.train(1, "Bow") == "")
	assert(ai.restart_trade(g))
	assert(site.queue.is_empty() and g.actors.has(tower.id))
	assert(g.gold[1] == 45 and g.castles[1].queue == ["Cart"])
	print("Rival recovers from cart raids without gifts or futile sales")
	quit()
