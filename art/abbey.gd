extends "res://art/masonry.gd"
## The arch leaves a one-tile path between its pillars on each side of the road.
## Ivy grows down over the broken jambs.
const MARL = Color("ba9c72")
const HONEY = Color("d5b37d")
const MOSS = Color("607533")
const MORTAR = Color("705c46")
var stones = [MARL, HONEY, BLOCK, IVORY]


func stone(warmth = .0):
	return MARL.lerp(stones[rng.randi() % 4], rng.randf_range(.12, .64)).lightened(warmth)


func pillar(x, top):
	detail = STONE
	var base = Vector3(x, -.379, 0)
	for i in top:
		var h = .215
		var p = base + U * h * i
		var size = .455 if i < 4 or i == top - 1 else .341
		var turn = rng.randf_range(-.043, .043)
		box(p, Vector3(size, h - .006, size * 1.103), stone(), .671, Basis(U, turn))
		if i in [3, top - 1]:
			box(p + U * .103, Vector3(size + .055, .05, size * 1.18), stone(.12))
	for side in [-1., 1.]:
		var h = top * .215 - .621
		taper(Vector3(x, -.39, side * .177), .088, .06, h + .394, BLOCK, 8)
		taper(Vector3(x, .05, side * .177), .102, .077, .192, stone(), 8)


func arch(rise):
	detail = STONE
	for k in range(13):
		var a = PI * (k + .016) / 13.
		var b = PI * (k + .984) / 13.
		var base = Vector3(0, rise, 0)
		var inner = .446
		var outer = .704 if k != 6 else .751
		var d = FORWARD * (.192 if k != 6 else .224)
		var a0 = base + Vector3(cos(a), sin(a), 0) * inner
		var b0 = base + Vector3(cos(b), sin(b), 0) * inner
		var a1 = base + Vector3(cos(a), sin(a), 0) * outer
		var b1 = base + Vector3(cos(b), sin(b), 0) * outer
		var paint = stone(.07 if k % 2 == 0 else .0)
		quad(a0 + d, a1 + d, b1 + d, b0 + d, paint)
		quad(b0 - d, b1 - d, a1 - d, a0 - d, paint)
		quad(a0 - d, a1 - d, a1 + d, a0 + d, MORTAR)
		quad(b0 + d, b1 + d, b1 - d, b0 - d, MORTAR)
		quad(a1 + d, a1 - d, b1 - d, b1 + d, paint)
		quad(a0 - d, a0 + d, b0 + d, b0 - d, BLOCK)
		for s in [-1, 1]:
			beam(a1 + d * s, b1 + d * s, .057, stone(.19))
			beam(a0 + d * s, b0 + d * s, .031, stone())


func creeper(at, count):
	var p = at
	for i in count:
		detail = Vector2(6, .152)
		var q = p + Vector3(rng.randf_range(-.062, .062), -.092, rng.randf_range(-.014, .014))
		rod(p, q, .01, MOSS.darkened(.18), 4)
		for side in [-1, 1]:
			var angle = Vector3(.069 * side, -.039, rng.randf_range(-.059, .057))
			var center = q + angle
			var size = Vector3(.066, .058, .028) * rng.randf_range(.67, 1.12)
			oval(center, size, MOSS.lightened(rng.randf_range(-.21, .22)), 5, 3, .133)
		p = q


func ruin():
	# The high end of the arch is capped. Only the rubble has loose courses.
	for x in [-.582, .582]:
		pillar(x, 10)
	arch(1.667)
	for side in [-1, 1]:
		var x = side * 1.169
		detail = STONE
		for j in 7 if side > 0 else 4:
			var h = .226 * j - .42
			var width = rng.randf_range(.28, .669)
			block(side * (.76 + width * .5), h, 0, width, .222, .378, stone(), .693)
		for k in 11:
			var p = Vector3(
				side * rng.randf_range(.648, 1.371),
				rng.randf_range(-.139, .114),
				rng.randf_range(-.41, .41)
			)
			var rotation = Basis.from_euler(Vector3(rng.randf_range(-.51, .62), rng.randf() * PI, .23))
			box(p, Vector3(.303, .24, .216) * rng.randf_range(.62, 1.15), stone(-.09), .671, rotation)
		detail = METAL
		for i in 8:
			var a = Vector3(cos(i * PI / 4.), sin(i * PI / 4.), 0) * .114
			var b = Vector3(cos((i + 1) * PI / 4.), sin((i + 1) * PI / 4.), 0) * .114
			var c = Vector3(0, 2.239, .246 * side)
			tri(c, c + a, c + b, Color("4e736a"))
			rod(c + a, c + b, .013, GILT, 5)
			if i % 2 == 0:
				rod(c, c + a, .013, GILT, 5)
	for i in 13:
		var a = rng.randf_range(.51, 2.94) if i > 3 else rng.randf_range(2., 2.57)
		var root = Vector3(.709 * cos(a), 1.683 + .71 * sin(a), .224 if i % 4 != 2 else -.215)
		creeper(root, rng.randi_range(3, 11))
	for j in 5:
		creeper(Vector3(.772 + j * .072, .924, .208), rng.randi_range(4, 8))


func install(stage):
	var surface = stage.surface
	if surface.land.ruins.is_empty():
		return
	for i in surface.land.ruins.size():
		var tile = surface.land.ruins[i]
		var at = surface.world(tile, -.066)
		frame = Transform3D(Basis(U, .044 + PI * i), at)
		ruin()
	attach(stage.fixed, stage.mats.model, "Abbey ruins")
