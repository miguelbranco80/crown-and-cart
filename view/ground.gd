extends "res://view/miniatures.gd"
const TILE = Vector2(48, 38)
const COLORS = ["91b361", "88a15e", "87b373", "c9ac5e"]
var land
var rng = RandomNumberGenerator.new()


func _draw():
	if not land:
		return
	rng.seed = 351 + land.index
	var grass = Color(COLORS[land.index])
	box(-60, -60, 3020, 1640, grass)
	for i in 760:
		var x = rng.randf_range(0, 2880)
		var y = rng.randf_range(0, 1520)
		var r = rng.randf_range(14, 108)
		oval(x, y, r, r * 0.53, Color("405e3812") if i % 3 else Color("fff4a619"))
	# Cart tracks branch off the main road to each mine.
	for side in 2:
		var home = Vector2(land.homes[side]) * TILE
		for p in land.mines:
			if p.distance_to(land.homes[side]) < 10:
				road(home, Vector2(p) * TILE, 17)
		var center = Vector2(29.5, 19.5) * TILE
		if land.index == 2:
			for y in [7, 32]:
				var bend = Vector2(17 if side == 0 else 42, y) * TILE
				road(home, bend, 26)
				road(bend, Vector2(29.5, y) * TILE, 26)
		else:
			road(home, center, 27)
	for i in 4200:
		var x = rng.randi_range(-30, 2870)
		var y = rng.randi_range(-20, 1520)
		var tint = Color("f5ed9b6a") if i % 3 else Color("455a3877")
		box(x, y, 4 + rng.randi() % 7, 2, tint)
		if i % 4 == 0:
			line(x + 3, y, x, y - 5, tint, 2)
			line(x + 4, y, x + 6, y - 7, tint, 2)
		if i % 33 == 0:
			for j in 4:
				oval(
					x + rng.randi_range(-8, 8),
					y + rng.randi_range(-5, 5),
					2.3,
					2.3,
					WHITE if i % 2 else GOLD
				)
	for pass_id in 4:
		for p in land.terrain:
			if land.terrain[p] in ["water", "bridge"]:
				var v = Vector2(p) * TILE
				match pass_id:
					0:
						oval(v.x, v.y, 43, 35, Color("647e48"))
					1:
						oval(v.x, v.y, 40, 32, Color("d9c687"))
					2:
						oval(v.x, v.y, 36, 29, Color("7ec8bd"))
					3:
						oval(v.x, v.y, 32, 24, Color("378f9f"))
	for p in land.terrain:
		var v = Vector2(p) * TILE
		draw_set_transform(v)
		match land.terrain[p]:
			"water":
				for j in 4:
					box(
						rng.randi_range(-21, 15),
						rng.randi_range(-14, 14),
						rng.randi_range(6, 18),
						2,
						Color("a5eee695")
					)
			"bridge":
				box(-24, -19, 48, 38, WOOD)
				for j in 4:
					bar(j * 12 - 24, -18, 10, 36, Color("ce935b"), WOOD)
				for dir in [-1, 1]:
					if land.terrain.get(p + Vector2i(0, dir)) != "bridge":
						bar(-24, dir * 17 - 3, 48, 6, WOOD)
						bar(-18, dir * 17 - 6, 9, 9, LIGHT)
	var trees = land.terrain.keys()
	trees.sort_custom(func(a, b): return a.y < b.y)
	for p in trees:
		var v = Vector2(p) * TILE
		draw_set_transform(v)
		if land.terrain[p] == "pine":
			for j in 2:
				var s = rng.randf_range(0.72, 1.2)
				draw_set_transform(
					v + Vector2(-14 + j * 25 + rng.randf_range(-6, 6), j * 19 - 7), 0, Vector2.ONE * s
				)
				pine()
		elif land.terrain[p] == "rock":
			boulder()
	draw_set_transform(Vector2.ZERO)


func road(a, b, width):
	for i in range(0, int(a.distance_to(b)) + 1, 8):
		var p = a.move_toward(b, i)
		var r = width + rng.randf_range(-4, 4)
		oval(p.x, p.y, r, r * 0.76, Color("dec1818c"))
		if i % 3 == 0:
			box(
				p.x + rng.randf_range(-r, r),
				p.y + rng.randf_range(-r * 0.6, r * 0.6),
				6,
				2,
				Color("9d744b9c")
			)


func pine():
	oval(4, 4, 21, 9, SHADOW)
	bar(-3, -15, 7, 20, WOOD)
	var green = Color("286348").lightened(rng.randf_range(0.0, 0.16))
	for i in 3:
		var w = 21 - i * 4
		var y = -7 - i * 14
		polygon([-w, y, 0, y - 33, w, y, 0, y + 5], green.darkened(0.25), true)
		polygon([-w + 2, y, 0, y - 31, 5, y - 10, -6, y - 4, -3, y - 10], green)
		line(-w + 3, y - 1, -2, y - 28, Color("92b657"), 2)


func boulder():
	oval(6, 6, 35, 17, SHADOW)
	polygon([-28, 6, -20, -20, -3, -42, 9, -39, 28, -14, 30, 7, 6, 17, -14, 15], Color("68666b"), true)
	polygon([-27, 5, -19, -20, -2, -40, 8, -38, 1, -17, -14, 12], Color("aba69a"))
	polygon([-18, -21, -2, -40, 8, -38, 17, -24, 4, -27, -5, -20, -6, -28], STONE)
	line(4, -16, 10, -9, INK, 2)
