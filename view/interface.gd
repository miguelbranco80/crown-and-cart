extends "res://view/miniatures.gd"
const Land = preload("res://engine/land.gd")
const TYPE = preload("res://fonts/DejaVuSerifCondensed-Bold.ttf")
const NAVY = Color("11212b")
const PANEL = Color("1d333d")
const TEAL = Color("30515a")
const FAINT = Color("acc3bf")
const TRIM = Color("8f784d")
const MINT = Color("89e3bb")
const DIFFICULTIES = ["Squire", "Knight", "Baron"]
var ui
var buttons = []
var mouse = Vector2.ZERO


func label(x, y, value, size = 16, c = WHITE, title = false, width = -1):
	var font = TYPE if title else ThemeDB.fallback_font
	var alignment = HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, Vector2(x, y), str(value), alignment, width, size, c)


func button(x, y, w, h, value, action, selected = false, primary = false):
	var rect = Rect2(x, y, w, h)
	var hover = rect.has_point(mouse)
	var bg = GOLD if primary else TEAL if selected else PANEL
	bar(x, y, w, h, bg.lightened(0.1) if hover else bg, GOLD if selected or primary or hover else TEAL)
	label(x, y + h / 2.0 + 6, value, 19 if primary else 16, NAVY if primary else WHITE, primary, w)
	buttons.append([rect, action])


func map_view(land, x, y, scale, preview = false):
	var w = 60 * scale
	var h = 40 * scale
	bar(x, y, w, h, Color("718a51"), TRIM)
	for t in land.terrain:
		var tint = {"pine": "31573a", "water": "317b9b", "bridge": "cd9d67", "rock": "56595d"}[
			land.terrain[t]
		]
		box(x + t.x * scale, y + t.y * scale, scale + 0.25, scale + 0.25, Color(tint))
	for t in land.mines:
		if land.mines[t] > 0:
			oval(x + (t.x + 0.5) * scale, y + (t.y + 0.5) * scale, 3, 3, GOLD, true)
	if preview:
		for i in 2:
			var pos = land.homes[i] * scale
			bar(x + pos.x - 6, y + pos.y - 6, 14, 14, BLUE if i == 0 else RED, WHITE)


func crown(x, y, s):
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * s)
	polygon([-25, -10, -12, 0, 0, -17, 12, 0, 25, -10, 19, 11, -19, 11], GOLD, true)
	bar(-20, 13, 40, 5, LIGHT)
	polygon([-4, 4, 0, -2, 4, 4, 0, 9], NAVY)
	draw_set_transform(Vector2.ZERO)


func landscape():
	for i in 100:
		box(0, i * 7.2, 1280, 8, Color("5498ab").lerp(Color("ffe0a2"), minf(1, i / 53.0)))
	for i in range(5, 0, -1):
		oval(624, 260, 90 + i * 20, 90 + i * 20, Color("fff1bd1b"))
	oval(624, 260, 88, 88, Color("fff6c4"))
	for i in 12:
		var x = (i * 319 + clock * 3) as int % 1150 - 100
		var y = 105 + i * 53 % 212
		oval(x, y, 68, 5, Color("fff0cd85"))
		oval(x + 39, y - 8, 52, 8, Color("fff0cd85"))
	for i in 3:
		var c = [Color("9da794"), Color("658e83"), Color("427675")][i]
		for j in 8:
			var x = j * 152 - i * 64
			var y = 224 + i * 61 + sin(j * 14.2 + i) * 63
			polygon(
				[
					x - 206,
					510,
					x - 80,
					y + 60,
					x - 42,
					y + 44,
					x,
					y,
					x + 65,
					y + 73,
					x + 96,
					y + 83,
					x + 221,
					510
				],
				c
			)
			if i == 0:
				polygon(
					[x - 42, y + 44, x, y, x + 52, y + 58, x + 12, y + 33, x + 19, y + 50, x - 10, y + 30],
					Color("ffebc6")
				)
	for i in 5:
		var x = 577 + i * 29
		var y = 189 + sin(i * 1.2) * 14
		line(x, y, x + 6, y + 4, NAVY, 2)
		line(x + 6, y + 4, x + 14, y - 2, NAVY, 2)
	oval(530, 570, 684, 168, Color("769453"))
	oval(610, 632, 780, 183, Color("a0ad54"))
	oval(114, 579, 523, 125, Color("819849"))
	box(0, 566, 900, 154, Color("819849"))
	polygon(
		[297, 482, 333, 482, 431, 552, 599, 596, 810, 720, 364, 720, 397, 640, 303, 546], Color("d1a85f")
	)
	for i in 120:
		var x = i * 137 % 850
		var y = 487 + i * 59 % 260
		line(x, y, x + 7, y - 4, Color("f4dc8266"), 3)
	cloth = BLUE
	draw_set_transform(Vector2(300, 430), 0, Vector2.ONE * 1.28)
	castle()
	for i in 2:
		draw_set_transform(Vector2(558 + i * 107, 459 + i * 30), 0, Vector2.ONE * (0.8 + i * 0.24))
		house("Farm" if i == 0 else "Hall")
	for i in 3:
		draw_set_transform(Vector2(106 + i * 120, 535 + i * 22), 0, Vector2.ONE * 2.1)
		troop("Pike" if i != 1 else "Bow", true)
	draw_set_transform(Vector2(508, 602), 0, Vector2.ONE * 3.3)
	troop("Cart", true, 0, true)
	draw_set_transform(Vector2(688, 652), 0, Vector2.ONE * 4.1)
	troop("Rider", true)
	draw_set_transform(Vector2.ZERO)
	for i in 10:
		oval(i * 80, 735 + sin(i) * 44, 138, 52, Color("214539"))
	for i in 12:
		var x = i * 19 - 20
		var y = 710 - i * 8 % 60
		line(x, y + 64, x + 7, y, Color("426544"), 5)
		oval(x + 7, y, 5, 5, GOLD)
	box(0, 0, 850, 144, Color("11212be6"))
	crown(90, 70, 1.55)
	label(154, 85, "Crown & Cart", 66, WHITE, true)
	label(160, 119, "M E D I E V A L     •     S K I R M I S H", 16, GOLD)


func menu():
	landscape()
	box(814, 0, 466, 720, NAVY)
	box(815, 0, 3, 720, TRIM)
	box(823, 0, 1, 720, TRIM)
	label(858, 59, "Choose your field", 31, WHITE, true)
	label(858, 93, "Destroy the rival castle. Protect your own.", 16, FAINT)
	for i in 4:
		button(
			858 + i % 2 * 195,
			119 + floori(i / 2.0) * 53,
			182,
			42,
			Land.TITLES[i],
			"map" + str(i),
			ui.map_id == i
		)
	map_view(ui.preview, 898, 243, 5, true)
	label(830, 479, Land.NOTES[ui.map_id], 14, WHITE, false, 441)
	label(858, 519, "RIVAL LORD", 14, GOLD)
	for i in 3:
		button(858 + i * 130, 537, 117, 39, DIFFICULTIES[i], "level" + str(i), ui.level == i)
	button(858, 602, 377, 55, "Begin skirmish", "start", false, true)
	button(858, 675, 182, 32, "Field guide", "help")
	if OS.has_feature("web"):
		button(1053, 675, 182, 32, "Sound on" if ui.sound.enabled else "Sound off", "sound")
	else:
		button(1053, 675, 182, 32, "Quit", "quit")


func _draw():
	mouse = get_global_mouse_position()
	buttons.clear()
	if ui.state == "menu":
		menu()
	else:
		battle()
	if ui.help:
		guide()
	elif ui.state in ["over", "pause"]:
		results()


func minimap():
	map_view(ui.game.land, 1020, 66, 4)
	draw_texture_rect(ui.field.fog, ui.MAP, false)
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
	var frame=PackedVector2Array()
	for p in [ui.VIEW.position,Vector2(ui.VIEW.end.x,ui.VIEW.position.y),ui.VIEW.end,Vector2(ui.VIEW.position.x,ui.VIEW.end.y),ui.VIEW.position]:
		var location=ui.camera+ui.stage.plane_delta(p-ui.VIEW.get_center())
		frame.append(ui.MAP.position+(location.clamp(Vector2.ZERO,Vector2(60,40)))*4.)
	draw_polyline(frame,WHITE,1.35,true)


func card(kind, x, y):
	var g = ui.game
	var d = g.DATA[kind]
	var rect = Rect2(x, y, 116, 55)
	var hover = rect.has_point(mouse)
	var locked = g.requirement(0, kind) != ""
	var active = ui.placing == kind
	bar(x, y, 116, 55, TEAL if hover or active else PANEL, GOLD if hover or active else TEAL)
	cloth = BLUE
	if d.has("radius"):
		var s = 0.38 if kind == "Tower" else 0.32
		draw_set_transform(Vector2(x + 23, y + 40), 0, Vector2.ONE * s)
		house(kind)
	else:
		draw_set_transform(Vector2(x + 23, y + 40), 0, Vector2.ONE * 0.68)
		troop(kind)
	draw_set_transform(Vector2.ZERO)
	label(x + 47, y + 23, kind, 16, FAINT if locked else WHITE)
	oval(x + 53, y + 38, 5, 5, TRIM if locked else GOLD)
	label(x + 64, y + 43, str(d.cost), 14, FAINT if locked else GOLD)
	if d.has("from"):
		var count = 0
		var progress = 0.0
		for site in g.find(0, d.from):
			count += site.queue.count(kind)
			if not site.queue.is_empty() and site.queue[0] == kind:
				progress = maxf(progress, site.work / d.time)
		if count:
			oval(x + 106, y + 5, 11, 11, GOLD, true)
			label(x + 95, y + 10, count, 14, NAVY, true, 22)
			box(x, y + 52, progress * 116, 3, MINT)
	buttons.append([rect, kind])
	return hover


func info():
	var g = ui.game
	var army = ui.selection()
	box(1019, 488, 242, 1, TRIM)
	if not army:
		label(1020, 523, "No selection", 20, WHITE, true)
		label(1020, 557, "Drag to select a group.", 15, FAINT)
		label(1020, 583, "Right-click to give an order.", 15, FAINT)
		button(1020, 619, 240, 37, "Select army   F", "army")
		return
	var u = army[0]
	var d = g.DATA[u.kind]
	if army.size() == 1:
		label(1020, 522, u.kind, 22, WHITE, true)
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
				var tip = "Right-click a mine for new carts." if castle else "Right-click to set a rally point."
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
		var names = []
		for kind in counts:
			names.append("%d %s" % [counts[kind], kind])
		draw_multiline_string(
			ThemeDB.fallback_font, Vector2(1020, 552), "   ".join(names), 0, 240, 15, -1, FAINT
		)
	button(1020, 599, 240, 35, "Attack-move   Q", "march", ui.marching)
	button(1020, 646, 240, 35, "Hold position   X", "hold")


func battle():
	var g = ui.game
	if ui.drag != null:
		var area = Rect2(ui.drag, mouse - ui.drag).abs()
		draw_rect(area, Color(MINT, 0.15))
		draw_rect(area, MINT, false, 1.5)
	box(1000, 0, 280, 720, NAVY)
	box(1000, 0, 3, 720, TRIM)
	box(0, 0, 1280, 50, NAVY)
	box(0, 48, 1280, 2, TRIM)
	crown(32, 24, 0.62)
	label(63, 33, Land.TITLES[ui.map_id], 21, WHITE, true)
	oval(295, 25, 10, 10, GOLD, true)
	oval(295, 25, 6, 6, Color("c38332"))
	label(315, 33, str(g.gold[0]), 21, GOLD, true)
	label(425, 30, "UNITS", 14, FAINT)
	label(487, 32, "%d / %d" % [g.population(0), g.capacity(0)], 18, WHITE, true)
	label(598, 32, "%02d:%02d" % [g.tick / 600, (g.tick / 10) % 60], 18, WHITE)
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
	box(0, 680, 1000, 40, NAVY)
	box(0, 680, 1000, 2, TRIM)
	var message = "Drag to select    •    Right-click to order    •    WASD to pan    •    Wheel to zoom"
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
	if ui.hover and g.actors.has(ui.hover) and ui.placing == "" and ui.notice_time <= 0:
		var u = g.actors[ui.hover]
		message = ("Rival " if u.side == 1 else "") + u.kind + "    •    " + g.DATA[u.kind].info
	elif (
		Rect2(1020, 666, 112, 33).has_point(mouse)
		and ui.selection()
		and ui.selection()[0].hp < g.DATA[ui.selection()[0].kind].hp
		and g.DATA[ui.selection()[0].kind].has("radius")
	):
		message = "Repair    •    Restores 24 health per second for 6 gold per second."
	elif ui.over_field() and g.land.mines.has(ui.cursor_cell()):
		message = (
			"Gold mine    •    %d gold remaining    •    Right-click with a cart to gather"
			% g.land.mines[ui.cursor_cell()]
		)
	label(20, 707, message, 16, WHITE)
	if hovered != "":
		var d = g.DATA[hovered]
		var need = g.requirement(0, hovered)
		var y = mouse.y - 48
		bar(662, y, 324, 106, NAVY, GOLD)
		label(679, y + 28, "%s   •   %d gold   •   %d s" % [hovered, d.cost, d.time], 17, GOLD, true)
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


func guide():
	buttons.clear()
	box(0, 0, 1280, 720, Color("07141dcc"))
	bar(205, 62, 870, 596, NAVY, GOLD)
	label(253, 125, "Field guide", 36, WHITE, true)
	label(253, 164, "You command the blue castle. Destroy the red castle to win.", 19, GOLD)
	var tips = [
		["Build your base", "Your cart hauls gold automatically. Place a Hall near your castle."],
		["Grow your army", "Use Train to queue troops. Farms feed 10 more units each."],
		["Take the field", "Drag over troops to select. Right-click ground to move or a foe to attack."],
		["Break defenses", "Pikes stop riders. Riders chase bows. Rams batter buildings."],
		["Expand", "Place depots near mines. Send carts to a mine with a right-click."],
		["Manage production", "Select a building to cancel the last unit or right-click to set a rally."],
		["Move the camera", "WASD, arrows or middle drag. Scroll to zoom. H returns home."],
		["Give orders", "Q then click to attack-move. X holds ground. F selects all fighters."],
		["Groups", "Shift-click adds to selection. Ctrl + 0–9 saves a group. Tap its number."],
		["Time", "Space pauses. Click the speed above the battlefield to change it."]
	]
	for i in tips.size():
		label(253, 212 + i * 37, tips[i][0], 16, MINT)
		label(435, 212 + i * 37, tips[i][1], 15, WHITE)
	button(527, 586, 226, 44, "Back", "help", false, true)


func results():
	buttons.clear()
	var paused = ui.state == "pause"
	box(0, 0, 1280, 720, Color("07141dcc"))
	bar(395, 105, 490, 533, NAVY, GOLD)
	crown(640, 186, 1.25)
	label(
		395,
		260,
		"Paused" if paused else "Victory" if ui.game.winner == 0 else "Defeat",
		42,
		WHITE,
		true,
		490
	)
	label(395, 302, "%s   •   %s" % [Land.TITLES[ui.map_id], DIFFICULTIES[ui.level]], 17, FAINT, false, 490)
	label(
		395,
		344,
		"%d gold hauled    •    %d foes defeated" % [ui.game.income[0], ui.game.kills[0]],
		17,
		GOLD,
		false,
		490
	)
	if paused:
		button(455, 378, 370, 48, "Resume", "pause", false, true)
	button(455, 448, 370, 45, "Restart" if paused else "Rematch", "start", false, not paused)
	button(455, 514, 370, 44, "Skirmish menu", "menu")
	button(455, 580, 175, 34, "Music on" if ui.sound.music else "Music off", "music")
	button(650, 580, 175, 34, "Sound on" if ui.sound.enabled else "Sound off", "sound")
