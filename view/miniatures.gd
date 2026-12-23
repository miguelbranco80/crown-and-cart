extends Node2D
# Hand-drawn pieces in local coordinates. The caller sets the canvas transform.
const INK = Color("262837")
const STONE = Color("ddd3b4")
const SHADE = Color("998f82")
const WOOD = Color("995632")
const LIGHT = Color("f3c673")
const WHITE = Color("fff2d0")
const GOLD = Color("f2b84b")
const STEEL = Color("afc7cc")
const BLUE = Color("2878ba")
const RED = Color("c84536")
const SHADOW = Color("21272962")
var cloth = BLUE
var clock = 0.0


func box(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func bar(x, y, w, h, c, border = INK):
	box(x - 1, y - 1, w + 2, h + 2, border)
	box(x, y, w, h, c)


func line(x, y, a, b, c, width = 1.0):
	draw_line(Vector2(x, y), Vector2(a, b), c, width, true)


func polygon(coords, c, edge = false):
	var pts = PackedVector2Array()
	for i in range(0, coords.size(), 2):
		pts.append(Vector2(coords[i], coords[i + 1]))
	draw_colored_polygon(pts, c)
	if edge:
		pts.append(pts[0])
		draw_polyline(pts, INK, 1.5, true)


func oval(x, y, rx, ry, c, edge = false):
	var pts = PackedVector2Array()
	for i in 18:
		pts.append(Vector2(x + rx * cos(i * TAU / 18), y + ry * sin(i * TAU / 18)))
	draw_colored_polygon(pts, c)
	if edge:
		pts.append(pts[0])
		draw_polyline(pts, INK, 1.5, true)


func flag(x, y, size = 1.0):
	line(x, y, x, y - 28 * size, INK, 2)
	var sway = sin(clock * 4 + x) * 2
	var t = y - 27 * size
	polygon(
		[
			x,
			t,
			x + 12 * size,
			t + 2,
			x + 26 * size,
			t + sway,
			x + 21 * size,
			t + 6,
			x + 26 * size,
			t + 11 + sway,
			x + 12 * size,
			t + 13,
			x,
			t + 11
		],
		cloth,
		true
	)
	line(x + 3, t + 2, x + 3, t + 10, WHITE, 1.6)
	line(x + 7, t + 3, x + 7, t + 10, WHITE, 1.6)
	oval(x, t - 2, 2, 2, GOLD, true)


func wall(x, y, w, h):
	bar(x, y, w, h, STONE)
	box(x + w * 0.68, y, w * 0.32, h, SHADE)
	box(x, y, w, 4, Color("766a65"))
	box(x, y + h - 5, w, 5, SHADE)
	for i in range(8, int(h) - 3, 9):
		line(x, y + i, x + w, y + i, Color("493f383b"))
		for j in range(4 + (i % 2) * 9, int(w), 18):
			line(x + j, y + i - 6, x + j, y + i, Color("493f383b"))
	bar(x - 2, y - 4, w + 4, 6, SHADE)
	box(x - 2, y - 4, w + 4, 2, WHITE)
	for i in range(0, int(w) - 3, 10):
		bar(x + i - 1, y - 10, 6, 8, STONE)
		box(x + i - 1, y - 10, 6, 2, WHITE)
		box(x + i + 3, y - 8, 2, 6, SHADE)


func slit(x, y):
	bar(x - 2, y, 4, 12, INK, SHADE)
	box(x - 1, y + 6, 2, 5, LIGHT)


func turret(x, y, w, h, roof):
	wall(x - w / 2.0, y - h, w, h)
	slit(x, y - h + 11)
	if h > 52:
		slit(x, y - h + 35)
	if roof:
		var t = y - h - 6
		polygon([x - w * 0.66, t, x, t - w * 1.2, x + w * 0.66, t], cloth, true)
		polygon([x - 2, t, x, t - w * 1.2, x + w * 0.66, t], cloth.darkened(0.38))
		for i in 3:
			line(
				x - w * (0.52 - i * 0.12), t - 5 - i * 7, x + w * (0.52 - i * 0.12), t - 5 - i * 7, INK, 1.3
			)
		oval(x, t - w * 1.2, 2, 3, GOLD, true)


func gate(x, y, r):
	oval(x, y - r * 1.45, r + 4, r + 4, SHADE, true)
	box(x - r - 4, y - r * 1.45, 2 * r + 8, r * 1.45, SHADE)
	oval(x, y - r * 1.45, r, r, INK)
	box(x - r, y - r * 1.45, 2 * r, r * 1.45, INK)
	for i in range(-int(r) + 2, int(r), 4):
		line(x + i, y - r * 1.7, x + i, y - r, WOOD, 2)
	line(x - r, y - r * 1.35, x + r, y - r * 1.35, LIGHT, 2)


func castle():
	oval(4, 8, 111, 70, SHADOW)
	wall(-75, -43, 150, 45)
	for x in [-75, 75]:
		turret(x, 0, 32, 84, true)
	wall(-41, -100, 82, 116)
	for x in [-25, -10, 10, 25]:
		slit(x, -85)
		slit(x, -65)
	turret(0, -91, 34, 35, true)
	flag(0, -172, 1.45)
	for x in [-39, 39]:
		turret(x, -30, 26, 90, true)
		flag(x, -157, 0.75)
	wall(-80, 10, 160, 48)
	for x in [-81, 81]:
		turret(x, 62, 36, 74, false)
		flag(x, -21)
	wall(-26, -12, 52, 74)
	gate(0, 62, 17)
	for x in [-48, 48]:
		polygon([x - 9, 13, x + 9, 13, x + 9, 39, x, 47, x - 9, 39], cloth, true)
		line(x, 16, x, 38, WHITE, 3)
		line(x - 6, 25, x + 6, 25, WHITE, 3)
	polygon([-17, 63, 17, 63, 23, 73, -23, 73], WOOD, true)
	for i in 3:
		line(-17 - i * 2, 64 + i * 3, 17 + i * 2, 64 + i * 3, LIGHT)


func wheel(x, y, r):
	oval(x, y, r, r, INK)
	oval(x, y, r - 1, r - 1, WOOD)
	for i in 4:
		var dx = cos(i * PI / 4) * (r - 1)
		var dy = sin(i * PI / 4) * (r - 1)
		line(x - dx, y - dy, x + dx, y + dy, LIGHT, 1.3)
	oval(x, y, 2, 2, INK)


func house(kind):
	if kind == "Castle":
		castle()
		return
	if kind == "Tower":
		oval(3, 6, 29, 14, SHADOW)
		turret(0, 12, 35, 62, true)
		flag(0, -96, 0.8)
		return
	oval(3, 8, 70, 39, SHADOW)
	if kind == "Farm":
		for i in 9:
			bar(-60 + i * 13, 18, 11, 23, Color("b87730"), WOOD)
			for j in 4:
				line(-58 + i * 13 + j * 2, 37, -55 + i * 13 + j * 2, 21, GOLD, 2)
	bar(-46, -28, 92, 53, STONE)
	box(20, -28, 26, 53, SHADE)
	for x in [-46, -21, 19, 44]:
		bar(x, -29, 4, 54, WOOD)
	bar(-47, 19, 96, 5, WOOD)
	for x in [-34, 33]:
		bar(x - 7, -12, 14, 16, INK, WOOD)
		for j in [0, 6]:
			box(x - 5 + j, -10, 4, 11, LIGHT)
	gate(0, 24, 13)
	if kind == "Works":
		bar(23, -86, 16, 54, SHADE)
		bar(20, -90, 22, 7, STONE)
		for i in 4:
			oval(32 + i * 3 + sin(clock * 2 + i) * 3, -98 - i * 8, 6 + i, 6 + i, Color("eae8d883"))
	var roof = Color("ce6336") if kind != "Farm" else GOLD
	polygon([-57, -25, -34, -65, 34, -65, 57, -25], roof, true)
	for i in 5:
		line(-36 - i * 4, -60 + i * 7, 36 + i * 4, -60 + i * 7, roof.darkened(0.24), 2)
	polygon([-29, -25, 0, -58, 29, -25], INK, true)
	polygon([-24, -25, 0, -53, 24, -25], cloth, true)
	line(-54, -24, 54, -24, WOOD, 4)
	flag(-26, -65)
	match kind:
		"Hall":
			line(-9, -46, 9, -24, WHITE, 3)
			line(9, -46, -9, -24, WHITE, 3)
			for x in [-49, 49]:
				line(x, 29, x, -14, INK, 3)
				polygon([x - 8, 1, x + 8, 1, x + 7, 13, x, 19, x - 7, 13], cloth, true)
		"Farm":
			oval(0, -36, 5, 5, GOLD, true)
			for i in 4:
				var dir = Vector2.from_angle(clock * 0.65 + i * PI / 2)
				var end = Vector2(0, -36) + dir * 42
				draw_line(Vector2(0, -36), end, INK, 3, true)
				draw_line(end - dir * 26, end, WHITE, 7, true)
		"Stable":
			draw_arc(Vector2(0, -36), 7, -0.6, PI + 0.6, 14, GOLD, 4, true)
			for x in [-56, 26]:
				bar(x, 12, 31, 4, WOOD)
				for j in 3:
					bar(x + j * 14, 8, 4, 20, LIGHT)
		"Works":
			wheel(35, 19, 15)
			wheel(-36, 21, 11)
		"Depot":
			for x in [-48, 24, 39]:
				bar(x, 9, 19, 18, WOOD)
				line(x, 9, x + 18, 26, LIGHT, 2)
				line(x + 18, 9, x, 26, LIGHT, 2)


func horse(x, y, walk):
	var stride = sin(clock * 15) * 5 if walk else 0
	for j in [-1, 1]:
		for i in [-1, 1]:
			var hoof = x + j * 9 + i * (3 + stride * j)
			line(x + j * 8, y, hoof, y + 13, INK, 4)
			line(x + j * 8, y, hoof, y + 10, WOOD, 2)
	polygon([x - 9, y - 5, x - 17, y - 7, x - 23, y + 6, x - 16, y + 3, x - 10, y], INK)
	oval(x, y - 2, 14, 8, WOOD, true)
	polygon(
		[
			x + 6,
			y - 5,
			x + 10,
			y - 17,
			x + 9,
			y - 22,
			x + 15,
			y - 18,
			x + 23,
			y - 9,
			x + 20,
			y - 5,
			x + 14,
			y - 7,
			x + 12,
			y + 1
		],
		WOOD,
		true
	)
	line(x + 6, y - 7, x + 10, y - 18, INK, 3)
	oval(x + 15, y - 14, 1.6, 1.6, INK)
	line(x + 17, y - 8, x + 21, y - 11, LIGHT, 2)
	polygon([x - 10, y - 8, x + 5, y - 8, x + 6, y + 2, x - 4, y + 6, x - 10, y + 2], cloth, true)
	line(x - 8, y, x - 4, y + 3, WHITE, 2)


func soldier(kind, y, walk, attack):
	var stride = sin(clock * 12) * 3 if walk else 0
	if kind != "Rider":
		for i in [-1, 1]:
			line(i * 3, y - 11, i * (4 + stride), y, INK, 5)
	bar(-6, y - 22, 13, 15, cloth)
	box(-6, y - 10, 13, 2, LIGHT)
	oval(0, y - 25, 7, 7, INK)
	box(0, y - 27, 6, 5, Color("de945d"))
	if kind != "Bow":
		oval(0, y - 28, 7, 5, STEEL, true)
		line(-7, y - 26, 8, y - 26, INK, 2)
		line(3, y - 26, 3, y - 21, STEEL, 2)
		polygon([-2, y - 33, 0, y - 37, -8, y - 36, -12, y - 31], cloth, true)
		line(6, y - 12, 11 + attack * 12, y - 41 + attack * 26, INK, 3)
		var x = 11 + attack * 12
		var tip = y - 41 + attack * 26
		polygon([x - 3, tip + 3, x + 1, tip - 7, x + 4, tip + 4], STEEL, true)
		polygon([-11, y - 20, 2, y - 20, 2, y - 9, -4, y - 4, -11, y - 9], cloth, true)
		line(-5, y - 18, -5, y - 9, WHITE, 2)
		line(-9, y - 14, 0, y - 14, WHITE, 2)
	else:
		polygon([-9, y - 22, -5, y - 34, 4, y - 33, 8, y - 28, -1, y - 27, -3, y - 21], cloth, true)
		draw_arc(Vector2(2, y - 16), 12, -1.2, 1.2, 12, INK, 4, true)
		draw_arc(Vector2(2, y - 16), 12, -1.2, 1.2, 12, LIGHT, 2, true)
		line(6, y - 27, 6 - attack * 6, y - 16, WHITE)
		line(6, y - 5, 6 - attack * 6, y - 16, WHITE)
		line(2, y - 16, 18, y - 16, INK, 2)


func troop(kind, walk = false, attack = 0.0, cargo = false):
	match kind:
		"Rider":
			horse(0, -5, walk)
			soldier(kind, -6, walk, attack)
		"Cart":
			horse(13, -5, walk)
			line(-19, -6, 16, -6, INK, 3)
			bar(-32, -15, 26, 12, WOOD)
			if cargo:
				for i in 4:
					oval(-28 + i * 6, -15 - i % 2 * 3, 4, 4, GOLD, true)
			else:
				oval(-19, -16, 13, 11, WHITE, true)
				oval(-11, -15, 6, 9, SHADE, true)
				line(-26, -25, -26, -13, cloth, 3)
			bar(-32, -13, 28, 7, cloth)
			for x in [-27, -10]:
				wheel(x, 0, 7)
		"Ram":
			for x in [-16, 15]:
				bar(x, -23, 4, 26, WOOD)
				wheel(x, 2, 7)
			bar(-21 + attack * 6, -14, 47, 8, WOOD)
			bar(21 + attack * 6, -15, 7, 10, STEEL)
			polygon([-26, -20, -15, -33, 13, -33, 23, -20], cloth, true)
			for i in 4:
				line(-16 + i * 9, -31, -21 + i * 10, -21, INK, 2)
		_:
			soldier(kind, 5, walk, attack)
