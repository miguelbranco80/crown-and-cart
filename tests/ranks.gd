extends SceneTree
const Battle = preload("res://engine/match.gd")
const Archive = preload("res://engine/archive.gd")
const Lord = preload("res://engine/lord.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Battle.new(i)
		var team = []
		for j in 12:
			team.append(
				g.spawn(
					"Bow" if j < 5 else "Pike" if j < 10 else "Onager", 0, Vector2i(15 + j % 4, 18 + j / 4)
				)
			)
		for shape in 3:
			for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				var plan = g.arrangement(team, "move", Vector2i(17, 24), shape, d)
				var used = []
				var front = 0.
				var rear = 0.
				for u in team:
					var spot = plan.slots[u.id]
					assert(not used.has(spot) and g.land.free_tile(spot))
					used.append(spot)
					if u.kind == "Onager":
						rear += d.dot(Vector2(spot)) * .5
					if u.kind == "Pike":
						front += d.dot(Vector2(spot)) * .2
				assert(front > rear, str(shape, d, " ", front, " vs ", rear))
			var goal = Vector2i(39, 28)
			var layout = g.arrangement(team, "move", goal, shape, Vector2.RIGHT)
			g.order(team, "move", goal, 0, false, layout)
			for u in team:
				assert(u.goal == layout.slots[u.id])
			var saved = Archive.snapshot(g, Lord.new())
			assert(Archive.valid(saved) and Archive.world(saved)[0].actors == g.actors)
			for k in 400:
				g.step()
			for u in team:
				assert(
					u.mode == "guard" and u.heading == Vector2.RIGHT,
					str(i, " ", shape, " ", u.id, " ", u.pos, " ", u.goal)
				)
				assert(
					u.pos.distance_to(Vector2(layout.slots[u.id])) < .25,
					str(
						i,
						" ",
						shape,
						" ",
						u.kind,
						" ",
						u.id,
						" ",
						u.pos,
						" ",
						u.goal,
						" ",
						layout.slots[u.id]
					)
				)
	print("Three mixed formations, four facings and saved destinations on every map passed")
	quit()
