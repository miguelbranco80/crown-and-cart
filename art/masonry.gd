extends "res://art/mesh.gd"
# Shared scale and materials for all guilds and fortified buildings.
const U = Vector3.UP
const YAW = Vector3.UP
const FORWARD = Vector3.BACK
const LIMESTONE = Color("cfbfa1")
const IVORY = Color("f5e2bc")
const BLOCK = Color("96846e")
const SLATE = Color("4a5461")
const NIGHT = Color("24212a")
const POST = Color("5a3523")
const CEDAR = Color("a46536")
const ASH = Color("d79b59")
const IRON = Color("444652")
const GILT = Color("efb94b")
const FIRE = Color("ffb336")
const TILE = Color("9e4125")
const TIMBER = Vector2(1, 0)
const STONE = Vector2(2, 0)
const ROOF = Vector2(3, 0)
const METAL = Vector2(4, 0)
const LIGHT = Vector2(5, 0)
var dye = Color("165fae")
var velvet = Color("163867")
var roof = Color("315c8e")
var pennant = Color("3689e5")


func heraldry(side):
	if side == 1:
		dye = Color("c61f27")
		velvet = Color("641928")
		roof = Color("9b3437")
		pennant = Color("ef4742")


func shift(loc, angle = 0.0):
	var old = frame
	frame = old * Transform3D(Basis(U, angle), loc)
	return old


func block(x, y, z, w, h, d, col, ao = 0.85):
	box(Vector3(x, y + h / 2, z), Vector3(w, h, d), col, ao)


func flags(x, y, z, w = 0.75):
	var old = shift(Vector3(x, y, z))
	var h = w * 1.6
	detail = METAL
	rod(Vector3.ZERO, U * h, 0.017, POST)
	oval(U * h, Vector3.ONE * 0.049, GILT, 7, 4)
	rod(U * h, U * (h + 0.13), 0.034, GILT, 6, 0.0)
	# A continuous silk ribbon. Adjacent strips share identical coordinates
	# and weights, including through the vertical stripe and curved hem.
	var cols = 24
	for i in cols:
		for band in 3:
			var k = vertices.size()
			for corner in [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 0)]:
				var u = float(i + corner.x) / cols
				var v = [0., .072, .928, 1.][band + corner.y]
				var bottom = w * (.51 - .18 * pow(u, 5.))
				detail = Vector2(7., u)
				var pos = Vector3(
					u * w, h - .053 - .044 * sin(PI * u) - v * bottom, .046 * sin(13. * u) * u
				)
				var tint = GILT if band != 1 or i in [3, 4, 22, 23] else pennant
				vertex(pos, Vector3(-.32 * cos(u * 12.), 0, 1).normalized(), tint.darkened(v * .125))
			indices.append_array(PackedInt32Array([k, k + 2, k + 1, k, k + 3, k + 2]))
	detail = Vector2.ZERO
	frame = old


func standard(x, y, z, w, h):
	# A vertical swallowtail over a gilded rod.
	var old = shift(Vector3(x, y, z))
	detail = METAL
	rod(Vector3(-w * 0.63, 0, 0), Vector3(w * 0.63, 0, 0), 0.022, GILT)
	for sign_x in [-1, 1]:
		oval(Vector3(sign_x * w * 0.63, 0, 0), Vector3.ONE * 0.033, GILT, 6, 4)
	detail = Vector2.ZERO
	block(0, -h * 0.78, 0, w, h * 0.78, 0.028, dye)
	tri(Vector3(-w / 2, -h * 0.78, 0.014), Vector3(0, -h, 0.038), Vector3(w / 2, -h * 0.78, 0.014), dye)
	for side in [-1, 1]:
		block(side * w * 0.43, -h * 0.78, 0.017, w * 0.055, h * 0.78, 0.01, GILT)
		beam(Vector3(side * w * 0.43, -h * 0.77, 0.023), Vector3(0, -h, 0.046), 0.016, GILT)
	# Lozenge charge with three points.
	var k = w * 0.21
	var mid = Vector3(0, -h * 0.43, 0.036)
	quad(mid - Vector3(k, 0, 0), mid - U * k * 1.5, mid + Vector3(k, 0, 0), mid + U * k * 1.5, IVORY)
	quad(
		mid - Vector3(k * 0.45, 0, 0.0) + FORWARD * .002,
		mid - U * k * .76 + FORWARD * .002,
		mid + Vector3(k * .45, 0, 0.002),
		mid + U * k * .76 + FORWARD * .002,
		velvet
	)
	frame = old


func lantern(pos, r = 0.055):
	detail = METAL
	taper(pos - U * r * 1.2, r * 1.15, r, 0.038, IRON, 6)
	taper(pos + U * r, r * 1.33, 0.018, r, IRON, 6)
	detail = LIGHT
	taper(pos - U * r, r, r, r * 2, FIRE, 6)
	detail = Vector2.ZERO


func aperture(x, y, z, w, h, lit = true):
	var old = shift(Vector3(x, y, z))
	detail = Vector2.ZERO
	block(0, 0, 0, w, h, .044, NIGHT)
	tri(Vector3(-w / 2, h, .024), Vector3(w / 2, h, .024), Vector3(0, h + w * .54, .024), NIGHT)
	if lit:
		detail = LIGHT
		block(0, h * .09, .026, w * .58, h * .81, .02, FIRE)
		detail = METAL
		block(0, h * .09, .039, .018, h * .81, .012, IRON)
		block(0, h * .52, .039, w * .7, .018, .012, IRON)
	detail = STONE
	block(0, -.045, 0, w + .09, .06, .12, IVORY)
	for sign_x in [-1, 1]:
		beam(Vector3(sign_x * w * .66, h, 0.023), Vector3(0, h + w * .68, .023), .043, LIMESTONE, .06)
	frame = old


func door_arch(x, y, z, width, spring, portcullis = false):
	var old = shift(Vector3(x, y, z))
	var r = width * 0.5
	detail = TIMBER
	var tone = NIGHT if portcullis else POST
	block(0, 0, 0, width, spring, .048, tone)
	for i in 13:
		var a = i * PI / 13
		var b = (i + 1) * PI / 13
		var m = Vector3(0, spring, .027)
		var v1 = Vector3(cos(a), sin(a), 0)
		var v2 = Vector3(cos(b), sin(b), 0)
		tri(m, m + v1 * r, m + v2 * r, tone)
		detail = STONE
		var thickness = 0.14 * width if i != 6 else 0.205 * width
		quad(
			m + v1 * r,
			m + v1 * (r + thickness),
			m + v2 * (r + thickness),
			m + v2 * r,
			IVORY if i % 2 == 0 else LIMESTONE
		)
		detail = TIMBER
	for i in range(-4, 5):
		var dx = i * width / 10
		var top = spring + sqrt(maxf(0, r * r - dx * dx))
		if portcullis:
			var base = spring * 0.66
			block(dx, base, .05, width * .038, top - base, .046, CEDAR)
			rod(Vector3(dx, base + .015, .05), Vector3(dx, base - .105, .05), .028, IRON, 5, 0.0)
		else:
			block(dx, 0, .032, width * .092, top - .014, .032, CEDAR.darkened(0.08 * (i % 3)))
	for side in [-1, 1]:
		detail = STONE
		for j in 5:
			block(
				side * r * 1.14,
				j * spring / 5,
				.02,
				width * .14,
				spring / 5 - .011,
				.14,
				LIMESTONE if j % 2 else IVORY
			)
		lantern(Vector3(side * r * 1.72, spring * .92, .1), .048)
	detail = METAL
	for j in 2:
		block(
			0,
			(.82 + j * .23 if portcullis else .16 + j * .62) * spring,
			.078,
			width,
			.034,
			.028,
			IRON if not portcullis else ASH
		)
	frame = old


func tent_roof(p, w, d, h, ridge, paint):
	var old = shift(p)
	var a = Vector3(-w / 2, 0, d / 2)
	var b = Vector3(w / 2, 0, d / 2)
	var c = Vector3(w / 2, 0, -d / 2)
	var e = Vector3(-w / 2, 0, -d / 2)
	var l = Vector3(-ridge * .5, h, 0)
	var r = Vector3(ridge * .5, h, 0)
	detail = ROOF
	quad(a, b, r, l, paint, .75)
	quad(c, e, l, r, paint, .75)
	tri(b, c, r, paint)
	tri(e, a, l, paint)
	detail = TIMBER
	block(0, -.075, 0, w, .077, d, POST)
	for pair in [[a, l], [b, r], [c, r], [e, l], [l, r]]:
		beam(pair[0], pair[1], .071, paint.lightened(.12))
	frame = old
