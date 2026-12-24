extends "res://art/mesh.gd"
## Low clusters trail the lake margin. Their vertices use the water wave
## function in the model shader and never get a collision footprint.
const U = Vector3.UP
const LEAVES = [Color("47743d"), Color("629936"), Color("739536"), Color("859839"), Color("256949")]
const PETAL = Color("fff5ef")


func pad(p, r, bloom):
	var c = LEAVES[rng.randi_range(0, LEAVES.size() - 1)]
	var phase = rng.randf() * TAU
	var n = 13
	# A cleft runs down to the stem. Raise one edge above the ripple.
	for i in range(1, n):
		var a = ray(i, n, phase)
		var b = ray(i + 1, n, phase)
		var q = p + a * r + U * (.004 + .012 * a.z)
		var s = p + b * r + U * (.004 + .012 * b.z)
		tri(p, q, s, c.lightened(rng.randf_range(-.05, .044)))
		tri(
			p + U * .003,
			p.lerp(q, .836) + U * .003,
			p.lerp(s, .87).lerp(q, .14) + U * .003,
			c.lightened(.113)
		)
	if not bloom:
		return
	for ring in 2:
		for i in 7:
			var d = ray(i, 7, phase + ring * .44)
			var side = d.cross(U) * r * (.196 - ring * .05)
			var root = p + U * .016
			var mid = root + d * r * (.34 - .15 * ring) + U * r * .18
			var top = root + d * r * (.673 - .31 * ring) + U * r * (.45 + .18 * ring)
			tri(root, mid - side, mid + side, Color("df8e9c") if ring == 0 else Color("f8cac7"))
			tri(mid - side, top, mid + side, PETAL)
	oval(p + U * r * .375, Vector3(.213, .188, .213) * r, Color("ffd058"), 7, 3)


func make(surface):
	detail = Vector2(9, 0)
	var lake = surface.land.index == 2
	var clusters = []
	for y in range(1, 39):
		for x in range(16, 44):
			var p = Vector2(x + rng.randf() - .5, y + rng.randf() - .5)
			var dist = -surface.signed_water(p)
			if dist < .557 or dist > 1.71 or surface.bridge(p):
				continue
			if not lake and (dist > 1.0 or rng.randf() > .37):
				continue
			if not lake and (absf(p.y - 19.5) < 2.64 or absf(p.y - 6.5) < 1.67 or absf(p.y - 32.5) < 1.67):
				continue
			if clusters.any(func(other): return p.distance_to(other) < 2.59):
				continue
			clusters.append(p)
			var mid = Vector3(p.x, surface.BANK + .035, p.y)
			var phase = rng.randf() * TAU
			var size = rng.randf_range(.65, 1.23)
			pad(mid, .219 * size, rng.randf() < .76)
			for i in rng.randi_range(5, 10):
				var offset = ray(i, 8, phase) * (.34 + .042 * i) * size
				if surface.signed_water(p + Vector2(offset.x, offset.z)) > -.32:
					continue
				pad(
					mid + offset + U * rng.randf_range(-.013, .012),
					rng.randf_range(.091, .197) * size,
					rng.randf() < .21
				)
