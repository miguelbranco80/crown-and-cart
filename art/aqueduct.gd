extends "res://art/abbey.gd"
## The aqueduct is aligned to two reserved columns on King's Road.
## Solid footings occupy the pier cells, the five spans are traversable.
const SPRING = 2.264
const TOP = 5.496
const BRICK = Color("b76640")
const PALE = Color("e6d1a3")
const PATINA = Color("46735e")


func pier(k):
	detail = STONE
	block(0, -.32, 0, .989, .489, 1.86, MORTAR)
	block(0, .133, 0, 1.04, .12, 1.871, PALE)
	for j in 8:
		var h = .247 + j * .236
		var wide = .894 - .015 * j
		block(0, h, 0, wide, .23, 1.537, stone(.055))
		if j in [2, 6]:
			block(0, h + .19, 0, wide + .047, .062, 1.585, BRICK)
	for side in [-1., 1.]:
		for x in [-.274, .274]:
			var base = Vector3(x, .224, .756 * side)
			taper(base, .104, .082, 1.894, PALE, 8)
			taper(base + U * 1.782, .124, .132, .134, MARL, 8)
		detail = METAL
		var brass = Vector3(.0, 1.49, .781 * side)
		var turn = Basis(FORWARD, PI * .25)
		box(brass, Vector3(.31, .31, .043), GILT, .91, turn)
		box(brass + FORWARD * side * .021, Vector3(.256, .256, .044), PATINA, .96, turn)
		oval(brass + FORWARD * side * .049, Vector3(.053, .051, .027), GILT, 7, 4)
		detail = STONE
	block(0, 2.102, 0, .941, .105, 1.684, BRICK)
	block(0, 2.203, 0, 1.052, .099, 1.793, PALE)
	# A pair of severed ends suggests that the original watercourse
	# crossed the entire valley before the lords fortified it.
	if k == 0 or k == 5:
		var sign_x = -1. if k == 0 else 1.
		for j in 13:
			var width = .67 + rng.randf() * .177
			block(sign_x * (.42 - width * .5), SPRING + j * .236, 0, width, .232, 1.168, stone(.06))
		for j in 12:
			var p = Vector3(rng.randf_range(-.48, .48), .153, rng.randf_range(-.77, .77))
			var rot = Basis.from_euler(Vector3(.271, rng.randf() * PI, .341))
			box(p, Vector3(.166, .195, .263), stone(), .62, rot)


func span(n, width):
	var base = U * SPRING
	var radius = width * .5 - .417
	var depth = FORWARD * .694
	var count = 23
	for j in count:
		var angle_a = PI * (j + .008) / float(count)
		var angle_b = PI * (j + .992) / float(count)
		var a = Vector3(cos(angle_a), sin(angle_a), 0.)
		var b = Vector3(cos(angle_b), sin(angle_b), 0.)
		var inner_a = base + a * radius
		var inner_b = base + b * radius
		var outer_a = base + a * (radius + .317)
		var outer_b = base + b * (radius + .317)
		var cap_a = Vector3(outer_a.x, TOP, 0.)
		var cap_b = Vector3(outer_b.x, TOP, 0.)
		var ashlar = stone(.114)
		var stone_tint = BRICK.lightened(.09) if j % 4 == 1 else PALE
		var proud = depth * (1.076 if j == 11 else 1.015)
		detail = STONE
		for side in [1., -1.]:
			# Wind each face toward its respective sunlit side.
			var f = side * depth
			var d = side * proud
			if side > 0.:
				quad(inner_a + d, outer_a + d, outer_b + d, inner_b + d, stone_tint)
				quad(outer_a + f, cap_a + f, cap_b + f, outer_b + f, ashlar)
			else:
				quad(inner_b + d, outer_b + d, outer_a + d, inner_a + d, stone_tint)
				quad(outer_b + f, cap_b + f, cap_a + f, outer_a + f, ashlar)
			beam(inner_a + d, inner_b + d, .038, MARL)
			beam(outer_a + d, outer_b + d, .061, IVORY)
		quad(inner_a - proud, inner_a + proud, inner_b + proud, inner_b - proud, MORTAR)
		quad(outer_b - proud, outer_b + proud, outer_a + proud, outer_a - proud, HONEY)
	# Layers of fired tile and a dark trough between the stone coping.
	block(0, TOP - .082, 0, width, .088, 1.479, BRICK)
	block(0, TOP, 0, width, .092, 1.547, IVORY)
	block(0, TOP + .086, 0, width, .055, .857, PATINA)
	for side in [-1., 1.]:
		for j in 10:
			if n == 0 and j < 3 or n == 4 and j > 7:
				continue
			var x = width * ((j + .5) / 10. - .5)
			block(x, TOP + .066, .57 * side, width * .099, .229, .332, stone(.097))
			block(x, TOP + .28, .569 * side, width * .099, .046, .344, PALE)
		for j in 12:
			creeper(
				Vector3(rng.randf_range(-width * .5, width * .5), TOP + .195, .774 * side),
				rng.randi_range(5, 24)
			)
		for j in 5:
			var x = rng.randf_range(-width * .452, width * .452)
			var y = SPRING + sqrt(pow(radius + .313, 2.) - x * x)
			creeper(Vector3(x, y, .748 * side), rng.randi_range(4, 11))


func install(stage):
	var land = stage.surface.land
	if land.index != 5:
		return
	for k in land.PIERS.size():
		var start = land.PIERS[k]
		frame = Transform3D(Basis(U, -PI / 2), Vector3(29.5, .0, start))
		pier(k)
		if k == land.PIERS.size() - 1:
			break
		var width = land.PIERS[k + 1] - start
		var center = start + width * .5
		frame = Transform3D(Basis(U, -PI / 2), Vector3(29.5, .0, center))
		span(k, width)
	attach(stage.fixed, stage.mats.model, "The old aqueduct")
