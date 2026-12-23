extends SceneTree
const Land = preload("res://engine/land.gd")


func _init():
	for i in Land.TITLES.size():
		var land = Land.new(i)
		var start = land.homes[0]
		var goal = land.homes[1]
		land.block(goal, 2, true)
		var field = land.field(goal, 2)
		assert(field.has(start))
		for p in land.mines:
			assert(not land.free_tile(p))
			assert(land.field(p, 0).has(start), str(i, " ", p))
			assert(land.field(p, 0).has(land.nearest(p)))
		var pos = Vector2(start)
		for n in 120:
			pos = land.next_step(pos, goal, 2)
			assert(land.free_tile(Vector2i(pos)))
		assert(field[Vector2i(pos)] == 0)
		land.block(goal, 2, false)
		assert(land.field(goal).has(goal))
	print("All four maps connected")
	quit()
