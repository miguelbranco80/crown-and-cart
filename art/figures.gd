extends "res://art/village.gd"
## Each entry records a local joint pivot and its mesh. Blueprints are shared
## between all units of a type, only transforms are unique to each actor.
const SKIN = Color("d19360")
const CHAIN = Color("536576")
const PLATE = Color("acc1cb")
const LEATHER = Color("663b25")
const BLACK = Color("251d20")
const X = Vector3.RIGHT
const Z = Vector3.BACK
var parts = []
var shared_parts = {}


func joint(id: String, parent: String, at = Vector3.ZERO):
	# Wheels, hooves, armor and even limbs can be identical between several
	# units. Match the full geometry and colors before uploading any mesh.
	# Buffers in this key stay immutable and the following joint starts fresh.
	var key = [vertices, normals, colors, params, indices]
	if not shared_parts.has(key):
		shared_parts[key] = mesh()
	parts.append([id, parent, at, shared_parts[key]])
	vertices = PackedVector3Array()
	normals = PackedVector3Array()
	colors = PackedColorArray()
	params = PackedVector2Array()
	indices = PackedInt32Array()
	detail = Vector2.ZERO
	frame = Transform3D.IDENTITY


func segment(a, b, r, s, c):
	rod(a, b, r, c, 7, s)


func shield():
	detail = METAL
	# Heater shield with a reinforced perimeter, blue or red enamel and a star.
	for layer in 3:
		var t = [1.0, .91, .83][layer]
		var col = [IRON, GILT, dye][layer]
		var z = .011 * layer
		var a = Vector3(-.137, .155, z)
		var b = Vector3(.137, .155, z)
		var c = Vector3(.108, -.061, z + .021)
		var d = Vector3(0, -.184, z + .032)
		var e = Vector3(-.108, -.061, z + .021)
		quad(e * t, c * t, b * t, a * t, col)
		tri(e * t, d * t, c * t, col)
	detail = Vector2.ZERO
	# Rivets at the corners and at the point of the heater shield.
	for p in [
		Vector3(.121, .136, .024),
		Vector3(-.121, .136, .024),
		Vector3(.096, -.054, .043),
		Vector3(-.096, -.054, .043),
		Vector3(.0, -.164, .058)
	]:
		oval(p, Vector3.ONE * .009, IVORY, 5, 3)
	var mid = Vector3(0, .03, .047)
	for i in 8:
		var r = .103 if i % 2 == 0 else .034
		var s = .034 if i % 2 == 0 else .103
		var p = Vector3(cos(i * PI / 4), sin(i * PI / 4), 0) * r
		var q = Vector3(cos((i + 1) * PI / 4), sin((i + 1) * PI / 4), 0) * s
		tri(mid, mid + p, mid + q, IVORY)
	oval(mid + Z * .006, Vector3.ONE * .024, GILT, 6, 4)


# An open nasal helm for foot soldiers. The narrow gaps between the brass
# brim, the eye slit and the cheek guards remain readable at parade scale.
func head(kind):
	var archer = kind == "Bow"
	var mounted = kind == "Rider"
	var mail = Color("394658")
	var bronze = Color("b07739")
	var skin = SKIN.lightened(.133)
	detail = Vector2.ZERO
	oval(Vector3(0, .019, .008), Vector3(.083, .104, .085), skin, 11, 7)
	oval(Vector3(0, .004, .086), Vector3(.016, .019, .021), skin, 7, 4)
	for s in [-1, 1]:
		# A small glint keeps the eyes legible under the hood.
		var x = s * .031
		oval(Vector3(x, .021, .087), Vector3(.015, .009, .007), BLACK, 6, 4)
		oval(Vector3(x - .003, .024, .093), Vector3(.0045, .004, .0025), IVORY, 5, 3)
		rod(Vector3(s * .016, .032, .092), Vector3(s * .047, .037, .082), .0056, POST, 5)
	if archer:
		oval(Vector3(0, .03, -.033), Vector3(.108, .123, .107), dye, 11, 7)
		oval(Vector3(0, .089, .023), Vector3(.106, .068, .093), dye, 11, 6)
		segment(Vector3(0, .125, 0), Vector3(0, .13, -.159), .059, .006, velvet)
		for s in [-1, 1]:
			# Folded hood trimmed in wool on either side of the face.
			var rim = Vector3(s * .083, .031, .057)
			rod(Vector3(s * .061, -.055, .042), rim, .024, velvet, 6, .019)
			rod(rim, Vector3(s * .045, .082, .09), .018, velvet, 6, .023)
		rod(Vector3(-.055, .087, .093), Vector3(.055, .087, .093), .015, velvet, 8)
		# A split feather with a gilt pin above the left ear.
		var pin = Vector3(.096, .081, .035)
		var tip = Vector3(.128, .211, -.089)
		rod(pin, tip, .004, POST, 5)
		for j in 7:
			var t = (j + 1) / 8.
			var point = pin.lerp(tip, t)
			var width = sin(t * PI) * .028
			for s in [-1, 1]:
				tri(
					point,
					point + (tip - pin) * .188,
					point + Vector3(0, .023 + width * s, -.019 + width * s),
					GILT if s > 0 else IVORY
				)
		oval(pin, Vector3.ONE * .022, GILT, 7, 4)
		oval(Vector3(0, -.042, .052), Vector3(.057, .05, .044), LEATHER, 9, 5)
		for s in [-1, 1]:
			segment(Vector3(0, -.012, .094), Vector3(s * .046, -.028, .08), .012, .005, BARK)
		block(0, -.03, .095, .034, .008, .005, NIGHT)
	else:
		detail = METAL
		oval(Vector3(0, .021, -.023), Vector3(.104, .111, .094), mail, 11, 7)
		taper(U * .043, .112, .094, .072, PLATE, 12)
		oval(U * .099, Vector3(.10, .062, .099), PLATE, 12, 6)
		taper(U * .037, .121, .116, .018, GILT, 12)
		taper(U * .054, .114, .112, .008, bronze, 12)
		# Polished centre rib and the rear neck guard.
		rod(Vector3(0, .056, .109), Vector3(0, .128, .084), .009, GILT, 6)
		rod(Vector3(0, .128, .084), Vector3(0, .159, .015), .009, GILT, 6)
		for s in [-1, 1]:
			var edge = Vector3(s * .078, -.052, .058)
			var cap = Vector3(s * .096, .048, .056)
			var lip = Vector3(s * .059, .026, .096)
			quad(edge, Vector3(s * .042, -.034, .094), lip, cap, PLATE, .74)
			quad(edge, cap, Vector3(s * .097, .026, -.052), Vector3(s * .085, -.058, -.066), CHAIN, .73)
			rod(edge, Vector3(s * .042, -.034, .094), .004, GILT, 5)
			oval(Vector3(s * .097, .02, .061), Vector3.ONE * .009, GILT, 6, 4)
			oval(Vector3(s * .051, .085, .096), Vector3.ONE * .006, CHAIN, 5, 3)
		if mounted:
			taper(U * -.058, .081, .119, .066, PLATE, 12)
			taper(U * -.062, .083, .085, .009, GILT, 12)
			for i in range(-2, 3):
				block(i * .023, -.039, .099 - abs(i) * .005, .009, .033, .019, NIGHT)
		else:
			oval(Vector3(0, -.043, .051), Vector3(.052, .041, .032), Color("513129"), 8, 4)
			rod(Vector3(-.018, -.025, .088), Vector3(.018, -.025, .088), .004, NIGHT, 5)
		block(0, -.007, .108, .016, .063, .018, PLATE)
		oval(Vector3(0, .04, .119), Vector3.ONE * .009, GILT, 6, 3)
		taper(U * .129, .038, .042, .039, bronze, 8)
		taper(U * .164, .047, .043, .012, GILT, 8)
		detail = Vector2.ZERO
		segment(U * .162, U * .224, .026, .044, pennant)
		for i in [-1, 0, 1]:
			var root = Vector3(i * .015, .221, .0)
			var curl = Vector3(i * .029, .228 - .015 * abs(i), -.109)
			var tail = Vector3(i * .033, .109 + .019 * i, -.207 + .015 * i)
			var c = pennant.lightened(.156) if i == 0 else dye
			segment(root, curl, .028, .026, c)
			segment(curl, tail, .028, .006, c)


func bow():
	detail = TIMBER
	for s in [-1, 1]:
		var a = Vector3(0, .04, 0)
		for j in 5:
			var t = (j + 1) / 5.
			var b = Vector3(0, .04 + s * t * .37, -.173 * t * t + .018 * sin(t * PI))
			segment(a, b, .018 - t * .006, .018 - t * .007, ASH)
			a = b
	detail = Vector2.ZERO
	segment(-U * .049, U * .092, .022, .022, LEATHER)


func bowstring():
	for s in [-1, 1]:
		segment(Vector3.ZERO, Z, .004, .003, IVORY)
		joint("cord" + str(s), "bow")
	detail = TIMBER
	rod(Vector3.ZERO, Z * .484, .008, POST)
	for i in 3:
		var d = Vector3.RIGHT.rotated(Z, TAU * i / 3.) * .019
		quad(Z * .027, Z * .115, Z * .079 + d, Z * .018 + d, IVORY)
	detail = METAL
	segment(Z * .484, Z * .55, .022, .0, PLATE)
	joint("shaft", "bow")


func lance(knight):
	detail = TIMBER
	var length = 1.41 if knight else 1.12
	segment(U * -.48, U * length, .023, .016, ASH)
	detail = METAL
	taper(U * (length - .136), .031, .029, .139, IRON, 6)
	taper(U * length, .053, 0, .208, PLATE, 5)
	detail = Vector2.ZERO
	if knight:
		var a = U * (length - .06)
		tri(a, a - U * .168, a - U * .19 - Z * .35, dye)
		tri(a, a - U * .036, a - U * .14 - Z * .34, GILT)
	else:
		taper(U * (length - .149), .033, .033, .044, GILT, 6)


func human(kind):
	var ride = kind == "Rider"
	var ranged = kind == "Bow"
	# Hips, breastplate and belt.
	oval(Vector3(0, .137, 0), Vector3(.139, .163, .09), dye, 9, 6)
	taper(-U * .077, .144, .102, .15, dye, 10)
	taper(-U * .077, .149, .148, .022, GILT, 10)
	taper(U * .022, .123, .124, .041, LEATHER, 10)
	box(Vector3(0, .044, .123), Vector3(.053, .047, .023), GILT)
	detail = METAL
	taper(U * .177, .126, .146, .079, CHAIN if ranged else PLATE, 10)
	taper(U * .248, .152, .103, .05, velvet if ranged else CHAIN, 10)
	block(0, .107, .092, .108, .162, .023, dye)
	block(0, .149, .113, .032, .113, .009, IVORY)
	taper(U * .252, .154, .154, .013, GILT, 10)
	taper(U * .164, .13, .137, .014, IRON if not ranged else POST, 10)
	for side in [-1, 1]:
		var clasp = Vector3(side * .091, .254, .108)
		oval(clasp, Vector3(.019, .018, .011), GILT, 6, 4)
		rod(clasp, Vector3(0, .213, .148), .005, GILT, 5)
		beam(Vector3(side * .105, .079, .065), Vector3(side * .08, .174, .095), .012, velvet)
		rod(Vector3(side * .011, -.051, .141), Vector3(side * .018, .016, .115), .005, velvet, 5)
	if not ranged:
		# A pair of narrow lames over the lower breastplate.
		for i in 2:
			taper(U * (.098 + i * .034), .131, .127, .033, CHAIN.lerp(PLATE, .36), 10)
			taper(U * (.091 + i * .034), .132, .132, .008, PLATE, 10)
	detail = Vector2.ZERO
	if ranged:
		segment(Vector3(.056, -.021, -.113), Vector3(.111, .309, -.144), .048, .051, LEATHER)
		for j in 4:
			var a = Vector3(.095 + j * .018, .25, -.136)
			var p = a + Vector3(0, .141 + .023 * (j % 2), -.008)
			segment(a, p, .007, .007, ASH)
			segment(p, p + U * .046, .013, .006, IVORY)
	joint("body", "saddle" if ride else "", Vector3.ZERO if ride else U * .477)
	head(kind)
	joint("head", "body", U * .364)
	# Pleats, gold piping and flexible corners are all pinned at the neck.
	for i in 8:
		for j in 4:
			var k = vertices.size()
			for ij in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var across = (i + ij.x) / 4. - 1.
				var drop = [.0, .39, .72, .93, 1.][j + ij.y]
				var fold = cos(across * PI * 2.45) * drop
				var tip = drop * (1. - .11 * across * across)
				var q = Vector3(across * (.117 + .076 * drop), -.316 * tip, -drop * .118 + .029 * fold)
				detail = Vector2(8, drop)
				var n = Vector3(.37 * sin(across * PI * 2.45), .406, -1.).normalized()
				vertex(q, n, (GILT if j == 3 else dye).lightened(fold * .11))
			indices.append_array(PackedInt32Array([k, k + 2, k + 1, k, k + 3, k + 2]))
	joint("cloak", "body", Vector3(0, .25, -.084))
	for s in [-1, 1]:
		var suffix = str(s)
		detail = METAL
		oval(Vector3.ZERO, Vector3(.078, .076, .079), LEATHER if ranged else PLATE, 8, 5)
		if not ranged:
			taper(U * -.029, .079, .079, .02, CHAIN, 9)
			taper(U * -.032, .081, .081, .009, GILT, 9)
			oval(Vector3(.07 * s, .014, .01), Vector3.ONE * .013, GILT, 6, 3)
		segment(Vector3.ZERO, -U * .167, .055, .041, dye)
		segment(-U * .134, -U * .164, .048, .052, GILT if not ranged else LEATHER)
		joint("arm" + suffix, "body", Vector3(s * .142, .23, 0))
		detail = METAL
		segment(Vector3.ZERO, -U * .153, .046, .033, LEATHER if ranged else CHAIN)
		segment(-U * .054, -U * .093, .052, .041, PLATE if not ranged else ASH)
		oval(-U * .168, Vector3(.046, .052, .05), LEATHER, 7, 5)
		joint("wrist" + suffix, "arm" + suffix, -U * .159)
		detail = METAL
		segment(Vector3.ZERO, -U * .207, .061, .047, CHAIN)
		oval(-U * .195, Vector3(.052, .054, .066), PLATE if not ranged else LEATHER, 7, 5)
		joint("thigh" + suffix, "body", Vector3(s * (.162 if ride else .069), 0, 0))
		segment(Vector3.ZERO, -U * .185, .052, .034, LEATHER)
		segment(-U * .021, -U * .061, .055, .053, ASH if ranged else PLATE)
		if not ride:
			segment(-U * .126, -U * .178, .046, .042, LEATHER)
			segment(-U * .125, -U * .139, .047, .046, ASH)
			joint("boot" + suffix, "thigh" + suffix, -U * .208)
			oval(Vector3(.0, .003, .019), Vector3(.043, .044, .086), BLACK, 8, 5)
			oval(Vector3(.0, .011, -.006), Vector3(.044, .049, .051), LEATHER, 7, 5)
			box(Vector3(0, -.038, .023), Vector3(.078, .018, .143), BLACK)
			oval(Vector3(.0, -.012, .074), Vector3(.044, .031, .039), BLACK, 8, 5)
			segment(Vector3(0, .015, .021), Vector3(0, .015, .043), .034, .032, LEATHER)
			joint("shoe" + suffix, "boot" + suffix, -U * .203)
			continue
		oval(Vector3(0, -.203, .022), Vector3(.048, .048, .093), BLACK, 7, 4)
		var toe = Vector3(.052 * s, -.24, .043)
		rod(Vector3(.055 * s, -.02, -.024), toe, .008, LEATHER, 5)
		rod(Vector3(-.035 * s, -.24, .043), toe, .012, GILT, 5)
		rod(Vector3(.044 * s, -.148, .038), toe, .007, GILT, 5)
		joint("boot" + suffix, "thigh" + suffix, -U * .208)
	if ranged:
		bow()
		joint("bow", "wrist1", Vector3(0, -.168, 0))
		bowstring()
	else:
		lance(ride)
		joint("pike", "wrist-1", Vector3(-.016, -.171, .031))
		shield()
		joint("shield", "wrist1", Vector3(.031, -.181, -.021))
		if ride:
			for side in [-1, 1]:
				rod(Vector3.ZERO, Vector3.BACK, .008, LEATHER, 5)
				joint("rein" + str(side), "")


func horse(pulling, variation):
	var coat = (
		Color("99502c")
		if pulling
		else [Color("88401e"), Color("664333"), Color("cdbea7"), Color("442f2b"), Color("a75828")][variation]
	)
	var mane = Color("332021") if variation != 2 else Color("73655c")
	var socks = Color("e2cd99")
	# The root is between the fore and hind hoof contacts, aligned to +Z.
	var base = Vector3(0, .69, .518 if pulling else 0.)
	oval(Vector3.ZERO, Vector3(.208, .213, .478), coat, 12, 8)
	oval(Vector3(0, .026, -.314), Vector3(.224, .222, .244), coat, 11, 7)
	oval(Vector3(0, .018, .277), Vector3(.199, .224, .204), coat, 11, 7)
	for s in [-1, 1]:
		if not pulling:
			var x = s * .215
			quad(
				Vector3(x, -.176, -.336),
				Vector3(x, -.176, .202),
				Vector3(x, .067, .184),
				Vector3(x, .067, -.319),
				dye,
				.59
			)
			tri(Vector3(x, -.17, -.336), Vector3(x, -.247, -.06), Vector3(x, -.17, .202), dye)
			beam(Vector3(x, -.17, -.336), Vector3(x, -.247, -.06), .018, GILT)
			beam(Vector3(x, -.247, -.06), Vector3(x, -.17, .202), .018, GILT)
			oval(Vector3(s * .216, -.046, -.209), Vector3(.018, .073, .072), GILT, 8, 5)
			oval(Vector3(s * .228, -.046, -.209), Vector3(.017, .049, .048), dye, 8, 5)
		else:
			rod(Vector3(.2 * s, -.09, .26), Vector3(.185 * s, .119, .26), .033, BLACK)
			oval(Vector3(.196 * s, .023, .26), Vector3(.025, .033, .036), GILT, 7, 5)
	if not pulling:
		oval(Vector3(0, .19, -.025), Vector3(.198, .062, .234), LEATHER, 10, 6)
		# Padded breast strap with a gilt boss and a swallowtail pennon.
		var heart = Vector3(0, .004, .493)
		for side in [-1, 1]:
			var edge = Vector3(.167 * side, .037, .399)
			beam(Vector3(.226 * side, .103, .077), edge, .043, LEATHER)
			beam(edge, heart, .037, LEATHER)
			oval(edge, Vector3.ONE * .027, GILT, 7, 4)
			tri(heart, Vector3(.082 * side, .02, .482), Vector3(.044 * side, -.158, .452), dye)
		oval(heart, Vector3(.058, .056, .027), GILT, 9, 5)
		oval(heart + Z * .017, Vector3(.039, .038, .021), dye, 8, 4)
		oval(heart + Z * .039, Vector3(.014, .014, .005), IVORY, 6, 4)
	else:
		# A collar and a belly band support the carriage shafts.
		for zz in [-.101, .211]:
			for i in 10:
				var a = Vector3(.216 * cos(i * PI / 10.), .224 * sin(i * PI / 10.), zz)
				var b = Vector3(.216 * cos((i + 1) * PI / 10.), .224 * sin((i + 1) * PI / 10.), zz)
				rod(a, b, .024, BLACK, 6)
			rod(Vector3(0, .22, zz - .023), Vector3(0, .22, zz + .023), .035, GILT, 6)
	joint("horse", "", base)
	if not pulling:
		oval(Vector3.ZERO, Vector3(.16, .061, .172), POST, 8, 5)
		joint("saddle", "horse", Vector3(0, .246, -.032))
	# Withers, arched neck, mane, head, bridle and reins move as one.
	segment(Vector3.ZERO, Vector3(0, .335, .174), .181, .098, coat)
	oval(Vector3(0, .157, .074), Vector3(.136, .22, .155), coat, 10, 6, 0., .85, Basis(X, .41))
	for j in 6:
		var p = Vector3(0, .097 + j * .05, -.125 + j * .042)
		oval(p, Vector3(.068, .105, .078), mane, 7, 5, 0., .9, Basis(X, 1.09))
	oval(Vector3(0, .327, .233), Vector3(.112, .137, .173), coat, 10, 7, 0., .89, Basis(X, .41))
	segment(Vector3(0, .369, .249), Vector3(0, .213, .46), .106, .079, coat.lightened(.073))
	oval(Vector3(0, .207, .464), Vector3(.081, .078, .102), mane.lightened(.114), 9, 6)
	if not pulling:
		# The chamfron leaves both eyes and the nostrils clear.
		detail = METAL
		var brow = Vector3(0, .457, .282)
		var nose = Vector3(0, .303, .473)
		for s in [-1, 1]:
			var cheek = Vector3(s * .094, .412, .3)
			var bridge = Vector3(0, .398, .383)
			tri(brow, cheek, bridge, CHAIN)
			tri(cheek, nose, bridge, PLATE)
			rod(cheek, nose, .008, GILT, 5)
		rod(brow, nose, .016, GILT, 5)
		oval(Vector3(0, .42, .363), Vector3(.034, .035, .03), dye, 7, 5)
		detail = Vector2.ZERO
	elif variation != 3:
		segment(Vector3(0, .445, .27), Vector3(0, .285, .482), .027, .019, IVORY)
	if variation == 2:
		for k in 16:
			var theta = k * 2.39996
			var p = Vector3(.114 * sin(theta), .30 + .05 * cos(k * .783), .235 + .11 * cos(theta))
			oval(p, Vector3(.008, .018, .018), mane, 5, 3)
	for s in [-1, 1]:
		segment(Vector3(s * .067, .407, .172), Vector3(s * .101, .568, .211), .047, .002, coat)
		oval(Vector3(s * .098, .37, .3), Vector3(.018, .024, .023), BLACK, 8, 5)
		oval(Vector3(s * .114, .38, .305), Vector3(.004, .007, .005), IVORY, 5, 3)
		oval(Vector3(s * .059, .224, .516), Vector3(.019, .016, .021), BLACK, 7, 4)
		var bit = Vector3(s * .094, .225, .418)
		rod(Vector3(s * .104, .433, .202), bit, .012, BLACK, 5)
		oval(bit, Vector3.ONE * .024, GILT, 7, 4)
	beam(Vector3(-.083, .292, .451), Vector3(.083, .292, .451), .025, LEATHER)
	joint("neck", "horse", Vector3(0, .072, .249))
	segment(Vector3.ZERO, Vector3(0, -.192, -.122), .039, .077, mane)
	segment(Vector3(0, -.192, -.122), Vector3(0, -.535, -.184), .077, .03, mane)
	for i in 4:
		var root = Vector3(.032 * (i - 1.5), -.128, -.098)
		segment(
			root,
			root + Vector3(.024 * (i - 1.5), -.347 - .043 * (i % 3), -.136),
			.034,
			.009,
			mane.lightened(.036 * (i % 3))
		)
	joint("tail", "horse", Vector3(0, .115, -.492))
	# A forward bending knee on each foreleg, a reversed hock on each hind leg.
	for i in 4:
		var s = -1 if i % 2 == 0 else 1
		var rear = i >= 2
		var suffix = str(i)
		var thick = .113 if rear else .089
		oval(Vector3(0, -.062, 0), Vector3(.075, .167, thick), coat, 8, 6)
		segment(-U * .066, -U * .308, thick * .82, .041, coat)
		oval(-U * .304, Vector3(.047, .064, .051), coat, 8, 4)
		joint("upper" + suffix, "horse", Vector3(.128 * s, -.008, -.324 if rear else .324))
		segment(Vector3.ZERO, -U * .24, .038, .029, mane)
		segment(-U * .209, -U * .282, .036, .036, socks)
		joint("shin" + suffix, "upper" + suffix, -U * .304)
		segment(Vector3.ZERO, Vector3(0, -.072, .027), .036, .044, socks)
		taper(Vector3(0, -.116, .042), .061, .048, .069, BLACK, 8)
		joint("hoof" + suffix, "shin" + suffix, -U * .255)


# The carter rides on the forward bench. A separate torso and head allow
# the driver to absorb the wagon's rocking motion while looking at the road.
func driver():
	detail = TIMBER
	block(0, .444, .329, .54, .055, .166, ASH)
	for side in [-1, 1]:
		var x = side * .078
		segment(Vector3(x, .533, .303), Vector3(x, .495, .488), .063, .058, velvet)
		segment(Vector3(x, .491, .478), Vector3(x, .331, .456), .051, .043, POST)
		oval(Vector3(x, .318, .501), Vector3(.052, .042, .077), BLACK, 6, 4)
	joint("bench", "wagon")
	taper(Vector3.ZERO, .129, .11, .197, dye, 8)
	taper(U * .047, .134, .128, .027, LEATHER, 8)
	taper(U * .188, .13, .071, .033, IVORY, 8)
	for side in [-1, 1]:
		var shoulder = Vector3(side * .105, .174, 0)
		var elbow = Vector3(side * .139, .107, .094)
		var hand = Vector3(side * .125, .134, .229)
		segment(shoulder, elbow, .054, .042, dye)
		segment(elbow, hand, .04, .027, IVORY)
		oval(hand, Vector3.ONE * .038, LEATHER, 6, 3)
	joint("driver", "bench", Vector3(0, .529, .315))
	oval(U * .076, Vector3(.069, .084, .075), SKIN, 7, 5)
	oval(Vector3(0, .061, .041), Vector3(.071, .056, .055), BARK, 7, 4)
	oval(Vector3(0, .076, .082), Vector3(.018, .018, .027), SKIN, 6, 3)
	for side in [-1, 1]:
		oval(Vector3(side * .035, .096, .064), Vector3.ONE * .009, NIGHT, 5, 3)
	taper(U * .127, .133, .132, .021, HAY, 10)
	taper(U * .143, .089, .071, .077, ASH, 10)
	taper(U * .147, .091, .086, .024, dye, 10)
	joint("bonnet", "driver", U * .18)
	for side in [-1, 1]:
		rod(Vector3.ZERO, Vector3.BACK, .009, LEATHER, 5)
		joint("rein" + str(side), "")


func vehicle(cart):
	var z = -.514 if cart else 0.
	var w = .574 if cart else .661
	var length = .875 if cart else 1.196
	detail = TIMBER
	for j in range(7):
		block(
			0, .214, -length * .43 + j * length / 7, w, .065, length * .137, CEDAR.darkened(.054 * (j % 3))
		)
	for side in [-1, 1]:
		block(side * w * .4, .18, 0, .069, .082, length + .08, POST)
		if cart:
			for j in range(4):
				block(side * w * .5, .279 + j * .068, 0, .044, .062, length, ASH if j == 3 else CEDAR)
			block(0, .269, side * length * .49, w, .153, .052, CEDAR)
			beam(Vector3(side * .279, .213, length * .46), Vector3(side * .233, .661, 1.33), .045, POST)
		else:
			for j in [-1, 1]:
				block(side * w * .414, .21, j * .407, .067, .485, .065, POST)
				beam(
					Vector3(side * w * .418, .517, j * .455),
					Vector3(side * w * .412, .271, j * .224),
					.052,
					CEDAR
				)
	for k in [-1, 1]:
		rod(
			Vector3(-w * .641, .183, k * length * .339),
			Vector3(w * .641, .183, k * length * .339),
			.037,
			IRON
		)
	if cart:
		for j in 5:
			block(-.229 + j * .114, .376, -.084, .111, .095, length * .68, dye if j % 2 == 0 else velvet)
		# Ribbed linen canopy over the front of the wagon.
		for i in 10:
			var prev = Vector3(cos(i * PI / 10.) * w * .528, .55 + .263 * sin(i * PI / 10.), 0)
			var nxt = Vector3(cos((i + 1) * PI / 10.) * w * .528, .55 + .263 * sin((i + 1) * PI / 10.), 0)
			var front = Z * .202
			detail = Vector2.ZERO
			quad(prev, nxt, nxt + front, prev + front, IVORY)
			rod(prev, nxt, .021, LEATHER, 5)
			rod(prev + front, nxt + front, .019, LEATHER, 5)
	else:
		tent_roof(Vector3(0, .676, 0), w * 1.28, length * 1.06, .253, .095, roof)
		for i in [-1, 1]:
			block(i * .354, .533, 0, .04, .167, 1.142, dye)
			beam(Vector3(i * .27, .693, -.55), Vector3(i * .27, .693, .55), .061, GILT)
	joint("wagon", "", Vector3(0, 0, z))
	for i in 4:
		var side = 1 if i % 2 == 0 else -1
		wheel(Vector3.ZERO, .165)
		joint(
			"wheel" + str(i), "wagon", Vector3(side * w * .593, .187, length * .339 * (1 if i < 2 else -1))
		)
	if cart:
		detail = METAL
		for j in 11:
			var p = Vector3(
				(j % 4 - 1.5) * .123, .484 + rng.randf_range(.01, .093), -.104 - floori(j / 4) * .095
			)
			oval(p, Vector3(.082, .088, .097), GILT, 6, 4, .217)
		joint("load", "wagon")
		driver()
	else:
		detail = TIMBER
		rod(-Z * .631, Z * .816, .102, CEDAR, 12)
		detail = METAL
		for zz in [-.582, .555, .737]:
			rod(Z * zz, Z * (zz + .099), .117, IRON, 10)
		rod(Z * .773, Z * .932, .145, CHAIN, 10)
		tapered_head()
		joint("log", "wagon", Vector3(0, .422, 0))


func artillery():
	# Oak chassis with a rope torsion bundle, brass axle collars, a padded
	# crossbar to brake the throwing arm and a stone held in its iron cup.
	for sign_x in [-1, 1]:
		var x = sign_x * .332
		detail = TIMBER
		block(x, .192, 0, .122, .149, 1.459, CEDAR)
		block(x, .28, .414, .123, .663, .139, POST)
		beam(Vector3(x, .32, -.23), Vector3(x, .78, .415), .106, ASH)
		block(x, .32, -.536, .081, .193, .242, dye)
		for z in [-.62, -.313, .55]:
			detail = METAL
			block(x, .182, z, .131, .173, .068, IRON)
			rod(Vector3(x, .313, z), Vector3(x, .365, z), .023, GILT, 6)
		for z in [-.411, .46]:
			rod(Vector3(-.51, .20, z), Vector3(.51, .20, z), .047, IRON, 8)
	for i in 8:
		detail = TIMBER
		block(0, .26, -.61 + i * .173, .56, .054, .164, CEDAR.lightened(.045 * (i % 3)))
	detail = METAL
	for i in 14:
		var p = ray(i, 14) * .11
		p = Vector3(-.408, p.x + .441, p.z - .037)
		rod(p, p + Vector3.RIGHT * .816, .028, Color("d1af78"), 6)
	for sign_x in [-1, 1]:
		rod(Vector3(.35 * sign_x, .441, -.037), Vector3(.454 * sign_x, .441, -.037), .122, IRON)
		rod(Vector3(.454 * sign_x, .441, -.037), Vector3(.47 * sign_x, .441, -.037), .077, GILT)
		rod(Vector3(.347 * sign_x, .74, .41), Vector3(.35 * sign_x, .918, .41), .074, GILT, 6)
	rod(Vector3(-.432, .858, .413), Vector3(.432, .858, .413), .081, POST, 8)
	rod(Vector3(-.207, .858, .413), Vector3(.207, .858, .413), .099, velvet, 10)
	for i in [-1, 1]:
		rod(Vector3(.256 * i, .858, .413), Vector3(.309 * i, .858, .413), .092, dye, 8)
	for i in 4:
		oval(
			Vector3(.112 * (1 - 2 * (i % 2)), .399, .477 + floori(i / 2.) * .169),
			Vector3.ONE * .109,
			SLATE,
			7,
			4,
			.116
		)
	joint("wagon", "", Vector3.ZERO)
	for i in 4:
		wheel(Vector3.ZERO, .184)
		joint("wheel" + str(i), "wagon", Vector3(.469 * (1 - 2 * (i % 2)), .205, .46 if i < 2 else -.411))
	detail = TIMBER
	beam(-U * .213, U * .996, .09, ASH, .11)
	detail = METAL
	for y in [.215, .72, .845]:
		block(0, y, 0, .112, .065, .131, IRON)
	for x in [-.115, .115]:
		beam(Vector3.ZERO, Vector3(x, .269, 0), .044, POST)
		beam(Vector3(x, .269, 0), U * .577, .04, POST)
	for i in 2:
		rod(Vector3(-.155, .96, .076 - .133 * i), Vector3(.155, .96, .076 - .133 * i), .052, IRON, 8)
	for x in [-.139, .139]:
		beam(Vector3(x, .96, -.11), Vector3(x, 1.02, .155), .044, GILT)
	joint("spoon", "wagon", Vector3(0, .441, -.037))
	oval(Vector3.ZERO, Vector3.ONE * .141, Color("615d56"), 9, 6, .096)
	joint("stone", "spoon", Vector3(0, 1.057, .092))


func tapered_head():
	segment(Z * .92, Z * 1.017, .117, .068, PLATE)


func build_unit(kind, side, variation = 0):
	heraldry(side)
	if kind in ["Rider", "Cart"]:
		horse(kind == "Cart", variation)
	if kind == "Onager":
		artillery()
	elif kind in ["Cart", "Ram"]:
		vehicle(kind == "Cart")
	else:
		human(kind)
	return parts
