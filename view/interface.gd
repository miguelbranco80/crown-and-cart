extends "res://view/gilding.gd"
const Land = preload("res://engine/land.gd")
const DIFFICULTIES = ["Squire", "Knight", "Baron"]


func map_view(land, x, y, scale, preview = false):
	var w = 60 * scale
	var h = 40 * scale
	var rect = Rect2(x, y, w, h)
	box(x - 5, y - 5, w + 10, h + 10, INK)
	draw_texture_rect(
		MAPS[land.index], rect, false, Color(.929, .896, .806) if preview else Color(.815, .823, .717)
	)
	if not preview:
		draw_texture_rect(ui.field.fog, rect, false)
	for t in land.mines:
		if land.mines[t] <= 0:
			continue
		var p = rect.position + (Vector2(t) + Vector2(.5, .5)) * scale
		rhombus(p.x, p.y, 5. if preview else 4., INK)
		rhombus(p.x, p.y, 3.18 if preview else 2.41, Color("ffda4a"))
	if preview:
		for i in 2:
			var p = rect.position + (Vector2(land.homes[i]) + Vector2(.5, .5)) * scale
			var color = Color("357fd2") if i == 0 else Color("c23d2f")
			draw_circle(p, 15, INK, true, -1, true)
			draw_circle(p, 14, WHITE, true, -1, true)
			draw_circle(p, 12.63, color, true, -1, true)
			for a in [-1, 0, 1]:
				box(p.x + a * 5 - 1.56, p.y - 7, 3.12, 5, WHITE)
			box(p.x - 6.55, p.y - 3, 13.1, 9, WHITE)
			box(p.x - 2, p.y + 1, 4, 6, color)
	border(x - 5, y - 5, w + 10, h + 10, TRIM)
	border(x - 1, y - 1, w + 2, h + 2, GOLD)
	corners(x - 3, y - 3, w + 6, h + 6, 15.)


func title():
	var name = "Crown & Cart"
	var align = HORIZONTAL_ALIGNMENT_CENTER
	emblem(405, 30, .75)
	for x in [155, 447]:
		box(x, 29, 208, 1, TRIM)
		box(x + 26, 30, 156, 1, Color("e9cc88b3"))
		rhombus(x, 30, 3.7, GOLD)
		rhombus(x + 208, 30, 3.7, GOLD)
	var origin = Vector2(0, 113)
	draw_string_outline(roman, origin + Vector2(0, 4), name, align, 810, 68, 9, Color("050c1bc3"))
	draw_string_outline(roman, origin, name, align, 810, 68, 4, Color("40260d"))
	draw_string(roman, origin + Vector2(0, 3), name, align, 810, 68, Color("855221"))
	draw_string(roman, origin + Vector2(0, 1), name, align, 810, 68, Color("e8b461"))
	draw_string(roman, origin, name, align, 810, 68, Color("ffecb4"))


func menu():
	if ui.light_menu:
		draw_texture_rect(preload("res://art/valley.webp"), Rect2(0, 0, 1280, 720), false)
	title()
	if ui.session.stored:
		panel(189, 575, 432, 119)
		label(189, 612, "Saved game    •    " + ui.session.caption(), 16, GOLD, false, 432)
		button(215, 631, 380, 41, "Continue skirmish", "load")
	panel(811, -5, 475, 730)
	border(819, 9, 451, 702, Color("715632"))
	corners(820, 10, 449, 699, 30)
	label(811, 56, "Skirmish", 32, WHITE, true, 467)
	label(811, 84, "Protect your castle and bring down the rival lord.", 15, FAINT, false, 467)
	for i in Land.TITLES.size():
		button(
			845 + i % 2 * 204,
			99 + floori(i / 2.) * 42,
			193,
			36,
			Land.TITLES[i],
			"map" + str(i),
			ui.map_id == i
		)
	map_view(ui.preview, 891, 239, 5.1, true)
	label(816, 474, Land.NOTES[ui.map_id], 14, WHITE, false, 457)
	box(846, 502, 116, 1, TRIM)
	box(1126, 502, 116, 1, TRIM)
	label(956, 508, "Rival lord", 17, GOLD, true, 176)
	for i in 3:
		button(845 + i * 135, 523, 127, 37, DIFFICULTIES[i], "level" + str(i), ui.level == i)
	var plans = [
		"A steady builder. Expect small scouting parties.",
		"A balanced rival with cavalry and siege engines.",
		"An aggressive lord who attacks early and often."
	]
	label(814, 584, plans[ui.level], 14, FAINT, false, 461)
	button(845, 601, 397, 50, "Begin Skirmish", "start", false, true)
	button(845, 665, 193, 32, "Field guide   F1", "help")
	button(1049, 665, 193, 32, "Audio & graphics", "settings")


func loading():
	box(0, 0, 1280, 720, Color("0c1724"))
	draw_texture_rect(preload("res://art/valley.webp"), Rect2(0, 0, 1280, 720), false, Color(.66, .71, .8))
	box(0, 0, 1280, 720, Color("06152681"))
	panel(392, 78, 496, 562)
	emblem(640, 132, 1.09)
	label(392, 204, Land.TITLES[ui.map_id], 32, LIGHT, true, 496)
	map_view(ui.preview, 469, 243, 5.7, true)
	label(392, 513, ui.loading_text + "…", 18, WHITE, true, 496)
	rule(435, 541, 410, true)
	label(392, 586, Land.TIPS[ui.map_id], 15, FAINT, false, 496)


func _draw():
	mouse = get_global_mouse_position()
	buttons.clear()
	if ui.state == "loading":
		loading()
		return
	if ui.state == "menu":
		menu()
	elif ui.state != "over":
		battle()
	if ui.confirm != "":
		confirmation()
	elif ui.settings:
		preferences()
	elif ui.help:
		guide()
	elif ui.state in ["over", "pause"]:
		results()


func minimap():
	map_view(ui.game.land, 1020, 66, 4)
	for u in ui.game.actors.values():
		if ui.field.known(u):
			var v = ui.MAP.position + (u.pos + Vector2.ONE / 2) * 4
			var r = 5 if u.kind == "Castle" else 3 if ui.game.DATA[u.kind].has("radius") else 2
			bar(
				v.x - r,
				v.y - r,
				2 * r,
				2 * r,
				Color("51beff") if u.side == 0 else Color("ff634e"),
				WHITE if ui.selected.has(u.id) else INK
			)
	if ui.distress != null and ui.game.tick - ui.last_alarm < 120:
		var v = ui.MAP.position + (ui.distress + Vector2.ONE * .5) * 4.
		var edge = minf(
			minf(v.x - ui.MAP.position.x, ui.MAP.end.x - v.x),
			minf(v.y - ui.MAP.position.y, ui.MAP.end.y - v.y)
		)
		var t = fposmod(clock, 1.)
		var radius = minf(4. + t * 12., maxf(edge, 6.))
		draw_arc(v, radius, 0., TAU, 32, Color(INK, 1. - t), 4., true)
		draw_arc(v, radius, 0., TAU, 32, Color(RED, 1. - t), 2., true)
	var path = ui.field.route()
	var last = null
	for wp in path:
		var xy = ui.MAP.position + (wp + Vector2.ONE * .5) * 4.
		if last != null:
			draw_line(last, xy, INK, 2.7, true)
			draw_line(last, xy, GOLD, 1.18, true)
			rhombus(xy.x, xy.y, 3.39, LIGHT)
		last = xy
	var frame = PackedVector2Array()
	for p in [
		ui.VIEW.position,
		Vector2(ui.VIEW.end.x, ui.VIEW.position.y),
		ui.VIEW.end,
		Vector2(ui.VIEW.position.x, ui.VIEW.end.y),
		ui.VIEW.position
	]:
		var location = ui.camera + ui.stage.plane_delta(p - ui.VIEW.get_center()) + Vector2.ONE * .5
		frame.append(ui.MAP.position + (location.clamp(Vector2.ZERO, Vector2(60, 40))) * 4.)
	draw_polyline(frame, WHITE, 1.35, true)


func card(kind, x, y):
	var g = ui.game
	var d = g.DATA[kind]
	var rect = Rect2(x, y, 116, 55)
	var hover = rect.has_point(mouse)
	var locked = g.requirement(0, kind) != ""
	var active = ui.placing == kind
	plate(rect, active, false, hover)
	var pt = Rect2(x + 1, y + 2, 51, 51)
	box(x + 2, y + 2, 48, 51, Color("00061771"))
	portrait(kind, pt, Color("bdbbbb") if locked and not hover else Color.WHITE)
	if locked and not hover:
		box(x + 1, y + 1, 50, 53, Color("15172328"))
	label(x + 53, y + 23, kind, 14 if kind == "Onager" else 15, FAINT if locked else WHITE)
	gold_coin(x + 59, y + 38, 5.2)
	label(x + 69, y + 43, str(d.cost), 14, FAINT if locked else GOLD)
	if d.has("from"):
		var count = 0
		var progress = 0.0
		for site in g.find(0, d.from):
			count += site.queue.count(kind)
			if not site.queue.is_empty() and site.queue[0] == kind:
				progress = maxf(progress, site.work / d.time)
		if count:
			draw_circle(Vector2(x + 106, y + 6), 11, GOLD, true, -1, true)
			label(x + 95, y + 10, count, 14, NAVY, true, 22)
			box(x, y + 52, progress * 116, 3, MINT)
	buttons.append([rect, kind])
	return hover


func info():
	var g = ui.game
	var army = ui.selection()
	rule(1019, 487, 242, true)
	if not army:
		label(1020, 523, "No selection", 20, WHITE, true)
		label(1020, 557, "Drag to select a group.", 15, FAINT)
		label(1020, 583, "Right-click to give an order.", 15, FAINT)
		button(1020, 619, 240, 37, "Select army   F", "army")
		return
	var u = army[0]
	var d = g.DATA[u.kind]
	if army.size() == 1:
		portrait(u.kind, Rect2(1020, 494, 38, 38))
		label(1062, 522, u.kind, 19, WHITE, true)
		label(1153, 521, "%d / %d" % [ceili(u.hp), d.hp], 15, MINT, false, 107)
		bar(1020, 539, 240, 5, TEAL)
		box(1020, 539, 240 * u.hp / d.hp, 5, MINT)
		if d.has("radius") and u.left == 0:
			if u.hp < d.hp:
				button(
					1020, 666, 112, 33, "Stop repair" if u.repairing else "Repair", "repair", u.repairing
				)
			if u.kind != "Castle":
				button(1140, 666, 120, 33, "Sell +%d" % g.refund(u), "sell")
		if u.left > 0:
			button(1020, 606, 240, 37, "Cancel +%d" % g.refund(u), "sell")
			label(1020, 579, "Building   %d s left" % ceili(u.left), 16, GOLD)
			return
		if d.has("radius"):
			if not u.queue.is_empty():
				label(1020, 577, "%s   •   %d in queue" % [u.queue[0], u.queue.size()], 16, WHITE)
				bar(1020, 591, 240, 5, TEAL)
				box(1020, 591, 240 * u.work / g.DATA[u.queue[0]].time, 5, GOLD)
				button(1020, 617, 240, 35, "Cancel last", "cancel")
			elif u.kind in ["Hall", "Stable", "Works", "Castle"]:
				var castle = u.kind == "Castle"
				var tip = (
					"Right-click a mine for new carts." if castle else "Right-click to set a rally point."
				)
				label(1020, 576, tip, 15, FAINT)
				button(1020, 599, 240, 37, "Train carts" if castle else "Train troops", "Train")
			else:
				draw_multiline_string(
					ThemeDB.fallback_font, Vector2(1020, 577), d.info, 0, 240, 15, -1, FAINT
				)
			return
		if u.kind == "Cart":
			var job = "Idle"
			if u.mode == "harvest":
				job = (
					"Returning"
					if u.cargo
					else "Loading" if u.loading > 0 else "Gathering" if u.mine != null else "No mine"
				)
			elif u.mode == "move":
				job = "Moving"
			label(1020, 579, "%s   •   %d / 75 gold" % [job, u.cargo], 16, GOLD)
			button(1020, 603, 240, 36, "Gather gold", "harvest")
			return
		label(
			1020,
			575,
			"%s   •   %d damage   •   %.1f range" % [u.mode.capitalize(), d.damage, d.reach],
			14,
			FAINT
		)
	else:
		label(1020, 522, "%d selected" % army.size(), 20, WHITE, true)
		var counts = {}
		for a in army:
			counts[a.kind] = counts.get(a.kind, 0) + 1
		var left = 1020
		for kind in g.Rules.UNITS:
			if not counts.has(kind):
				continue
			var rect = Rect2(left, 532, 37, 50)
			var hot = rect.has_point(mouse)
			plate(rect, false, false, hot)
			portrait(kind, Rect2(left + 1, 533, 34, 33))
			label(left, 579, counts[kind], 13, LIGHT, false, 37)
			buttons.append([rect, "filter_" + kind])
			left += 40
		if counts.size() == 1 and counts.has("Cart"):
			button(1020, 599, 240, 35, "Gather gold", "harvest")
			button(1020, 646, 240, 35, "Stop   X", "hold")
			return
		for i in g.Formation.NAMES.size():
			button(1020 + i * 82, 592, 76, 31, g.Formation.NAMES[i], "shape" + str(i), ui.formation == i)
	button(1020, 633 if army.size() > 1 else 599, 240, 33, "Attack-move   Q", "march", ui.marching)
	button(1020, 674 if army.size() > 1 else 646, 240, 33, "Hold position   X", "hold")


func battle():
	var g = ui.game
	if ui.drag != null:
		var area = Rect2(ui.drag, mouse - ui.drag).abs()
		draw_rect(area, Color(MINT, 0.15))
		draw_rect(area, MINT, false, 1.5)
	pane(Rect2(1000, 0, 280, 720))
	pane(Rect2(0, 0, 1280, 50))
	box(1000, 49, 3, 671, OXIDE)
	box(1003, 49, 1, 671, TRIM)
	box(1006, 49, 1, 671, Color("dfb2655e"))
	box(0, 48, 1280, 1, GOLD)
	emblem(29, 25, .748)
	label(57, 32, Land.TITLES[ui.map_id], 19, WHITE, true)
	divider(251)
	gold_coin(280, 24, 11)
	label(301, 32, str(g.gold[0]), 21, GOLD, true)
	divider(395)
	label(416, 30, "Units", 15, FAINT, true)
	label(477, 32, "%d / %d" % [g.population(0), g.capacity(0)], 18, WHITE, true)
	divider(575)
	label(596, 32, "%02d:%02d" % [g.tick / 600, (g.tick / 10) % 60], 18, WHITE)
	button(691, 9, 75, 30, str(ui.speed) + "x", "speed")
	button(780, 9, 94, 30, "Army   F", "army")
	button(888, 9, 94, 30, "Base   H", "home")
	button(1020, 9, 115, 30, "Guide   F1", "help")
	button(1146, 9, 114, 30, "Pause", "pause")
	minimap()
	button(1020, 245, 116, 36, "Build", "Build", ui.tab == "Build")
	button(1144, 245, 116, 36, "Train", "Train", ui.tab == "Train")
	var items = g.Rules.BUILDINGS if ui.tab == "Build" else g.Rules.UNITS
	var hovered = ""
	for i in items.size():
		if card(items[i], 1020 + i % 2 * 124, 294 + floori(i / 2.0) * 64):
			hovered = items[i]
	info()
	pane(Rect2(0, 680, 1000, 40))
	box(0, 680, 1001, 1, GOLD)
	rhombus(19, 700, 5., TRIM)
	rhombus(19, 700, 2.4, LIGHT)
	var message = "Drag to select    •    Right-click to order    •    WASD to pan    •    Wheel to zoom"
	if ui.selected.size() > 1:
		message = "Right-drag to face your troops    •    T cycles formations    •    Shift queues orders"
	if ui.notice_time > 0:
		message = ui.notice
	if ui.marching:
		message = "Attack-move    •    Click a destination or right-click to cancel"
	if ui.placing != "":
		var reason = g.placement(0, ui.placing, ui.cursor_cell()) if ui.over_field() else ""
		message = (
			"Place "
			+ ui.placing
			+ "    •    "
			+ ("Click to build" if reason == "" else reason)
			+ "    •    Right-click to cancel"
		)
	if ui.hover and g.actors.has(ui.hover) and ui.placing == "" and not ui.marching and ui.notice_time <= 0:
		var u = g.actors[ui.hover]
		message = ("Rival " if u.side == 1 else "") + u.kind + "    •    " + g.DATA[u.kind].info
	elif (
		Rect2(1020, 666, 112, 33).has_point(mouse)
		and ui.selection()
		and ui.selection()[0].hp < g.DATA[ui.selection()[0].kind].hp
		and g.DATA[ui.selection()[0].kind].has("radius")
	):
		message = "Repair    •    Restores 24 health per second for 6 gold per second."
	elif ui.over_field() and ui.ore != null and ui.placing == "" and not ui.marching:
		var remaining = g.land.mines[ui.ore]
		var hint = "Select a cart to gather gold"
		var orders = ui.pointer
		var cursor = orders.which(ui, mouse)
		if remaining <= 0:
			hint = "Mine exhausted"
		elif cursor == orders.GOLD:
			hint = "Right-click to gather gold"
			if ui.selection().front().kind == "Castle":
				hint = "Right-click to send new carts here"
		elif cursor == orders.MARCH:
			hint = "Right-click to attack-move to this mine"
		elif cursor == orders.FLAG:
			hint = "Right-click to rally near this mine"
		message = "Gold mine    •    %d gold remaining    •    %s" % [remaining, hint]
	for b in buttons:
		if b[1].begins_with("filter_") and b[0].has_point(mouse):
			message = (
				b[1].trim_prefix("filter_")
				+ "    •    Click to select only this type    •    Shift-click to remove it"
			)
			break
	if ui.deployment != null:
		message = (
			g.Formation.NAMES[ui.formation]
			+ "    •    Drag to set facing    •    T to change formation    •    Release to move    •    Esc cancels"
		)
	label(36, 706, message, 15, WHITE)
	if hovered != "":
		var d = g.DATA[hovered]
		var need = g.requirement(0, hovered)
		var y = mouse.y - 48
		panel(662, y, 324, 110)
		label(679, y + 28, "%s   •   %d gold   •   %d s" % [hovered, d.cost, d.time], 16, GOLD, true)
		draw_multiline_string(ThemeDB.fallback_font, Vector2(679, y + 53), d.info, 0, 295, 14, -1, WHITE)
		label(
			679,
			y + 94,
			(
				need
				if need != ""
				else "Click to " + ("place" if d.has("radius") else "queue   •   Shift for five")
			),
			14,
			Color("ff9c87") if need else MINT
		)


func pane(rect):
	tint(rect, panel_skin)
	draw_texture_rect(texture, rect, true, Color(.52, .62, .74, .087))


func divider(x):
	box(x, 9, 1, 30, TRIM)
	rhombus(x + .5, 24, 3, GOLD)


func guide():
	buttons.clear()
	box(0, 0, 1280, 720, Color("07141dcc"))
	panel(172, 40, 936, 640)
	label(222, 105, "Field guide", 36, WHITE, true)
	label(222, 141, "You command the blue castle. Destroy the red castle to win.", 19, GOLD)
	var tips = [
		["Build your base", "Your cart hauls gold automatically. Place a Hall near your castle."],
		["Grow your army", "Use Train to queue troops. Farms feed 10 more units each."],
		["Take the field", "Drag over troops to select. Right-click ground to move or a foe to attack."],
		["Break defenses", "Pikes stop riders. Rams batter buildings. Onagers outrange towers."],
		["Expand", "Place depots near mines. Send carts to a mine with a right-click."],
		["Manage production", "Select a building to cancel the last unit or right-click to set a rally."],
		["Move the camera", "WASD or middle drag. Scroll to zoom. H for home. V for the last attack."],
		["Give orders", "Q then click to attack-move. X holds ground. F selects all fighters."],
		["Groups", "Ctrl + 0–9 saves a group. Tap to recall. Tap twice to center on it."],
		["Waypoints", "Shift + right-click queues a route. Double-click to select the same type."],
		["Formation", "T switches ranks, spread and wedge. Right-drag to choose a facing."],
		["Time and saves", "Space pauses for save and load. Desktop shortcuts are F5 and F9."],
		[
			"Rotate and tilt",
			"Z and C turn. Page Up and Page Down tilt. Alt + middle drag orbits. R resets."
		],
		["Photo mode", "F2 hides the controls. P changes lens. Space freezes. Esc returns to play."],
		["Display", "L changes lighting. F3 cycles quality. F11 toggles desktop fullscreen."]
	]
	for i in tips.size():
		label(222, 174 + i * 29, tips[i][0], 16, MINT)
		label(410, 174 + i * 29, tips[i][1], 15, WHITE)
	button(527, 605, 226, 44, "Back", "help", false, true)


func results():
	buttons.clear()
	var paused = ui.state == "pause"
	box(0, 0, 1280, 720, Color("07141dcc"))
	panel(395, 76, 490, 574)
	if paused:
		emblem(640, 161, 1.72)
	else:
		var victory = ui.game.winner == 0
		var ink = GOLD if victory else RED
		var p = Vector2(640, 147)
		for k in [-1., 1.]:
			for i in 11:
				var a = k * (.244 + i * .162)
				var q = p + Vector2(sin(a) * 74., cos(a) * 53.)
				var n = Vector2(sin(a) * k, cos(a) * .9)
				var leaf = Vector2(n.y, -n.x)
				var stem = Vector2(n.x * k, n.y)
				leaf.x *= k
				var vein = q + leaf * 16. + stem * 12.
				draw_colored_polygon(
					PackedVector2Array([q, q + leaf * 7. + stem * 12., vein, q + leaf * 14. + stem * 6.]),
					ink
				)
				segment(q, vein, OXIDE, 1.)
		if victory:
			emblem(640, 141, 1.51)
		else:
			portrait("Castle", Rect2(601, 100, 78, 78))

	label(
		395,
		260,
		"Paused" if paused else "Victory" if ui.game.winner == 0 else "Defeat",
		42,
		WHITE,
		true,
		490
	)
	var g = ui.game
	var stamp = "%02d:%02d" % [g.tick / 600, (g.tick / 10) % 60]
	label(
		395,
		295,
		"%s   •   %s   •   %s" % [Land.TITLES[ui.map_id], DIFFICULTIES[ui.level], stamp],
		16,
		FAINT,
		false,
		490
	)
	if paused:
		label(
			395,
			338,
			"%d gold hauled    •    %d foes defeated" % [g.income[0], g.kills[0]],
			17,
			GOLD,
			false,
			490
		)
		button(455, 367, 370, 44, "Resume", "pause", false, true)
		button(455, 427, 175, 38, "Save game", "save")
		if ui.session.stored:
			button(650, 427, 175, 38, "Load game", "load")
		else:
			label(650, 452, "No saved game", 14, FAINT, false, 175)
		var feedback = (
			ui.save_feedback
			if ui.save_feedback
			else ui.session.caption() if ui.session.stored else "One save slot on this device"
		)
		label(395, 493, feedback, 14, GOLD if ui.save_feedback else FAINT, false, 490)
		button(455, 515, 175, 41, "Restart", "start")
		button(650, 515, 175, 41, "Skirmish menu", "menu")
	else:
		rule(451, 315, 378, true)
		for i in 2:
			var left = 583 + i * 132
			label(left, 343, "You" if i == 0 else "Rival", 16, BLUE if i == 0 else RED, true, 116)
			label(left, 378, g.income[i], 16, WHITE, false, 116)
			label(left, 409, g.kills[i], 16, WHITE, false, 116)
		label(452, 378, "Gold hauled", 15, FAINT)
		label(452, 409, "Foes defeated", 15, FAINT)
		rule(451, 427, 378)
		button(455, 448, 370, 45, "Rematch", "start", false, true)
		button(455, 514, 370, 44, "Skirmish menu", "menu")
	button(455, 579, 175, 36, "Audio & graphics", "settings")
	if paused:
		button(650, 579, 175, 36, "Photo mode   F2", "photo")
	else:
		button(650, 579, 175, 36, "Field guide", "help")


func preferences():
	buttons.clear()
	box(0, 0, 1280, 720, Color("050b16bb"))
	panel(374, 38, 532, 644)
	emblem(640, 93, .89)
	label(374, 149, "Audio & Graphics", 28, WHITE, true, 532)
	rule(414, 166, 452, true)
	button(423, 185, 208, 43, "Music on" if ui.sound.music else "Music off", "music", ui.sound.music)
	button(
		649, 185, 208, 43, "Effects on" if ui.sound.enabled else "Effects off", "sound", ui.sound.enabled
	)
	label(374, 264, "Graphics quality", 17, GOLD, true, 532)
	for i in 3:
		button(423 + i * 148, 277, 138, 42, ui.QUALITY[i], "quality" + str(i), i == ui.quality)
	label(374, 354, "Battlefield lighting", 17, GOLD, true, 532)
	for i in 3:
		button(423 + i * 148, 367, 138, 42, ui.stage.sky.MODES[i], "sky" + str(i), i == ui.stage.sky.mode)
	label(374, 444, "Weather", 17, GOLD, true, 532)
	for i in 3:
		button(
			423 + i * 148,
			457,
			138,
			42,
			ui.stage.climate.KINDS[i],
			"weather" + str(i),
			i == ui.stage.climate.mode
		)
	label(374, 532, "F3 changes quality. L changes lighting.", 15, FAINT, false, 532)
	button(423, 554, 434, 44, "Back", "settings", false, true)
	if not OS.has_feature("web"):
		button(519, 619, 242, 34, "Quit game", "quit")


func confirmation():
	buttons.clear()
	box(0, 0, 1280, 720, Color("06111ccd"))
	panel(366, 209, 548, 300)
	var prompt = {"load": "Load saved game?", "menu": "Leave this battle?", "start": "Restart skirmish?"}
	emblem(640, 262, .96)
	label(366, 333, prompt[ui.confirm], 27, LIGHT, true, 548)
	label(366, 374, "You will lose any unsaved progress.", 16, FAINT, false, 548)
	var action = {"load": "Load", "start": "Restart", "menu": "Leave"}
	button(420, 419, 209, 45, "Stay", "dismiss")
	button(652, 419, 209, 45, action[ui.confirm], "accept", false, true)
