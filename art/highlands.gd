extends "res://art/mesh.gd"
## Fold each chain of impassable tiles into one ridge. A jagged central
## spine falls away to a snow shelf, then breaks over a steep rock face.
## The outer skirt descends under the existing traversable terrain.
const U = Vector3.UP
const CENTER = 29.5
const SECTIONS = 56
const ROCK = Color("546075")
const SLATE = Color("38475c")
var ledges = []
var hills
var moraine = []


func span(index):
	var p = Vector2i(30, index)
	var width = 0
	while hills.land.terrain.get(p) == "rock":
		width += 1
		p.x += 1
	return float(width)


func ridge_point(z, t, edge, width, peak, braid, tilt):
	var u = absf(t)
	var v = signf(t)
	var dist = width * pow(u, .833)
	var p = Vector2(CENTER + braid * (1. - u) + v * dist, z)
	var scar = hills.noise.get_noise_2d(p.x * 5., p.y * 3.8)
	var shale = hills.noise.get_noise_2d(p.x * 10., p.y * 10.)
	# One shear plane runs the length of the formation. Several lower
	# terraces jut from the outer cliff on the other side.
	var slip = .513 + .061 * sin(z * 1.46) + .034 * scar
	var lower = smoothstep(slip - .06, slip + .083, u)
	var sharp = u * tilt * v + .072 * scar
	var shelf = .96 - .146 * smoothstep(.061, .49, u)
	var fraction = shelf - lower * .174 - .187 * pow(u, .56) - .509 * smoothstep(.666, .972, u)
	var cut = hills.noise.get_noise_2d(p.x * 3.41, p.y * 1.72)
	var h = peak * (fraction + sharp * .32) + .488 * cut + .111 * shale
	var inside = smoothstep(0., .857, edge) * smoothstep(1., .81, u)
	var relief = hills.height(p) + inside * (.059 + .079 * shale)
	h = lerpf(-.412, maxf(h, relief), smoothstep(0., .491, edge) * smoothstep(1., .916, u))
	if u < .99 and edge > .1:
		p.x += .092 * shale
		p.y += .081 * scar
	return Vector3(p.x, h, p.y)


func make(surface):
	hills = surface
	for side in 2:
		var last = []
		for j in SECTIONS + 1:
			var z = (3.5 if side == 0 else 21.5) + float(j) * 14. / SECTIONS
			var y = clampi(floori(z), 4 + 18 * side, 17 + 18 * side)
			var edge = .25 * minf(j, SECTIONS - j)
			var width = lerpf(span(y), span(mini(17 + 18 * side, y + 1)), smoothstep(.056, .945, z - y))
			var offset = hills.noise.get_noise_2d(CENTER * 1.5, z * 3.87)
			width *= .68 + .32 * smoothstep(0., 1.47, edge)
			var braid = width * (.32 * offset + .12 * sin(z * 1.46))
			var peak = 1.55 + smoothstep(.0, 3.28, edge) * (2.221 + .53 * cos(z * 1.3) + 1.23 * offset)
			var tilt = .33 * sin(z * .91)
			var row = []
			for t in [
				-1.,
				-.889,
				-.797,
				-.72,
				-.64,
				-.53,
				-.438,
				-.339,
				-.235,
				-.116,
				0.,
				.136,
				.263,
				.379,
				.47,
				.54,
				.645,
				.75,
				.847,
				.919,
				1.
			]:
				var point = ridge_point(z, t, edge, width, peak, braid, tilt)
				row.append(point)
				if (absf(t) > .883 or edge < .825) and absf(t) < .975 and edge > 0. and rng.randf() < .514:
					moraine.append(point)
				if edge > .64 and absf(t) > .674 and absf(t) < .95 and point.y > .42 and rng.randf() < .078:
					ledges.append(point)
			if j:
				for i in row.size() - 1:
					var n = hills.noise.get_noise_2d(row[i].x * 2., z * 1.88)
					var color = SLATE.lerp(ROCK, .672 + .47 * n).lightened(rng.randf_range(-.027, .04))
					if last[i].distance_squared_to(row[i + 1]) < last[i + 1].distance_squared_to(row[i]):
						face(last[i], row[i], row[i + 1], color)
						face(last[i], row[i + 1], last[i + 1], color)
					else:
						face(last[i], row[i], last[i + 1], color)
						face(row[i], row[i + 1], last[i + 1], color)
			last = row


func face(a, b, c, col):
	var norm = (b - a).cross(c - a).normalized()
	var n = norm.y
	var light = lerpf(.682, 1.11, smoothstep(-.44, .92, n))
	detail = Vector2(5., 1.)
	tri(a, b, c, col * Color(light, light, light))


func install(stage):
	if stage.surface.land.index != 1:
		return
	make(stage.surface)
	attach(stage.fixed, stage.mats.leaves, "Wolf's teeth")
	var kit = preload("res://art/foliage.gd").new(8223)
	kit.detail = Vector2(4., 1.)
	for p in moraine:
		var size = rng.randf_range(.12, .387)
		var color = ROCK.lightened(rng.randf_range(-.12, .094))
		p.y = hills.height(Vector2(p.x, p.z)) - .076
		kit.shard(p, size, size * rng.randf_range(.67, 1.28), color)
	kit.attach(stage.fixed, stage.mats.leaves, "Talus")
	for p in ledges:
		# Bent, exposed conifers below the high snow line.
		if p.y > 2.09 or p.y < .52:
			continue
		var tree = MeshInstance3D.new()
		tree.mesh = stage.pasture.library["pine" if rng.randf() < .67 else "spruce"]
		tree.material_override = stage.mats.leaves
		tree.rotation = Vector3(.04, rng.randf() * TAU, rng.randf_range(-.156, .156))
		tree.position = p - U * .21
		tree.scale = Vector3.ONE * rng.randf_range(.287, .602)
		stage.fixed.add_child(tree)
