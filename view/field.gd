extends "res://view/miniatures.gd"
const Ground = preload("res://view/ground.gd")
const TILE = Ground.TILE
const DATA = preload("res://engine/rules.gd").DATA
const HEIGHTS = {
	"Castle": 219,
	"Tower": 99,
	"Hall": 90,
	"Farm": 90,
	"Depot": 90,
	"Stable": 90,
	"Works": 102,
	"Rider": 54,
	"Pike": 47,
	"Bow": 35,
	"Ram": 38,
	"Cart": 32
}
var ui
var game
var effects = []
var fog: ImageTexture
var visible_cells := {}
var explored := {}
var previous := {}
var blend = 0.0


func sight():
	visible_cells.clear()
	var mask = Image.create(60, 40, false, Image.FORMAT_RGBA8)
	mask.fill(Color("0d182ddd"))
	for p in explored:
		mask.set_pixelv(p, Color("0d182d7c"))
	for u in game.actors.values():
		if u.side != 0:
			continue
		var r = 11 if u.kind == "Castle" else 9 if u.kind in ["Rider", "Tower"] else 7
		var center = Vector2i(u.pos.round())
		for y in range(maxi(0, center.y - r), mini(40, center.y + r + 1)):
			for x in range(maxi(0, center.x - r), mini(60, center.x + r + 1)):
				var p = Vector2i(x, y)
				if center.distance_squared_to(p) <= r * r:
					explored[p] = true
					visible_cells[p] = true
					mask.set_pixelv(p, Color.TRANSPARENT)
	if fog:
		fog.update(mask)
	else:
		fog = ImageTexture.create_from_image(mask)


func known(u):
	return u.side == 0 or u.kind == "Castle" or visible_cells.has(Vector2i(u.pos.round()))


func screen_pos(u):
	return previous.get(u.id, u.pos).lerp(u.pos, blend) * TILE


func pick(pos):
	var best = INF
	var result = null
	for u in game.actors.values():
		if not known(u):
			continue
		var local = pos - screen_pos(u)
		var r = DATA[u.kind].get("radius", -1)
		var size = Vector2(20, 24)
		if r >= 0:
			size = TILE * (r + 0.5)
		elif u.kind in ["Rider", "Cart", "Ram"]:
			size.x = 29
		if absf(local.x) <= size.x and local.y <= size.y * 0.75 and local.y >= -HEIGHTS[u.kind]:
			var score = local.length() + 50 * (r + 1)
			if score < best:
				best = score
				result = u
	return result


func add_effect(kind, p, q = Vector2.ZERO):
	effects.append({kind = kind, p = p, q = q, age = 0.0})


func animate(delta):
	clock += delta
	for fx in effects:
		fx.age += delta
		if fx.age > 0.72:
			effects.erase(fx)


func mine(p):
	draw_set_transform(Vector2(p) * TILE)
	oval(3, 5, 41, 16, SHADOW)
	polygon([-36, 7, -30, -12, -18, -16, -13, -28, 7, -32, 17, -18, 27, -14, 34, 7], Color("69605b"), true)
	polygon([-32, 1, -26, -11, -14, -14, -11, -26, 5, -30, -7, -17, -12, -1], SHADE)
	gate(0, 9, 11)
	bar(-17, -20, 34, 5, WOOD)
	for x in [-15, 11]:
		bar(x, -15, 4, 24, LIGHT)
	if game.land.mines[p] > 0:
		for i in 7:
			oval(13 + i * 3, 9 - i % 3 * 4, 5, 4, GOLD, true)
		var y = -44 + sin(clock * 3) * 3
		polygon([0, y - 9, 8, y, 0, y + 9, -8, y], GOLD, true)
		polygon([0, y - 7, 0, y + 5, -6, y], WHITE)


func piece(u):
	var p = screen_pos(u)
	var d = DATA[u.kind]
	var selected = ui.selected.has(u.id)
	cloth = BLUE if u.side == 0 else RED
	draw_set_transform(p)
	var radius = d.get("radius", -1)
	if selected or ui.hover == u.id:
		var col = Color("a9ffda") if u.side == 0 else Color("ff9273")
		if radius >= 0:
			draw_rect(Rect2(-TILE * (radius + 0.5), TILE * (radius * 2 + 1)), col, false, 2)
		else:
			oval(0, 4, 21, 10, INK)
			oval(0, 4, 20, 9, col)
			oval(0, 4, 17, 7, Color("526a49"))
	if radius >= 0:
		if u.left > 0:
			oval(0, 8, 48, 25, SHADOW)
			for i in [-1, 1]:
				line(-34, i * 18, 34, -i * 18, WOOD, 6)
				bar(i * 36, -41, 5, 66, WOOD)
			flag(0, -21)
		else:
			house(u.kind)
		if selected and d.has("damage") and u.left == 0:
			draw_set_transform(p, 0, Vector2(1, TILE.y / TILE.x))
			draw_arc(Vector2.ZERO, d.reach * TILE.x, 0, TAU, 96, Color("fff9ce70"), 1.6, true)
		if selected and u.rally != null:
			draw_set_transform(Vector2(u.rally) * TILE)
			flag(0, 0)
	elif radius < 0:
		var attack = clampf(1 - (d.get("delay", 1) - u.cool) * 3, 0, 1)
		oval(0, 4, 25 if u.kind in ["Ram", "Cart", "Rider"] else 14, 7, SHADOW)
		draw_set_transform(p, 0, Vector2(u.face, 1))
		troop(u.kind, u.walking, attack, u.cargo > 0)
	draw_set_transform(p)
	if u.repairing:
		box(-4, -42, 8, 24, Color("76fcad"))
		box(-12, -34, 24, 8, Color("76fcad"))
	if u.hit > 0:
		line(-9, -19, 9, -5, WHITE, 3)
		line(-4, -4, 4, -23, GOLD, 2)
	if radius >= 0 and u.hp < d.hp * 0.45 and u.left == 0:
		for i in 4:
			var x = i * 10 - 16
			polygon(
				[x - 6, -10, x + sin(clock * 11 + i) * 6, -44 + 8 * sin(clock * 13 + i), x + 9, -10], RED
			)
			oval(x, -14, 4, 12, GOLD)
	if selected or ui.hover == u.id or u.hp < d.hp or u.left > 0 or u.kind == "Castle":
		var y = -HEIGHTS[u.kind] - 7 if u.left == 0 else -60
		var w = 74 if radius >= 0 else 36
		bar(-w / 2.0, y, w, 5, INK)
		box(-w / 2.0, y, w * u.hp / d.hp, 5, Color("78df91") if u.side == 0 else Color("ff7261"))
		if u.left > 0 or not u.queue.is_empty():
			var progress = (1 - u.left / d.time) if u.left > 0 else u.work / DATA[u.queue[0]].time
			bar(-w / 2.0, y + 8, w, 4, INK)
			box(-w / 2.0, y + 8, w * progress, 4, GOLD)


func _draw():
	if not game:
		return
	for p in game.land.mines:
		mine(p)
	draw_set_transform(Vector2.ZERO)
	if fog:
		draw_texture_rect(fog, Rect2(-TILE / 2, TILE * Vector2(60, 40)), false)
	var pieces = game.actors.values()
	pieces.sort_custom(func(a, b): return a.pos.y < b.pos.y)
	for u in pieces:
		if known(u) and ui.VIEW.grow(380).has_point(to_global(screen_pos(u))):
			piece(u)
	draw_set_transform(Vector2.ZERO)
	for fx in effects:
		var r = fx.age / 0.72
		var c = Color(WHITE, 1 - r)
		match fx.kind:
			"arrow":
				var a = fx.p.lerp(fx.q, minf(1, r * 3)) - Vector2(0, 33 * sin(minf(1, r * 3) * PI))
				if r < 0.34:
					draw_line(a, a + fx.p.direction_to(fx.q) * 16, INK, 3)
			"gold":
				draw_string(
					ThemeDB.fallback_font,
					fx.p - Vector2(14, 30 + r * 35),
					"+75",
					-1,
					-1,
					17,
					Color(GOLD, 1 - r)
				)
			"lost":
				for i in 8:
					var dir = Vector2.from_angle(i * PI * 0.25)
					draw_circle(fx.p + dir * r * 40, 9 * (1 - r), c)
			_:
				draw_arc(fx.p, 8 + r * 27, 0, TAU, 24, c, 3)
	if ui.placing != "" and ui.over_field():
		var t = ui.cursor_cell()
		var size = DATA[ui.placing].radius + 0.5
		var valid = game.placement(0, ui.placing, t) == ""
		var color = Color("8affe0") if valid else Color("ff6551")
		var area = Rect2((Vector2(t) - Vector2.ONE * size) * TILE, TILE * size * 2)
		for offset in range(-5, 7):
			var center = Vector2(t) * TILE
			var a = center + Vector2(offset - 0.5, -5.5) * TILE
			var b = center + Vector2(-5.5, offset - 0.5) * TILE
			draw_line(a, a + Vector2(0, 11 * TILE.y), Color("fff6da56"), 1)
			draw_line(b, b + Vector2(11 * TILE.x, 0), Color("fff6da56"), 1)
		draw_rect(area, Color(color, 0.45))
		draw_rect(area, color, false, 3)
		draw_set_transform(Vector2(t) * TILE)
		cloth = BLUE
		house(ui.placing)
		draw_set_transform(Vector2.ZERO)
		if not valid:
			line(area.position.x, area.position.y, area.end.x, area.end.y, color, 5)
			line(area.position.x, area.end.y, area.end.x, area.position.y, color, 5)
