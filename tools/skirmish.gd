extends SceneTree
## Complete Three Fords skirmish. Blue buys from the normal economy and gives
## three army orders. Red uses the standard Knight AI. See README.md to record.
const FPS = 24.
const DEST = "res://build/skirmish/"
const SITES = {
	"Hall": Vector2i(4, 17), "Stable": Vector2i(8, 14), "Works": Vector2i(4, 21), "Farm": Vector2i(11, 25)
}
# Earliest tick for each purchase. Keep waiting if the carts are still out.
const OPENING = [
	[20, "Hall"],
	[40, "Cart"],
	[80, "Cart"],
	[110, "Stable"],
	[180, "Pike"],
	[210, "Works"],
	[260, "Bow"],
	[290, "Pike"],
	[320, "Farm"],
	[340, "Onager"],
	[400, "Pike"],
	[430, "Rider"],
	[480, "Ram"],
	[500, "Bow"],
	[540, "Pike"],
	[585, "Ram"],
	[610, "Bow"],
	[655, "Rider"],
	[700, "Ram"],
	[760, "Pike"],
	[800, "Bow"]
]
const BOARD = [  # tick, center x, center y, zoom, yaw, pitch
	[0, 9.1, 18.7, .92, .48, .70],
	[110, 8.6, 18.1, .81, .416, .73],
	[270, 8.3, 17.9, .71, .34, .75],
	[390, 8.3, 19.3, .64, .29, .79],
	[545, 8.3, 19.3, .66, .21, .78],
	[720, 7.6, 19.38, .705, .31, .72],
	[830, 8.43, 19.24, .738, .35, .71],
	[875, 13.9, 19.62, .68, .28, .75],
	[925, 21.2, 19.58, .68, .21, .77],
	[992, 26.2, 19.48, .766, .20, .7],
	[1027, 28.6, 19.25, .882, .28, .675],
	[1116, 28.8, 19.56, 1.044, .46, .651],
	[1155, 30.13, 19.73, .938, .54, .701],
	[1218, 37.56, 19.63, .71, .353, .731],
	[1272, 43.9, 19.26, .773, .185, .725],
	[1334, 47.45, 18.81, .807, -.241, .678],
	[1410, 49.27, 18.59, .891, -.39, .638],
	[1464, 49.61, 18.27, 1.001, -.47, .602]
]
var app
var frame = 0
var purchase = 0
var sample = false
var fast = false
var next_note = [
	0,
	33,
	102,
	198,
	263,
	400,
	469,
	545,
	627,
	770,
	863,
	913,
	957,
	1034,
	1088,
	1129,
	1179,
	1248,
	1276,
	1345,
	1420,
	1463
]


func issue_orders():
	var tick = app.game.tick
	if tick % 5 == 0 and purchase < OPENING.size() and tick >= OPENING[purchase][0]:
		if buy(OPENING[purchase][1]):
			purchase += 1
	match tick:
		850:
			dispatch(Vector2(25, 20), true, 1)
		1170:
			dispatch(Vector2(48, 19), true)
		1330:
			dispatch(app.game.castles[1].pos, false)


func dispatch(destination, march, formation = 0):
	app.action("army")
	app.formation = formation
	app.marching = march
	app.issue(destination, null, true)


func buy(kind):
	var game = app.game
	if game.requirement(0, kind) != "":
		return false
	if kind in SITES:
		if game.build(0, kind, SITES[kind]) != "":
			return false
		app.tab = "Build"
		app.selected = [game.serial]
		app.sound.play("build", -14.)
		app.say("Building " + kind, 2.5)
	else:
		var before = game.gold[0]
		app.tab = "Train"
		app.action(kind)
		if before == game.gold[0]:
			return false
	print("At ", game.tick, " ordered ", kind, " balance ", game.gold[0])
	return true


func _initialize():
	call_deferred("record")


func look(t):
	var i = 0
	while i + 2 < BOARD.size() and BOARD[i + 1][0] <= t:
		i += 1
	var f = clampf((t - BOARD[i][0]) / float(BOARD[i + 1][0] - BOARD[i][0]), 0., 1.)
	var values = []
	for j in range(1, 6):
		var p = BOARD[i][j]
		var v = BOARD[i + 1][j]
		var y = BOARD[maxi(0, i - 1)][j]
		var x = BOARD[mini(i + 2, BOARD.size() - 1)][j]
		values.append(
			clampf(
				cubic_interpolate(float(p), float(v), float(y), float(x), f),
				minf(p, v) - .08,
				maxf(p, v) + .08
			)
		)
	app.camera = Vector2(values[0], values[1])
	app.zoom = values[2]
	app.stage.yaw = values[3]
	app.stage.pitch = values[4]
	app.align_camera()


func snap(name):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var code = root.get_texture().get_image().save_png(DEST + name + ".png")
	if code != OK:
		push_error("Could not write %s: %s" % [name, error_string(code)])


func record():
	sample = "--sample" in OS.get_cmdline_user_args()
	fast = DisplayServer.get_name() == "headless"
	DirAccess.make_dir_recursive_absolute(DEST)
	var start_msec = Time.get_ticks_msec()
	app = load("res://main.tscn").instantiate()
	app.session.preferences = DEST + "blank.cfg"
	app.session.slot = DEST + "blank.ccsav"
	root.add_child(app)
	app.set_process(false)
	app.set_process_input(false)
	app.set_quality(2)
	app.stage.sky.mode = 0
	app.stage.climate.mode = 0
	app.level = 1
	app.map_id = 0
	app.start()
	if sample or fast:
		app.sound.silence()
	app.speed = 2.
	while app.game.winner < 0 and app.game.tick < 1890:
		var ticks = frame * 40. / FPS
		while app.game.tick < int(ticks) and app.game.winner < 0:
			issue_orders()
			app.tick_game()
		if app.game.winner >= 0:
			break
		if frame % 60 == 0:
			print(
				"Frame ",
				frame,
				" tick ",
				app.game.tick,
				" gold ",
				app.game.gold,
				" kills ",
				app.game.kills,
				" elapsed ",
				Time.get_ticks_msec() - start_msec
			)
		look(ticks)
		app.notice_time -= 4. / FPS
		app.field.blend = fposmod(ticks, 1.)
		app.hud.clock = frame / FPS
		app.field.animate(4. / FPS)
		app.field.queue_redraw()
		app.hud.queue_redraw()
		if not fast:
			if sample:
				if not next_note.is_empty() and app.game.tick >= next_note.front():
					var stamp = next_note.pop_front()
					await snap("sample-%04d" % stamp)
			else:
				await process_frame
		frame += 1
	print(
		"Result at ",
		frame,
		" frame, ",
		app.game.tick,
		" ticks. Winner ",
		app.game.winner,
		" kills ",
		app.game.kills,
		" raids ",
		app.lord.raids,
		" income ",
		app.game.income
	)
	if app.game.winner != 0 or app.game.tick != 1465:
		quit(1)
		return
	var count = 0
	while app.finale > 0. and count < 80:
		app.watch_fall(1. / FPS)
		count += 1
		app.hud.queue_redraw()
		if not fast:
			if sample:
				if count in [11, 38, 57]:
					await snap("fall-%d" % count)
			else:
				await process_frame
	if not fast:
		if sample:
			await snap("end")
		else:
			for i in 55:
				if i == 52:
					app.sound.silence()
				await process_frame
	quit()
