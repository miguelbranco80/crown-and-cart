extends "res://art/masonry.gd"

# Keep the castle batched during play. Store only the ranges needed to
# separate walls, towers and roofs for the last shot of a skirmish.
var cuts = []


func cut(at, when, tilt):
	cuts.append([vertices.size(), indices.size(), at, when, tilt])


func tower(pos: Vector3, r, h, cap = true):
	var old = shift(pos)
	var sides = 16
	detail = STONE
	taper(Vector3(0, -.26, 0), r * 1.21, r * 1.12, .54, BLOCK, sides, .6)
	taper(U * .24, r * 1.17, r, .25, LIMESTONE, sides)
	taper(U * .41, r, r, h - .41, LIMESTONE, sides, .69)
	for y in [.46, h - .3, h - .13]:
		taper(U * y, r * 1.04, r * 1.055, .078, IVORY, sides)
	for j in 8:
		var prev = shift(Vector3.ZERO, j * PI / 4)
		block(0, h - .31, r, .105, .195, .106, BLOCK)
		if j % 2 == 0 or r > .5:
			aperture(0, h - .86, r - .008, r * .26, .32, j % 3 != 1)
		if h > 2.4 and j % 2 == 0:
			aperture(0, h - 1.63, r - .008, r * .24, .27, false)
		frame = prev
	detail = STONE
	taper(U * (h - .16), r * 1.09, r * 1.19, .14, BLOCK, sides)
	taper(U * (h - .02), r * 1.19, r * 1.18, .11, IVORY, sides)
	taper(U * (h + .09), r * 1.08, r * 1.08, .04, SLATE, sides)
	for j in 12:
		var prev = shift(Vector3.ZERO, j * TAU / 12)
		block(0, h + .09, r * 1.04, r * .32, .185, r * .27, LIMESTONE)
		block(0, h + .27, r * 1.04, r * .35, .04, r * .29, IVORY)
		frame = prev
	if cap:
		detail = ROOF
		var roof_h = r * 2.32
		taper(U * (h + .11), r * .99, r * .81, .23, roof, sides)
		taper(U * (h + .33), r * .865, .022, roof_h - .23, roof, sides, .80)
		for j in range(1, 4):
			var f = j * .21
			taper(
				U * (h + .33 + (roof_h - .23) * f),
				r * .9 * (1. - f) + .015,
				r * .86 * (1. - f),
				.034,
				roof.lightened(.12),
				sides
			)
		detail = METAL
		taper(U * (h + roof_h - .02), r * .14, .008, .32, GILT, 8)
		oval(U * (h + roof_h + .2), Vector3.ONE * .05, GILT, 6, 4)
	frame = old


func rampart(w, h):
	detail = STONE
	block(0, -.32, 0, w, h + .32, .36, LIMESTONE, .58)
	block(0, -.16, 0, w, .44, .5, BLOCK)
	block(0, .25, 0, w, .087, .48, IVORY)
	block(0, h - .23, 0, w, .08, .42, BLOCK)
	block(0, h - .08, 0, w, .11, .47, IVORY)
	var count = ceili(w / .34)
	for i in count:
		var x = (i + .5) * w / count - w / 2
		block(x, h, 0, .192, .213, .345, LIMESTONE)
		block(x, h + .21, 0, .206, .04, .39, IVORY)
		if i % 3 == 1:
			block(x, .02, .225, .156, h - .18, .165, BLOCK)
			block(x, h - .22, .225, .213, .075, .173, IVORY)
		else:
			block(x, h - .49, .185, .045, .163, .022, NIGHT)


# At the receiving doors, each oak leaf hinges around its own strap.
func leaf():
	detail = TIMBER
	for i in 5:
		var c = CEDAR.darkened(.1 * (i % 3))
		block(.041 + i * .078, 0, 0, .076, .582, .043, c)
	detail = METAL
	for y in [.092, .426]:
		block(.192, y, .028, .376, .045, .029, IRON)
		for x in [.057, .153, .329]:
			oval(Vector3(x, y + .023, .046), Vector3.ONE * .011, GILT, 6, 4)
	block(.014, .067, .034, .028, .451, .02, IRON)
	block(.332, .236, .033, .064, .079, .026, IRON)
	rod(Vector3(.332, .267, .041), Vector3(.332, .267, .074), .018, GILT, 6)
	for i in 9:
		var a = i * TAU / 9.
		var b = (i + 1) * TAU / 9.
		var center = Vector3(.332, .236, .075)
		rod(
			center + Vector3(sin(a), cos(a), 0) * .032,
			center + Vector3(sin(b), cos(b), 0) * .032,
			.008,
			GILT,
			4
		)


func postern():
	detail = STONE
	block(0, .012, .268, 1.19, 1.154, .246, BLOCK)
	block(0, 1.09, .28, 1.23, .106, .35, LIMESTONE)
	door_arch(0, .074, .391, .81, .653, true)
	tent_roof(Vector3(0, 1.19, .293), 1.43, .717, .364, .83, roof)
	detail = TIMBER
	for i in 7:
		block(0, .079 - i * .016, .436 + i * .086, 1.13, .051, .085, CEDAR.darkened((i % 3) * .119))
	for sign_x in [-1, 1]:
		beam(Vector3(sign_x * .57, .146, .39), Vector3(sign_x * .57, .039, 1.), .065, POST)
		lantern(Vector3(sign_x * .516, 1.058, .539), .068)


func castle(side):
	heraldry(side)
	cut(Vector3.ZERO, 10., 0.)
	detail = STONE
	block(0, -.39, 0, 4.79, .46, 4.73, BLOCK, .54)
	block(0, .054, 0, 4.57, .07, 4.53, Color("b4a182"))
	# Four perimeter walls with a recessed gatehouse.
	for i in range(1, 4):
		cut(ray(i, 4) * 1.82, .081 + i * .176, .73)
		var prev = shift(Vector3.ZERO, i * PI / 2)
		shift(Vector3(0, 0, 1.82))
		rampart(3.7, 1.05)
		if (i == 1 and side == 0) or (i in [2, 3] and side == 1):
			postern()
		elif i != 2:
			standard(0, .99, .31, .36, .73)
		frame = prev
	for sign_x in [-1, 1]:
		cut(Vector3(1.33 * sign_x, 0, 1.82), .16 + .1 * sign_x, .45)
		var prev = shift(Vector3(1.33 * sign_x, 0, 1.82))
		rampart(1.18, 1.05)
		frame = prev
		cut(Vector3(sign_x * 1.82, 0, 1.82), .25 + .14 * sign_x, .86)
		tower(Vector3(sign_x * 1.82, 0, 1.82), .455, 1.56, false)
		cut(Vector3(sign_x * 1.82, 0, -1.82), .77 + .14 * sign_x, .95)
		tower(Vector3(sign_x * 1.82, 0, -1.82), .479, 1.91)
		if sign_x < 0:
			flags(sign_x * 1.82, 3.18, -1.82, .63)
	# Great hall and central stone donjon.
	cut(Vector3(0, 0, -.14), .38, .06)
	detail = STONE
	block(0, .08, -.14, 2.54, 1.71, 1.93, LIMESTONE, .67)
	block(0, 1.54, -.14, 2.65, .116, 2.04, IVORY)
	block(0, 1.73, -.14, 2.72, .132, 2.09, SLATE)
	# Slender windows under the eaves of the two flanking walls. The rear
	# windows and their banner break up the silhouette from the north.
	for i in [-1, 1]:
		var before = shift(Vector3(0, 0, -.14), i * PI * .5)
		for x in [-.54, -.18, .18, .54]:
			aperture(x, 1.18, 1.272, .145, .287, absf(x) > .36)
		frame = before
	var old = shift(Vector3(0, 0, -.14), PI)
	for x in [-.91, -.65, .65, .91]:
		aperture(x, 1.18, .97, .148, .29)
	standard(0, 1.51, 1.04, .46, .92)
	frame = old
	cut(Vector3(0, 1.87, -.14), .52, .327)
	tent_roof(Vector3(0, 1.87, -.14), 2.92, 2.31, .93, 1.53, roof)
	detail = STONE
	cut(Vector3(-.06, 1.93, -.5), .6, .15)
	block(-.06, 1.93, -.5, 1.49, 1.17, 1.34, LIMESTONE)
	block(-.06, 2.94, -.5, 1.62, .13, 1.48, IVORY)
	for x in [-.54, -.28, .16, .42]:
		aperture(x, 2.51, .178, .126, .27, true)
	for x in [-.72, .61]:
		detail = STONE
		block(x, 2.4, .161, .164, .6, .162, IVORY)
		tower(Vector3(x, 2.49, -.96), .209, .84)
	old = shift(Vector3(-.06, 0, -.5), PI)
	for x in [-.398, -.186, .186, .398]:
		aperture(x, 2.45, .675, .114, .32, absf(x) < .26)
	frame = old
	for i in [-1, 1]:
		old = shift(Vector3(-.06, 0, -.5), i * PI * .5)
		for x in [-.226, .052, .33]:
			aperture(x, 2.51, .751, .123, .269, x < .12)
		frame = old
	cut(Vector3(-.06, 3.14, -.5), .673, .628)
	tent_roof(Vector3(-.06, 3.14, -.5), 1.88, 1.64, .98, .84, roof)
	flags(.08, 4.11, -.5, 1.01)
	for i in [-1, 1]:
		cut(Vector3(1.1 * i, 0, .56), .441 + .153 * i, .617)
		tower(Vector3(1.1 * i, 0, .56), .37, 2.34)
		standard(1.1 * i, 1.97, .956, .315, .76)
		for x in [.33, .57]:
			aperture(i * x, 1.23, .835, .122, .264)
	cut(Vector3(0, 0, .845), .24, .527)
	door_arch(0, .1, .845, .52, .57)
	# Front portal and twin gate towers.
	cut(Vector3(0, 0, 1.84), .02, .42)
	detail = STONE
	block(0, .062, 1.84, 1.62, 1.46, .73, BLOCK)
	block(0, 1.31, 1.88, 1.65, .23, .79, LIMESTONE)
	door_arch(0, .074, 2.227, .81, .653, true)
	tent_roof(Vector3(0, 1.54, 1.87), 1.53, .99, .56, .72, roof)
	for i in [-1, 1]:
		cut(Vector3(i * .763, 0, 1.98), .125 + i * .059, .87)
		tower(Vector3(i * .763, 0, 1.98), .259, 1.63)
		standard(i * .763, 1.38, 2.26, .24, .571)
		cut(Vector3(1.82 * i, 0, 1.82), .25 + .14 * i, .86)
		flags(1.82 * i, 1.79, 1.82, .53)
		cut(Vector3(0, 0, 1.84), .02, .42)
		detail = METAL
		rod(Vector3(.51 * i, .62, 2.23), Vector3(.51 * i, .79, 2.39), .026, IRON)
		taper(Vector3(.51 * i, .77, 2.39), .043, .092, .126, IRON, 8)
		taper(Vector3(.51 * i, .873, 2.39), .094, .094, .021, GILT, 8)
	cut(Vector3(0, 0, 2.52), 10., 0.)
	detail = TIMBER
	for i in 9:
		block(0, .089 - i * .012, 2.24 + i * .071, 1.02, .047, .066, CEDAR.darkened((i % 3) * .065))
	for i in [-1, 1]:
		beam(Vector3(.51 * i, .177, 2.24), Vector3(.51 * i, .052, 2.89), .062, POST)
		for j in 3:
			rod(
				Vector3(i * .5, .145 - j * .035, 2.31 + j * .22),
				Vector3(i * .5, .26 - j * .035, 2.31 + j * .22),
				.025,
				IRON
			)


func watch(side):
	heraldry(side)
	tower(Vector3.ZERO, .43, 1.79)
	flags(0, 2.94, 0, .56)
	door_arch(0, 0, .43, .34, .44)
	standard(.034, 1.6, .47, .27, .56)
