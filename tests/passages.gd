extends SceneTree
const Map = preload("res://engine/land.gd")
const Battle = preload("res://engine/match.gd")
const Shapes = preload("res://art/aqueduct.gd")


func _init():
	var wood = Map.new(4)
	for x in range(20, 41):
		var p = Vector2i(x, roundi(wood.woods_road(x)))
		assert(wood.free_tile(p) and wood.free_tile(wood.mirror(p)))
	assert(not wood.free_tile(Vector2i(30, 19)))
	var land = Map.new(5)
	var spans = 0
	for j in range(land.PIERS.size() - 1):
		var y = (land.PIERS[j] + land.PIERS[j + 1]) / 2
		var g = Battle.new(5)
		var scout = g.spawn("Rider", 0, Vector2i(28, y))
		assert(g.placement(0, "Tower", Vector2i(29, y)) == "Ground blocked")
		assert(not land.free_tile(Vector2i(29, land.PIERS[j])))
		assert(not land.free_tile(Vector2i(30, land.PIERS[j])))
		var goal = Vector2i(31, y)
		g.order([scout], "move", goal)
		var crossed = []
		for t in 18:
			g.step()
			var tile = Vector2i(scout.pos.round())
			assert(land.free_tile(tile))
			if tile.x in [29, 30] and tile not in crossed:
				crossed.append(tile)
		assert(crossed.size() == 2 and scout.pos.distance_to(Vector2(goal)) < .25)
		spans += 1
	assert(spans == 5 and Shapes.SPRING >= 2.)
	print("Blackwood roads clear, five traversable arches, construction excluded from the aqueduct")
	quit()
