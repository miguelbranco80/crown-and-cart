extends Node2D
const DATA = preload("res://engine/rules.gd").DATA
const HEIGHTS = {
	"Castle": 4.7,
	"Tower": 3.2,
	"Hall": 2.7,
	"Farm": 2.86,
	"Depot": 1.92,
	"Stable": 1.96,
	"Works": 2.82,
	"Pike": 1.42,
	"Bow": 1.02,
	"Rider": 1.75,
	"Ram": .94,
	"Onager": 1.51,
	"Cart": .99
}
const INK = Color("16181f")
const GOLD = Color("f6c964")
const MINT = Color("a4ffca")
const SCARLET = Color("ff765e")
var clock = 0.
var stage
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
		var r = game.Rules.sight_radius(u.kind)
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


func interpolated(u):
	return previous.get(u.id, u.pos).lerp(u.pos, blend)


func screen_pos(u):
	return stage.project(stage.surface.world(interpolated(u)))


func pick(screen):
	var best = INF
	var result = null
	var ground = stage.pick_ground(screen)
	for u in game.actors.values():
		if not known(u):
			continue
		var local = (screen - screen_pos(u)) / stage.pixels
		var d = DATA[u.kind]
		if d.has("radius"):
			var r = d.radius + .48
			var base = (ground - u.pos).abs()
			if (
				maxf(base.x, base.y) > r
				and (absf(local.x) > r * .8 or local.y > 0 or local.y < -HEIGHTS[u.kind] * cos(stage.pitch))
			):
				continue
			if best > 2. + base.length():
				best = 2. + base.length()
				result = u
		else:
			var wide = u.kind in ["Rider", "Ram", "Cart", "Onager"]
			var scale = Vector2(.59 if wide else .33, .7 if wide else .47)
			var score = ((local + Vector2(0, scale.y * .61)) / scale).length()
			if score < 1.13 and score < best:
				best = score
				result = u
	return result


# A click on a mine's roof projects behind its exact ground cell. Use the
# silhouette of the ore and timbers, respecting the camera's tilt and scale.
func pick_mine(screen):
	var closest = null
	var score = INF
	for mine in game.land.mines:
		var base = stage.project(stage.surface.world(mine))
		var delta = (screen - base) / stage.pixels
		var height = .56 * cos(stage.pitch)
		var local = Vector2(delta.x / .84, (delta.y + height * .84) / (.39 + height * .88))
		var dist = local.length_squared()
		if dist <= 1. and dist < score:
			closest = mine
			score = dist
	return closest


# Minimap symbols belong to ground cells. A tall building pictured in the
# field must not redirect an order to the wrong grid square on the map.
func pick_map(pos):
	var score = INF
	var result = null
	for u in game.actors.values():
		if not known(u):
			continue
		var r = DATA[u.kind].get("radius", 0)
		var d = ((u.pos - pos).abs() - Vector2.ONE * r).max(Vector2.ZERO).length()
		if d < score and d <= .881:
			result = u
			score = d
	return result


func add_effect(kind, p, q = Vector2.ZERO):
	effects.append({kind = kind, p = p, q = q, age = 0.0})


func animate(dt):
	clock += dt
	for i in range(effects.size() - 1, -1, -1):
		effects[i].age += dt
		if effects[i].age > .81:
			effects.remove_at(i)
	stage.time(clock)
	ui.sound.environment(stage)
	stage.company.sync(self, dt)
	stage.sightlines.update(self)
	stage.effects.update(self, dt)
	stage.markers.refresh(self)
	stage.company.place_ghost(
		ui.placing if ui.over_field() else "", ui.cursor_cell() if ui.placing != "" else Vector2i.ZERO
	)


func outline(u):
	var d = DATA[u.kind]
	var selected = ui.selected.has(u.id)
	var hovered = ui.hover == u.id
	var r = d.get("radius", -1)
	var xy = screen_pos(u)
	var structure = r >= 0
	if selected and u.rally != null:
		var mark = stage.project(stage.surface.world(u.rally))
		draw_dashed_line(xy, mark, Color("ffe9a988"), 1.39, 6.)
		draw_line(mark, mark - Vector2(0, 30), INK, 3)
		draw_colored_polygon(
			PackedVector2Array([mark - Vector2(0, 30), mark + Vector2(17, -24), mark - Vector2(0, 18)]),
			GOLD
		)
	if selected or hovered or u.left > 0 or u.hp < d.hp:
		var offset = (
			(HEIGHTS[u.kind] + (1.36 if u.kind == "Castle" else .11 if structure else .0))
			* cos(stage.pitch)
		)
		if u.left > 0:
			offset *= maxf(.44, 1. - u.left / d.time)
		var y = roundf(xy.y - offset * stage.pixels - 7)
		if not ui.VIEW.grow(60).has_point(Vector2(xy.x, y)):
			return
		var w = 88 if u.kind == "Castle" else 60 if structure else 34
		var x = roundf(xy.x - w / 2.)
		var h = 4 if structure else 3
		draw_rect(Rect2(x - 1, y - 1, w + 2, h + 2), INK)
		draw_rect(
			Rect2(x, y, w * clampf(u.hp / d.hp, 0, 1), h), Color("7bcf72") if u.side == 0 else SCARLET
		)
		if u.left > 0 or u.queue:
			var progress = 1. - u.left / d.time if u.left > 0 else u.work / DATA[u.queue[0]].time
			draw_rect(Rect2(x - 1, y + h, w + 2, 5), INK)
			draw_rect(Rect2(x, y + h + 1, w * progress, 3), GOLD)
		if u.repairing:
			draw_line(Vector2(x - 9, y - 3), Vector2(x - 9, y + 7), MINT, 3)
			draw_line(Vector2(x - 14, y + 2), Vector2(x - 4, y + 2), MINT, 3)


# Show a single representative path for a formation. Hidden attack targets
# drop off the overlay as soon as they leave sight.
func route():
	if not game or ui.selected.is_empty():
		return []
	var lead = null
	for id in ui.selected:
		var u = game.actors.get(id)
		if u and not u.orders.is_empty():
			lead = u
			break
	if lead == null:
		return []
	var points = [interpolated(lead)]
	for order in [lead] + lead.orders:
		if order.mode == "attack":
			var target = game.actors.get(order.target)
			if target and known(target):
				points.append(interpolated(target))
		elif order.goal != null:
			points.append(Vector2(order.column if order.column != null else order.goal))
	return points


func draw_waypoints():
	var path = route()
	if path.size() < 2:
		return
	var p = stage.project(stage.surface.world(path[0], .087))
	for i in range(1, path.size()):
		var q = stage.project(stage.surface.world(path[i], .087))
		if p.distance_squared_to(q) > 1.:
			draw_dashed_line(p, q, Color(INK, .74), 3., 8.)
			draw_dashed_line(p, q, Color(GOLD, .93), 1.52, 8.)
		draw_circle(q, 10., INK, true, -1, true)
		draw_arc(q, 9., 0, TAU, 28, GOLD, 1.5, true)
		draw_string(
			ThemeDB.fallback_font, q + Vector2(-9, 4), str(i), HORIZONTAL_ALIGNMENT_CENTER, 18, 11, GOLD
		)
		p = q


func draw_ranks(layout):
	var p = Vector2(layout.center)
	var a = stage.project(stage.surface.world(p))
	var b = stage.project(stage.surface.world(p) + Vector3(layout.facing.x, 0, layout.facing.y))
	var front = a.direction_to(b)
	var side = front.orthogonal()
	var size = clampf(stage.pixels * .106, 4., 11.)
	for cell in layout.slots.values():
		var center = stage.project(stage.surface.world(Vector2(cell), .045))
		var arrow = PackedVector2Array(
			[
				center + (side - front * .54) * size,
				center + front * size * .61,
				center - (side + front * .54) * size
			]
		)
		draw_polyline(arrow, INK, 4.36, true)
		draw_polyline(arrow, MINT, 2.1, true)


func _draw():
	if not game:
		return
	draw_waypoints()
	if ui.deployment != null:
		draw_ranks(ui.deployment.layout)
	for u in game.actors.values():
		if known(u):
			outline(u)
	for fx in effects:
		var r = fx.age / .81
		var p = stage.project(stage.surface.world(fx.p, .035))
		match fx.kind:
			"order", "attack", "harvest", "march":
				var tint = (
					SCARLET if fx.kind == "attack" else GOLD if fx.kind in ["march", "harvest"] else MINT
				)
				if fx.kind in ["attack", "march"]:
					draw_arc(p, 15 + 13 * r, 0, TAU, 40, Color(tint, (1. - r) * .81), 2., true)
				for j in 4:
					var dir = Vector2.from_angle(PI * .25 + j * PI * .5)
					draw_line(
						p + dir * (9 + 23 * r), p + dir * (17 + 24 * r), Color(tint, 1 - r), 2.6, true
					)
			"gold":
				var pt = p - Vector2(17, 49 + r * 39)
				draw_string_outline(
					ThemeDB.fallback_font, pt, "+%d" % fx.q, -1, -1, 17, 4, Color(INK, 1. - r)
				)
				draw_string(ThemeDB.fallback_font, pt, "+%d" % fx.q, -1, -1, 17, Color(GOLD, 1. - r))
	if ui.placing != "" and ui.over_field():
		var center = ui.cursor_cell()
		var c = Vector2(center)
		var valid = game.placement(0, ui.placing, center) == ""
		if not valid:
			var xy = stage.project(stage.surface.world(c, 1.1))
			for a in [-1, 1]:
				draw_line(xy - Vector2(19, a * 19), xy + Vector2(19, a * 19), SCARLET, 4., true)
