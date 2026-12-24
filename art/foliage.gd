extends "res://art/mesh.gd"


static func material(grain, vision = null):
	var m = ShaderMaterial.new()
	m.shader = preload("res://art/botany.gdshader")
	m.set_shader_parameter("sprig", preload("res://art/sprig.svg"))
	m.set_shader_parameter("needles", preload("res://art/needles.svg"))
	m.set_shader_parameter("grain", grain)
	if vision:
		m.set_shader_parameter("vision", vision)
	else:
		m.set_shader_parameter("clear_view", true)
	return m


func spray(root, tip, side, n, c, code):
	var k = vertices.size()
	for xy in [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]:
		detail = Vector2(code, 0) + xy
		var p = root.lerp(tip, 1. - xy.y) + side * (xy.x - .5)
		vertex(p, (n + Vector3.UP * .24 + side * (xy.x - .5) * .34).normalized(), c.darkened(.145 * xy.y))
	indices.append_array(PackedInt32Array([k, k + 1, k + 2, k, k + 2, k + 3]))


func leaves(center, r, c):
	for i in 8:
		var n = ray(i, 8, center.z)
		n.y = rng.randf_range(-.34, 1.04)
		n = n.normalized()
		var side = n.cross(Vector3.UP).normalized()
		var vertical = side.cross(n).normalized()
		var mid = center + n * r * .886
		spray(
			mid - vertical * r * .79,
			mid + vertical * r * .91,
			side * r * 1.61,
			n,
			c.lightened(rng.randf_range(-.071, .084)),
			8.
		)
	detail = Vector2(6, .84)


func fir(paint, ice = false):
	var bark = Color("553520")
	detail = Vector2(1, 0)
	taper(Vector3.DOWN * .29, .082, .029, 2.6, bark, 7)
	for i in 7:
		var h = .326 + i * .295
		var r = .877 - i * .097
		var crown = Vector3(0, h + .638 - i * .024, 0)
		detail = Vector2(6, .53)
		taper(Vector3.UP * (h + .14), r * .55, .001, .467, paint.darkened(.173), 7)
		for j in 11:
			var outward = ray(j, 11, i * .753)
			var side = outward.cross(Vector3.UP)
			var end = (
				outward * r * rng.randf_range(.91, 1.08) + Vector3.UP * (h + rng.randf_range(-.052, .151))
			)
			var tip = crown - outward * .045
			var c = paint.lightened(rng.randf_range(-.079, .064) + i * .016)
			if ice:
				c = c.lerp(Color("ecf3ec"), rng.randf_range(.377, .847))
			var n = (outward + Vector3.UP * .736).normalized()
			spray(tip, end, side * r * .879, n, c, 12.)
			spray(tip, end, Vector3.UP * r * .32 + side * .193, n, c, 12.)


func oak(col):
	detail = Vector2(1, 0)
	var bark = Color("69472a")
	taper(Vector3.DOWN * .285, .155, .067, 1.83, bark, 8, .64)
	for i in 6:
		var p = ray(i, 6) * rng.randf_range(.39, .695) + Vector3.UP * rng.randf_range(1.19, 1.77)
		detail = Vector2(1, 0)
		rod(Vector3.UP * .657, p, .064, bark, 4, .031)
		rod(Vector3.UP * .26, ray(i, 6) * .36 - Vector3.UP * .067, .072, bark, 4, .036)
		detail = Vector2(6, .8)
		oval(p, Vector3(.46, .47, .44), col.darkened(.05 + rng.randf() * .17), 6, 4, .155, .39)
		for j in 3:
			var mid = p + ray(j, 3, i) * .37 + Vector3.UP * (.126 + rng.randf() * .237)
			oval(
				mid, Vector3(.314, .316, .309), col.lightened(rng.randf_range(-.084, .103)), 5, 3, .195, .55
			)
		leaves(p + Vector3.UP * .158, .734, col)
	oval(Vector3.UP * 2.049, Vector3(.75, .63, .76), col, 7, 4, .17, .64)
	leaves(Vector3.UP * 2.076, .779, col.lightened(.074))


func bush(c):
	detail = Vector2(6, .31)
	for i in 5:
		var t = ray(i, 5) * .14 + Vector3.UP * rng.randf_range(.076, .163)
		oval(t, Vector3(.181, .203, .173), c.darkened(rng.randf() * .2), 5, 3, .234, .53)

	leaves(Vector3.UP * .156, .352, c)


func pebble(c):
	# A buried skirt grounds small stones even on uneven road shoulders.
	detail = Vector2(3, 0)
	oval(Vector3.DOWN * .096, Vector3(.766, .651, .592), c, 7, 4, .206, .67)


func shard(base, radius, height, c):
	# Angled ledges share their upper vertices, so the snow follows each ridge.
	var shift = ray(rng.randf() * 8., 8) * radius * .26
	var n = 8
	var radii = []
	for i in n:
		radii.append(rng.randf_range(.78, 1.19))
	var previous = []
	for layer in 5:
		var points = []
		var factor = [1.11, 1., .876, .581, .206][layer]
		for i in n:
			var ratio = [-.65, .177, .569, .844, .957][layer]
			var u = clampf(ratio + rng.randf_range(-.102, .102), -.66, 1.)
			var p = (
				base
				+ ray(i, n, layer * .092) * radii[i] * factor * radius
				+ Vector3.UP * (height * u)
				+ shift * u
			)
			points.append(p)
		if layer > 0:
			for i in n:
				var j = (i + 1) % n
				var tint = c.lightened(rng.randf_range(-.143, .099) + layer * .033)
				tri(previous[i], previous[j], points[j], tint)
				tri(previous[i], points[j], points[i], tint.darkened(.032))
		previous = points
	for i in n:
		tri(previous[i], previous[(i + 1) % n], base + Vector3.UP * height + shift, c)


func crag(c, snow = false):
	detail = Vector2(4, 1. if snow else 0.)
	shard(Vector3.ZERO, .661, .766, c)
	for i in 3:
		shard(
			ray(i, 3, .13) * .478,
			.385,
			rng.randf_range(.262, .508),
			c.darkened(rng.randf_range(-.03, .124))
		)


# A stem and a complete blossom use 20 triangles. The tilt varies
# within the patch to keep the petals visible at a low camera angle.
func blossom(root, top, side, index):
	var d = side * .005
	detail = Vector2(6, .19)
	quad(root - d, root + d, top + d, top - d, Color("6e842b"), .59)
	var normal = (Vector3.UP + ray(index, 5) * .68).normalized()
	var x = normal.cross(Vector3.FORWARD).normalized()
	var z = x.cross(normal)
	var colors = [Color("fff6d4"), Color("ffe072"), Color("b498ff"), Color("fff8e9")]
	var paint = colors[index]
	var radius = rng.randf_range(.042, .055)
	for j in 5:
		var angle = TAU * (.04 * index + j / 5.)
		var out = cos(angle) * x + sin(angle) * z
		var w = out.cross(normal) * radius * .274
		var end = top + out * radius + normal * radius * .296
		var near = top + out * radius * .14
		quad(near - w * .41, near + w * .41, end + w, end - w, paint, .68)
		tri(end - w, end + w, end + out * radius * .163 + normal * .004, paint)
	var heart = top + normal * .011
	var honey = Color("ffab27")
	for j in 3:
		var a = j * TAU / 3.
		var b = (j + 1) * TAU / 3.
		tri(heart, top + (x * cos(a) + z * sin(a)) * .019, top + (x * cos(b) + z * sin(b)) * .019, honey)


func blades(color, flowers):
	for i in 10 if flowers else 8:
		var dir = ray(i, 10 if flowers else 8, rng.randf() * .44)
		var p = dir * rng.randf_range(.015, .127)
		p.y = -.018
		var side = dir.cross(Vector3.UP)
		var top = p + dir * rng.randf_range(.062, .139) + Vector3.UP * rng.randf_range(.117, .256)
		var w = side * rng.randf_range(.007, .016)
		var base = p.lerp(top, .54) - dir * .031
		detail = Vector2(6, .19)
		var face = (dir + Vector3.UP * .51).normalized()
		var id = vertices.size()
		var shadow = color.darkened(.397)
		var middle = color.darkened(rng.randf_range(-.04, .18))
		vertex(p - w, face, shadow)
		vertex(p + w, face, shadow)
		vertex(base - w * .674, face, middle)
		vertex(base + w * .674, face, middle)
		vertex(top, (dir + Vector3.UP * 1.417).normalized(), middle.lightened(.21))
		indices.append_array(
			PackedInt32Array([id, id + 1, id + 3, id, id + 3, id + 2, id + 2, id + 3, id + 4])
		)
		if flowers and i % 3 == 0:
			blossom(p, top + Vector3.UP * .029, side, i / 3)


func reed():
	for i in 9:
		var v = ray(i, 9)
		var a = v * .126 - Vector3.UP * .102
		var b = a + Vector3.UP * rng.randf_range(.392, .696) + v * .087
		detail = Vector2(6, .56)
		quad(a, a + v.cross(Vector3.UP) * .033, b + v.cross(Vector3.UP) * .031, b, Color("84963c"), .41)
		if i % 3 == 0:
			rod(b, b + Vector3.UP * .128, .026, Color("8e5027"), 4)
