extends Node2D
## Shared drawing kit for the skirmish menu, command panel and field guide.
const TYPE = preload("res://fonts/Cinzel.ttf")
const ATLAS = preload("res://art/portraits.png")
const ICONS = [
	"Castle",
	"Hall",
	"Farm",
	"Tower",
	"Stable",
	"Works",
	"Depot",
	"Cart",
	"Pike",
	"Bow",
	"Rider",
	"Ram",
	"Onager"
]
const MAPS = [
	preload("res://art/map0.png"),
	preload("res://art/map1.png"),
	preload("res://art/map2.png"),
	preload("res://art/map3.png"),
	preload("res://art/map4.png"),
	preload("res://art/map5.png")
]
const INK = Color("0b1018")
const NAVY = Color("101a26")
const PANEL = Color("1b2936")
const TEAL = Color("2e4356")
const WHITE = Color("fff3d7")
const FAINT = Color("c4c7c6")
const TRIM = Color("927041")
const GOLD = Color("e9bd70")
const LIGHT = Color("ffe6a0")
const MINT = Color("94e0c5")
const RED = Color("ff7d61")
const BLUE = Color("6dc7ff")
const OXIDE = Color("4b3924")
var ui
var buttons = []
var mouse = Vector2.ZERO
var clock = 0.
var roman = FontVariation.new()
var panel_skin
var metal
var selected_skin
var plain_skin
var texture


func _ready():
	roman.base_font = TYPE
	roman.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): 710}
	var noise = FastNoiseLite.new()
	noise.seed = 1728
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = .37
	noise.fractal_octaves = 5
	var img = noise.get_seamless_image(192, 192)
	texture = ImageTexture.create_from_image(img)
	panel_skin = gradient("223448", "111c29", "0b1421")
	metal = gradient("ffdb8e", "e9b45b", "b37a32")
	selected_skin = gradient("3f6c8a", "234a6b", "142e4a")
	plain_skin = gradient("2a3b4b", "1c2b3c", "111c29")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func gradient(top, mid, bottom):
	var data = Gradient.new()
	data.offsets = PackedFloat32Array([0., .41, 1.])
	data.colors = PackedColorArray([Color(top), Color(mid), Color(bottom)])
	var tex = GradientTexture2D.new()
	tex.gradient = data
	tex.width = 4
	tex.height = 128
	tex.fill_to = Vector2(0, 1)
	return tex


func tint(rect, skin, c = Color.WHITE):
	draw_texture_rect(skin, rect, false, c)


func box(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func border(x, y, w, h, c):
	draw_rect(Rect2(x + .5, y + .5, w - 1, h - 1), c, false, 1.)


func bar(x, y, w, h, c, edge = null):
	box(x, y, w, h, c)
	if edge != null:
		border(x, y, w, h, edge)


func segment(a, b, c, w = 1.):
	draw_line(a, b, c, w, true)


func rhombus(x, y, r, c):
	var p = PackedVector2Array([Vector2(x - r, y), Vector2(x, y - r), Vector2(x + r, y), Vector2(x, y + r)])
	draw_colored_polygon(p, c)


func rule(x, y, w, center = false):
	box(x, y, w, 1, OXIDE)
	box(x, y + 1, w, 1, Color("f7c47c4c"))
	if center:
		var mid = x + w * .5
		rhombus(mid, y, 6, Color("32281c"))
		rhombus(mid, y, 4, GOLD)
		rhombus(mid, y, 2, NAVY)
		for i in [-1, 1]:
			rhombus(mid + i * 12, y, 2., TRIM)


func corners(x, y, w, h, r = 14.):
	for i in [0, 1]:
		for j in [0, 1]:
			var p = Vector2(x + w * i, y + h * j)
			var a = Vector2(1. - i * 2., 0)
			var b = Vector2(0, 1. - j * 2.)
			segment(p, p + a * r, GOLD, 1.4)
			segment(p, p + b * r, GOLD, 1.4)
			segment(p + a * r * .7, p + b * r * .7, TRIM, 1.)
			rhombus(p.x, p.y, 2.5, LIGHT)


func panel(x, y, w, h):
	box(x + 5, y + 6, w, h, Color("080a12a1"))
	var rect = Rect2(x, y, w, h)
	tint(rect, panel_skin)
	draw_texture_rect(texture, rect, true, Color(.47, .55, .67, .073))
	border(x, y, w, h, TRIM)
	border(x + 3, y + 3, w - 6, h - 6, Color("685639"))
	corners(x + 3, y + 3, w - 7, h - 7, 21)


func label(x, y, value, size = 16, c = WHITE, title = false, width = -1):
	var font = roman if title else ThemeDB.fallback_font
	var alignment = HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, Vector2(x, y), str(value), alignment, width, size, c)


func emblem(x, y, s):
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * s)
	var points = PackedVector2Array(
		[
			Vector2(-20, -15),
			Vector2(0, -10),
			Vector2(20, -15),
			Vector2(19, 5),
			Vector2(15, 14),
			Vector2(0, 25),
			Vector2(-15, 14),
			Vector2(-19, 5)
		]
	)
	draw_colored_polygon(points, GOLD)
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * s * .91)
	draw_colored_polygon(points, Color("204b7b"))
	draw_colored_polygon(
		PackedVector2Array([points[1], points[2], points[3], points[4], points[5]]), Color("143154")
	)
	for i in [-1, 1]:
		segment(Vector2(15 * i, -7), Vector2(14 * i, 6), TRIM)
	segment(Vector2(-13, -4), Vector2(0, 5), GOLD, 2.9)
	segment(Vector2(13, -4), Vector2(0, 5), GOLD, 2.9)
	rhombus(0, 7, 7, LIGHT)
	rhombus(0, 7, 3, NAVY)
	draw_colored_polygon(
		PackedVector2Array(
			[
				Vector2(-16, -24),
				Vector2(-8, -17),
				Vector2(0, -27),
				Vector2(8, -17),
				Vector2(16, -24),
				Vector2(12, -11),
				Vector2(0, -8),
				Vector2(-12, -11)
			]
		),
		GOLD
	)
	for point in [Vector2(-16, -24), Vector2(0, -27), Vector2(16, -24)]:
		draw_circle(point, 1.91, LIGHT)
	draw_set_transform(Vector2.ZERO)


func gold_coin(x, y, r):
	draw_circle(Vector2(x, y + 1), r + 1, Color("492a11"), true, -1, true)
	draw_circle(Vector2(x, y), r, LIGHT, true, -1, true)
	draw_circle(Vector2(x, y), r * .766, Color("a6601e"), true, -1, true)
	draw_circle(Vector2(x + .2, y + .88), r * .671, Color("db9535"), true, -1, true)
	rhombus(x, y, r * .48, LIGHT)


func portrait(kind, rect, col = Color.WHITE):
	var i = ICONS.find(kind)
	if i < 0:
		return
	var src = Rect2((i % 4) * 192, floori(i / 4.) * 192, 192, 192)
	draw_texture_rect_region(ATLAS, rect, src, col)


func plate(rect, selected = false, primary = false, hot = false):
	var x = rect.position.x
	var y = rect.position.y
	var w = rect.size.x
	var h = rect.size.y
	box(x - 1, y - 1, w + 2, h + 3, Color("050911"))
	tint(rect, metal if primary else selected_skin if selected else plain_skin)
	draw_texture_rect(texture, rect, true, Color(1., .82, .62, .093 if primary else .042))
	if hot:
		box(x, y, w, h, Color("fff4c422"))
	border(x, y, w, h, LIGHT if primary or hot else GOLD if selected else Color("806642"))
	box(x + 1, y + 1, w - 2, 1, Color("fff6bc8f") if primary else Color("f6e2b943"))
	box(x + 1, y + h - 2, w - 2, 1, Color("0000006e"))
	if primary:
		border(x + 4, y + 4, w - 8, h - 8, Color("8b531c"))
		for i in [x + 13, x + w - 13]:
			rhombus(i, y + h * .5, 3.4, Color("71431a"))
	elif selected:
		box(x + 5, y + h - 3, w - 10, 2, GOLD)
		rhombus(x + w / 2., y + h - 2, 4., GOLD)


func button(x, y, w, h, value, action, selected = false, primary = false):
	var rect = Rect2(x, y, w, h)
	var hot = rect.has_point(mouse)
	plate(rect, selected, primary, hot)
	var size = 20 if primary else 15 if h >= 36 else 14
	label(
		x,
		y + h * .5 + size * .35,
		value,
		size,
		Color("301e11") if primary else LIGHT if hot or selected else WHITE,
		primary,
		w
	)
	buttons.append([rect, action])
