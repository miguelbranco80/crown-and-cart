extends "res://art/masonry.gd"
const PLASTER = Color("eacfa1")
const BARK = Color("69391f")
const HAY = Color("dfac41")
const HUB = Vector3(-.31, 1.9, .19)
const GREEN = Color("627545")


func barrel(p, r = .16):
	var old = shift(p)
	detail = TIMBER
	taper(Vector3.ZERO, r * .88, r, r * 1.38, CEDAR, 10)
	taper(U * r * 1.38, r, r * .88, r * 1.19, CEDAR, 10)
	detail = METAL
	for i in [.26, 1.28, 2.13]:
		taper(
			U * (r * i),
			r * (1.03 if i == 1.28 else .98),
			r * (1.03 if i == 1.28 else .98),
			r * .24,
			IRON,
			10
		)
	frame = old


func crate(p, w):
	var old = shift(p)
	detail = TIMBER
	block(0, 0, 0, w, w, w, CEDAR)
	for i in 4:
		var prev = shift(Vector3.ZERO, i * PI / 2)
		for j in [0, w * .87]:
			block(0, j, w * .5, w, w * .13, w * .084, ASH)
		beam(Vector3(-w * .4, .06, w * .53), Vector3(w * .4, w - .06, w * .53), .046, ASH)
		frame = prev
	frame = old


func fence(a, b, count):
	detail = TIMBER
	for i in count + 1:
		var p = a.lerp(b, float(i) / count)
		box(p + U * .16, Vector3(.061, .52, .061), CEDAR)
		box(p + U * .42, Vector3(.079, .036, .079), ASH)
	for y in [.135, .32]:
		beam(a + U * y, b + U * y, .052, POST)


func floor_pad():
	detail = STONE
	block(0, -.32, 0, 2.77, .37, 2.59, BLOCK, .52)
	block(0, .043, 0, 2.69, .047, 2.56, Color("af8656"))


func gable(w, d, h, rise, paint):
	# Eaves and ridgeline run north-south.
	var y = h + rise
	detail = TIMBER
	block(0, .03, 0, w, h - .035, d, PLASTER)
	for z in [d / 2, -d / 2]:
		tri(Vector3(-w / 2, h, z), Vector3(w / 2, h, z), Vector3(0, y, z), PLASTER)
		for x in [-w * .48, 0, w * .48]:
			block(x, .07, z, .082, (y if x == 0 else h) - .04, .098, POST)
		for gy in [.12, h * .5, h - .09]:
			block(0, gy, z, w, .092, .091, POST)
		for k in [-1, 1]:
			beam(Vector3(k * w * .45, h, z), Vector3(k * w * .1, y - .135, z), .068, BARK)
			beam(Vector3(k * w * .5, h * .53, z), Vector3(k * w * .25, h - .05, z), .059, BARK)
	for k in [-1, 1]:
		for i in 5:
			var f = i * .25
			var z = d * (f - .5)
			block(k * w * .5, .07, z, .07, h - .05, .094, POST)
			if i < 4:
				var dir = shift(Vector3(k * w * .5, 0, z + d * .125), k * PI / 2)
				aperture(0, h * .54, 0, d * .089, h * .23)
				frame = dir
		for gy in [.12, h * .44, h - .125]:
			block(k * w * .5, gy, 0, .078, .092, d, POST)
		var ridge = Vector3(0, y + .1, d * .5 + .175)
		var eave = Vector3(k * (w * .5 + .17), h - .048, d * .5 + .175)
		var back = Vector3(0, 0, d + .35)
		detail = ROOF
		quad(eave, eave - back, ridge - back, ridge, paint, .84)
		detail = TIMBER
		beam(eave, eave - back, .083, BARK)
		for v in [0.0, d + .35]:
			beam(eave - FORWARD * v, ridge - FORWARD * v, .089, ASH)
	detail = ROOF
	beam(Vector3(0, y + .1, d * .5 + .19), Vector3(0, y + .1, -d * .5 - .19), .096, paint.lightened(.19))


func hall():
	floor_pad()
	var old = shift(Vector3(-.16, .02, -.31))
	gable(1.69, 1.64, 1.33, .93, roof)
	door_arch(0, .06, .86, .61, .57)
	for s in [-1, 1]:
		standard(s * .64, 1.26, .91, .28, .6)
	detail = METAL
	rod(Vector3(0, 1.64, .88), Vector3(0, 1.64, .96), .236, GILT, 16)
	rod(Vector3(0, 1.64, .96), Vector3(0, 1.64, .99), .2, dye, 16)
	for k in [-1, 1]:
		beam(Vector3(k * .156, 1.49, 1.), Vector3(-k * .156, 1.79, 1.), .042, IVORY)
		beam(Vector3(k * .07, 1.49, 1.), Vector3(k * .147, 1.57, 1.), .028, GILT)
	flags(0, 2.39, -.3, .69)
	frame = old
	for x in [-1.1, .79]:
		for j in 4:
			var base = Vector3(x + .065 * j, .08, .86)
			rod(base, base + Vector3(.1 * j - .15, 1.09, 0), .018, POST)
			rod(
				base + Vector3(.1 * j - .15, 1.09, 0),
				base + Vector3(.11 * j - .16, 1.27, 0),
				.042,
				IRON,
				5,
				0.
			)
		beam(Vector3(x - .073, .49, .89), Vector3(x + .26, .49, .89), .066, CEDAR)
	for i in 2:
		var p = Vector3(1.095, .52, -.74 + i * .72)
		beam(p - U * .45, p, .062, BARK)
		for j in 4:
			rod(
				p + FORWARD * .021 * j,
				p + FORWARD * .021 * (j + 1),
				.23 - j * .051,
				IVORY if j % 2 == 0 else dye,
				14
			)
	for i in range(3):
		block(-.16, .1, .77 + i * .149, .84, .1 - .027 * i, .144, LIMESTONE)


func farm():
	detail = STONE
	var p = Vector3(-.31, 0, -.39)
	taper(p - U * .38, .615, .584, .71, BLOCK, 12)
	taper(p + U * .19, .536, .336, 1.88, PLASTER, 12, .72)
	taper(p + U * 1.42, .492, .492, .087, POST, 12)
	taper(p + U * 2.02, .47, .451, .14, POST, 12)
	detail = ROOF
	taper(p + U * 2.16, .586, .101, .67, TILE, 12)
	flags(p.x, 2.79, p.z, .42)
	door_arch(p.x, 0, p.z + .5, .34, .47)
	for i in range(0, 8, 2):
		var prev = shift(p, i * PI / 4)
		aperture(0, .95, .441, .139, .247)
		frame = prev
	fence(Vector3(-1.31, 0, 1.25), Vector3(1.31, 0, 1.25), 6)
	fence(Vector3(1.31, 0, 1.25), Vector3(1.31, 0, -1.21), 6)
	fence(Vector3(-1.31, 0, 1.25), Vector3(-1.31, 0, -1.21), 6)
	detail = Vector2.ZERO
	for row in 9:
		for k in 17:
			var v = Vector3(-1.17 + k * .139, .0, -1.09 + row * .265)
			if v.z < .36 and v.x > -.98 and v.x < .36:
				continue
			box(v + U * .071, Vector3(.145, .205, .227), Color("976527"))
			for stalk in 3:
				var c = HAY.lerp(IVORY, rng.randf() * .56)
				var h = rng.randf_range(.32, .49)
				var q = v + Vector3(rng.randf_range(-.056, .056), 0, rng.randf_range(-.105, .105))
				detail = Vector2(6, .35)
				quad(
					q - Vector3(.034, -.12, 0),
					q + Vector3(.034, .12, 0),
					q + Vector3(.084, h, 0),
					q + Vector3(.012, h + .05, 0),
					c,
					.55
				)
	detail = TIMBER
	rod(HUB - FORWARD * .28, HUB, .108, POST, 9)


func sails():
	# Rigid rotor with a hub pin and four braced linen panels.
	for i in 4:
		var prev = frame
		frame = Transform3D(Basis(FORWARD, i * PI / 2.), Vector3.ZERO)
		detail = TIMBER
		block(0, 0, .005, .059, 1.24, .056, POST)
		block(.119, .42, 0, .224, .76, .026, IVORY)
		for j in 6:
			block(.11, .4 + j * .156, .02, .276, .025, .028, ASH)
		block(.228, .4, .024, .036, .82, .038, CEDAR)
		block(.119, 1.08, .019, .21, .1, .031, dye)
		frame = prev
	detail = METAL
	rod(Vector3.ZERO, FORWARD * .147, .14, CEDAR, 10)
	oval(FORWARD * .134, Vector3.ONE * .071, GILT, 7, 4)


func stable():
	floor_pad()
	var old = shift(Vector3(0, .063, -.5), PI / 2)
	gable(1.085, 2.21, .996, .534, TILE)
	frame = old
	for i in 3:
		var x = -.72 + i * .72
		detail = TIMBER
		block(x, .09, .082, .62, .83, .095, NIGHT)
		for k in 6:
			block(x - .242 + k * .096, .11, .147, .091, .36, .068, CEDAR)
		block(x, .41, .177, .623, .066, .104, ASH)
	for i in [-1, 1]:
		fence(Vector3(i * 1.19, .09, .18), Vector3(i * 1.19, .09, 1.12), 3)
		fence(Vector3(i * 1.19, .09, 1.12), Vector3(i * .44, .09, 1.12), 2)
		for j in 3:
			block(.71 * i, .09, .56 + j * .151, .44, .245, .14, HAY)
	standard(0, 1.17, .205, .31, .46)
	flags(-.82, 1.68, -.5, .69)


func stable_head(bay):
	# The pivot sits behind the door, so the muzzle clears the hayrack.
	detail = Vector2.ZERO
	var c = Color("8a482d") if bay else Color("b78b57")
	oval(Vector3(0, .101, .062), Vector3(.121, .164, .187), c, 10, 6)
	oval(Vector3(0, .167, .168), Vector3(.116, .145, .159), c, 10, 6)
	oval(Vector3(0, .084, .276), Vector3(.105, .125, .175), c, 9, 5)
	oval(Vector3(0, .042, .352), Vector3(.113, .088, .122), c.darkened(.41), 10, 5)
	for side in [-1, 1]:
		taper(Vector3(side * .072, .241, .092), .043, .011, .139, c, 6)
		oval(Vector3(side * .102, .193, .227), Vector3(.022, .025, .021), NIGHT, 7, 4)
		oval(Vector3(side * .108, .20, .24), Vector3.ONE * .008, IVORY, 5, 3)
		oval(Vector3(side * .056, .066, .448), Vector3(.023, .013, .014), NIGHT, 5, 4)
		beam(Vector3(side * .105, .174, .146), Vector3(side * .112, .028, .355), .023, POST)
		oval(Vector3(side * .114, .065, .329), Vector3.ONE * .017, GILT, 6, 4)
	for j in 6:
		oval(Vector3(0, .226 + j * .015, .042 + j * .025), Vector3(.062, .04, .056), BARK, 6, 4)
	beam(Vector3(.0, .298, .149), Vector3(0, .139, .406), .036, IVORY)
	rod(Vector3(-.082, .111, .37), Vector3(.082, .111, .37), .015, POST, 6)


func wheel(p, r):
	var x = Vector3.RIGHT
	for i in 14:
		var a = Vector3(cos(i * TAU / 14), sin(i * TAU / 14), 0)
		var b = Vector3(cos((i + 1) * TAU / 14), sin((i + 1) * TAU / 14), 0)
		detail = TIMBER
		rod(p + a * r, p + b * r, r * .113, CEDAR, 6)
		if i % 2 == 0:
			beam(p, p + a * r, r * .114, ASH)
		detail = METAL
		rod(p + a * r * 1.087, p + b * r * 1.087, r * .054, IRON, 5)
	rod(p - FORWARD * .068, p + FORWARD * .084, r * .2, IRON, 8)
	rod(p + FORWARD * .081, p + FORWARD * .106, r * .09, GILT, 6)


func works():
	floor_pad()
	var old = shift(Vector3(-.44, .063, -.33))
	gable(1.39, 1.52, 1.18, .652, SLATE)
	door_arch(0, 0, .805, .8, .532)
	frame = old
	detail = STONE
	block(.725, .036, -.185, .98, 1.13, 1.51, BLOCK)
	for i in 2:
		var p = Vector3(.748, 1.11, -.623 + i * .679)
		taper(p, .428, .207, 1.5 - i * .44, Color("9e5940"), 8)
		taper(p + U * (1.43 - i * .44), .282, .277, .184, SLATE, 8)
		taper(p + U * (1.614 - i * .44), .198, .198, .012, NIGHT, 8)
	door_arch(.737, .076, .588, .547, .347)
	detail = LIGHT
	block(.736, .103, .679, .481, .351, .039, Color("ff7e16"))
	detail = TIMBER
	for i in range(3):
		for j in 3 - i:
			var p = Vector3(.414 + j * .225 + i * .107, .211 + i * .20, 1.235)
			rod(p, p - FORWARD * .443, .117, POST)
			rod(p, p + FORWARD * .02, .089, ASH)
	wheel(Vector3(-1, .466, .9), .334)
	wheel(Vector3(-.577, .31, 1.034), .198)
	# Anvil in front of the open forge.
	detail = TIMBER
	taper(Vector3(.052, .064, 1.04), .127, .142, .166, BARK, 9)
	detail = METAL
	block(.052, .229, 1.04, .171, .032, .107, SLATE)
	block(.052, .26, 1.04, .092, .06, .091, IRON)
	block(.052, .32, 1.04, .206, .041, .112, SLATE)
	rod(Vector3(.155, .334, 1.04), Vector3(.246, .342, 1.04), .046, SLATE, 6, .003)
	standard(-.456, 1.489, .531, .367, .439)
	flags(-.44, 1.99, -.582, .529)


func depot():
	floor_pad()
	var old = shift(Vector3(0, .05, -.63), PI / 2)
	gable(.91, 2.29, .875, .569, TILE)
	frame = old
	detail = TIMBER
	for x in [-1.14, 1.14]:
		block(x, 0, .866, .089, 1.269, .089, POST)
		beam(Vector3(x, .88, .865), Vector3(x, .99, .53), .082, POST)
		lantern(Vector3(x, .793, .971), .064)
	for i in 11:
		var x = -1.27 + i * .231
		var c = IVORY if i % 2 == 0 else dye
		var a = Vector3(x, 1.055, .953)
		var b = Vector3(.232, 0, 0)
		var v = Vector3(0, .287, -1.247)
		detail = Vector2.ZERO
		quad(a, a + b, a + b + v, a + v, c)
		quad(a - U * .113, a + b - U * .113, a + b, a, c)
		tri(a - U * .113, a + b * .5 - U * .206, a + b - U * .113, c)
	crate(Vector3(-.852, .086, .351), .442)
	crate(Vector3(-.849, .528, .351), .355)
	crate(Vector3(-.55, .086, .93), .338)
	barrel(Vector3(.904, .086, .494))
	barrel(Vector3(.648, .086, .871), .18)
	detail = TIMBER
	block(.024, .091, .43, .866, .402, .352, POST)
	block(.024, .461, .43, .922, .054, .428, ASH)
	for i in 17:
		var p = Vector3(-.339 + (i % 6) * .137, .529 + rng.randf() * .04, .286 + floori(i / 6) * .14)
		oval(p, Vector3.ONE * .075, TILE if i % 4 else HAY, 5, 3)
	flags(-.9, 1.566, -.62, .62)


func mine(full = true):
	var gray = Color("7f7466")
	detail = Vector2(10, 0)
	for i in 18:
		var a = i * TAU / 18
		var p = Vector3(sin(a) * .72, .04, cos(a) * .52 - .16)
		var s = rng.randf_range(.26, .51)
		if absf(p.x) < .34 and p.z > 0:
			continue
		oval(p, Vector3(s, s * (1.86 - p.z), s), gray.lightened(rng.randf_range(-.11, .22)), 7, 4, .237)
	oval(Vector3(0, .398, -.28), Vector3(.69, .66, .565), gray, 9, 5, .23)
	detail = TIMBER
	# Braced adit and a short, iron-bound ore railway.
	block(0, -.12, .348, .605, .75, .1, NIGHT)
	for i in [-1, 1]:
		var x = i * .309
		for zz in [0., .205]:
			block(x, -.015, .394 - zz, .084, .612, .075, CEDAR)
			block(x, .052, .391 - zz, .115, .077, .091, IRON)
		for k in 4:
			block(x * .81, .14 + k * .124, .37, .037, .086, .068, POST)
	for i in range(-3, 4):
		block(i * .076, .637, .423, .073, .068, .147, BARK if i % 2 == 0 else POST)
	for i in [-1, 1]:
		block(.312 * i, -.11, .481, .119, .89, .157, POST)
		beam(Vector3(.303 * i, .389, .549), Vector3(.103 * i, .669, .549), .066, CEDAR)
	beam(Vector3(-.446, .719, .481), Vector3(.446, .719, .481), .134, ASH)
	for side in [-1, 1]:
		for y in [.086, .539, .704]:
			detail = METAL
			oval(Vector3(.31 * side, y, .562), Vector3(.023, .019, .016), IRON, 5, 3)
	lantern(Vector3(.352, .614, .639))
	for j in 4:
		block(0, .001, .44 + j * .144, .651, .031, .061, POST)
	for i in [-1, 1]:
		detail = METAL
		block(i * .145, .026, .651, .033, .031, .767, SLATE)
		for k in 4:
			oval(Vector3(.184 * i, .031, .44 + k * .144), Vector3.ONE * .014, IRON, 5, 3)
	if full:
		detail = METAL
		for i in 16:
			var p = Vector3(.567 + rng.randf_range(-.226, .184), .174, .598 + rng.randf_range(-.096, .153))
			oval(p, Vector3(.144, .148, .117), GILT, 6, 4, .255)
		for i in 12:
			var p = Vector3(
				-.312 + rng.randf_range(-.15, .544),
				.966 + rng.randf_range(-.056, .081),
				.029 + rng.randf_range(-.091, .15)
			)
			var s = rng.randf_range(.066, .178)
			oval(
				p,
				Vector3(s * .83, s * 1.39, s * .99),
				GILT.lightened(rng.randf_range(-.127, .21)),
				6,
				4,
				.376
			)
		var save = shift(Vector3(-.591, .042, .536), -.587)
		crate(Vector3(0, .0, 0), .229)
		barrel(Vector3(-.12, .0, .243), .111)
		frame = save
	else:
		beam(Vector3(-.35, .074, .643), Vector3(.379, .677, .643), .132, POST)


func ore_skip():
	detail = TIMBER
	for side in [-1, 1]:
		for j in 3:
			block(side * .188, .136 + .052 * j, 0, .032, .05, .31, CEDAR if j % 2 == 0 else ASH)
		block(0, .136, side * .149, .369, .158, .038, POST)
		detail = METAL
		rod(Vector3(-.189, .089, .106 * side), Vector3(.189, .089, .106 * side), .027, IRON)
		detail = TIMBER
	for k in [-1, 1]:
		for j in [-1, 1]:
			detail = METAL
			block(.198 * k, .117, j * .125, .025, .192, .036, IRON)
			rod(Vector3(.121 * k, .099, .103 * j), Vector3(.176 * k, .099, .103 * j), .074, SLATE, 10)
			rod(Vector3(.176 * k, .099, .103 * j), Vector3(.195 * k, .099, .103 * j), .031, GILT, 7)
	detail = METAL
	for j in 8:
		var pos = Vector3(
			rng.randf_range(-.146, .146), rng.randf_range(.269, .334), rng.randf_range(-.108, .108)
		)
		oval(pos, Vector3.ONE * .068, GILT if j % 3 != 1 else SLATE, 7, 4, .286)


func pickaxe():
	rod(Vector3.ZERO, -U * .156, .046, BARK, 6, .03)
	oval(-U * .141, Vector3(.047, .052, .045), Color("cd864b"), 6, 4)
	detail = TIMBER
	rod(Vector3(0, -.158, -.091), Vector3(0, -.158, .324), .016, ASH, 6)
	detail = METAL
	for direction in [-1., 1.]:
		rod(Vector3(0, -.158, .32), Vector3(0, -.158 + direction * .159, .296), .037, SLATE, 6, .007)


func scaffold(width, h):
	var r = width / 2.
	detail = TIMBER
	for i in 4:
		var prev = shift(Vector3.ZERO, i * PI / 2)
		block(-r, -.256, r, .073, h + .34, .073, POST)
		for j in 3:
			var y = j * h * .333
			beam(Vector3(-r, y, r), Vector3(r, y, r), .074, ASH)
			beam(Vector3(-r, y, r), Vector3(r, y + h * .333, r), .039, CEDAR)
		block(0, h, r, .127 + width, .05, .196, CEDAR)
		frame = prev
	flags(r, h, r, .469)
	crate(Vector3(-r + .276, 0, r - .24), .326)


func build(kind, side):
	heraldry(side)
	match kind:
		"Hall":
			hall()
		"Farm":
			farm()
		"Stable":
			stable()
		"Works":
			works()
		"Depot":
			depot()
		"Mine":
			mine()
		"Exhausted":
			mine(false)
		"Sails":
			sails()
		"Scaffold":
			scaffold(2.73, 1.36)
		"Rig":
			scaffold(.99, 1.56)
		"Winch":
			winch()
		"Hoist":
			hoist()
		"Cord":
			rod(Vector3.ZERO, -U, .012, HAY, 5)
		"Wright":
			wright()
		"Mallet":
			mallet()
		"Pick":
			pickaxe()
		"OreSkip":
			ore_skip()
		"Bay", "Palomino":
			stable_head(kind == "Bay")
		"Billet":
			detail = LIGHT
			block(0, 0, 0, .144, .016, .037, Color("ff790f"))


func winch():
	detail = TIMBER
	block(0, -.104, 0, .116, 2.26, .113, POST)
	block(-.214, 1.98, 0, .799, .098, .114, ASH)
	beam(Vector3(0, 1.519, 0), Vector3(-.374, 2., 0), .09, CEDAR)
	beam(Vector3(0, .746, 0), Vector3(.253, 0, 0), .089, CEDAR)
	detail = METAL
	for h in [.484, 1.67, 1.925]:
		block(0, h, 0, .139, .067, .133, IRON)
	rod(Vector3(-.506, 2.04, -.08), Vector3(-.506, 2.04, .08), .097, IRON, 10)
	rod(Vector3(-.506, 2.04, .08), Vector3(-.506, 2.04, .113), .039, GILT, 8)
	rod(Vector3(-.506, 2.11, 0), Vector3(.05, 2.11, 0), .016, HAY, 5)
	rod(Vector3(.052, 2.11, .051), Vector3(.052, .711, .064), .016, HAY, 5)
	wheel(Vector3(0, .693, .152), .189)


func hoist():
	crate(Vector3(0, -.428, 0), .29)
	detail = TIMBER
	for x in [-.126, .126]:
		for z in [-.11, .11]:
			rod(Vector3(x, -.164, z), Vector3.ZERO, .013, HAY, 5)
	detail = METAL
	oval(Vector3.ZERO, Vector3(.036, .045, .035), IRON, 6, 4)


func wright():
	var skin = Color("bd7949")
	for s in [-1, 1]:
		rod(Vector3(s * .069, .037, -.052 * s), Vector3(s * .053, .254, 0), .049, POST, 6)
		oval(Vector3(s * .069, .037, .014 - .052 * s), Vector3(.054, .047, .084), NIGHT, 6, 4)
	taper(U * .22, .118, .097, .219, dye, 8)
	taper(U * .266, .127, .123, .045, POST, 8)
	oval(U * .47, Vector3(.069, .091, .073), skin, 8, 5)
	oval(U * .503, Vector3(.086, .079, .083), CEDAR, 7, 4)
	taper(U * .504, .123, .116, .028, ASH, 8)
	oval(Vector3(0, .461, .067), Vector3(.015, .019, .023), skin, 5, 4)
	oval(Vector3(0, .435, .045), Vector3(.062, .054, .045), POST, 6, 4)
	rod(Vector3(-.1, .411, 0), Vector3(-.117, .283, .114), .044, dye, 6, .033)
	oval(Vector3(-.12, .286, .124), Vector3.ONE * .039, skin, 6, 4)
	# Work apron
	block(0, .176, .098, .182, .18, .027, BARK)
	block(0, .281, .112, .044, .047, .026, GILT)


func mallet():
	rod(Vector3.ZERO, -U * .156, .043, dye, 6, .031)
	oval(-U * .145, Vector3(.044, .056, .045), Color("bd7949"), 6, 4)
	detail = TIMBER
	rod(Vector3(0, -.158, -.046), Vector3(0, -.158, .211), .015, ASH, 5)
	detail = METAL
	block(0, -.249, .169, .078, .164, .061, IRON)
	block(0, -.251, .169, .086, .037, .069, SLATE)
