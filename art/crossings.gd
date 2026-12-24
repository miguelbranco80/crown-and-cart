extends "res://art/masonry.gd"


func center(z):
	return 29.5 + 2.4 * sin((z - 19.5) * .25)


func deck(x, z):
	var h = .15 + .12 * (1. - smoothstep(-1.9, .65, absf(x) - 2.1))
	return Vector3(center(z) + x, h, z)


func crossing(z, width):
	var s = width * .5 - .075
	for plank in range(-16, 16):
		var x = plank * .183
		var wood = Color("ac7448").darkened(rng.randf_range(-.13, .18))
		detail = TIMBER
		for k in 4:
			var v = z - s + k * s * .50
			var a = deck(x, v)
			var b = deck(x + .177, v)
			var c = deck(x + .177, v + s * .50)
			var d = deck(x, v + s * .50)
			quad(d, c, b, a, wood)
			quad(a, b, b - U * .134, a - U * .134, POST)
			quad(d, d - U * .134, c - U * .134, c, POST)
	for dir in [-1, 1]:
		var edge = z + s * dir
		for j in range(-3, 4):
			var p = deck(j * .934, edge)
			var end = abs(j) == 3
			detail = STONE
			if end or abs(j) == 1:
				block(p.x, -1., p.z, .42, 1.09, .453, BLOCK)
				block(p.x, .013, p.z, .479, .126, .515, LIMESTONE)
			detail = TIMBER
			var foot = Vector3(p.x, -.645, p.z)
			var high = p + U * (.62 if end else .445)
			beam(foot, high, .16, POST)
			detail = METAL
			block(p.x, high.y - .08, p.z, .188, .083, .188, IRON)
			block(p.x, high.y, p.z, .164, .029, .164, ASH)
			if end:
				lantern(high + U * .135, .105)
			if j < 3:
				var q = deck((j + 1) * .934, edge)
				detail = TIMBER
				beam(p + U * .296, q + U * .296, .096, CEDAR)
				beam(p - U * .121, q - U * .121, .154, POST)
				beam(p - U * .55, q - U * .147, .086, POST)
				if j % 2 == 0:
					beam(p, q + U * .29, .05, ASH)
				else:
					beam(q, p + U * .29, .05, ASH)
				for k in 5:
					detail = METAL
					var pos = p.lerp(q, k * .2) + Vector3(0, .011, -dir * .151)
					taper(pos, .021, .021, .015, IRON, 5)
	for j in [-1, 1]:
		for k in [-1, 1]:
			var previous = shift(deck(j * 2.91, z + k * s))
			detail = METAL
			rod(Vector3.ZERO, U * .79, .028, IRON)
			frame = previous


func signpost(p):
	var prev = shift(p, -.36)
	detail = TIMBER
	block(0, -.051, 0, .073, .98, .086, POST)
	for i in 2:
		var old = shift(Vector3.ZERO, .47 * i)
		var h = .733 - i * .213
		var n = 1 - 2 * i
		block(.062 * n, h, .082, .54, .145, .051, CEDAR)
		tri(
			Vector3(.326 * n, h, .112),
			Vector3(.43 * n, h + .071, .112),
			Vector3(.326 * n, h + .145, .112),
			ASH
		)
		for j in 4:
			block((j - 1) * .077 * n, h + .046, .114, .041, .048, .012, IVORY)
		frame = old
	frame = prev


func make(surface):
	if surface.land.index == 0:
		crossing(6.5, 2)
		crossing(19.5, 4)
		crossing(32.5, 2)
	for p in [Vector2(14.8, 18.9), Vector2(44.2, 20.1)]:
		signpost(surface.world(p))
