extends SceneTree
## Reproducible game footage. Record at 24 fps with --fixed-fps 24 and
## --write-movie build/showcase/game.png. Add -- --sample for stills.
## The settlement uses normal orders. Other scenes stage the starting
## units to demonstrate the renderer, then play the real simulation.
const FPS = 24
const Company = preload("res://engine/lord.gd")
const DEST = "res://build/showcase/"
const SECONDS = [2.5, 4.5, 3.5, 3.5, 3.5, 3.5, 4.5, 6.9166667]
var sample = "--sample" in OS.get_cmdline_user_args()
var app
var field
var stage
var game
var frames = 0
var part = 0
var elapsed = 0.
var blue
var start_ms = 0


func _initialize():
	call_deferred("run")


func run():
	if DisplayServer.get_name() == "headless":
		printerr("Use a rendering driver to record a movie.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DEST)
	app = load("res://main.tscn").instantiate()
	app.session.slot = DEST + "empty"
	app.session.preferences = DEST + "empty.cfg"
	root.add_child(app)
	app.sound.music = not sample
	app.sound.enabled = not sample
	app.set_process(false)
	app.set_process_input(false)
	app.set_quality(2)
	app.settings = false
	stage = app.stage
	field = app.field
	start_ms = Time.get_ticks_msec()
	for chapter in SECONDS.size():
		part = chapter
		elapsed = 0.
		blue = null
		print("Begin shot ", part, " frame ", frames, " after ", Time.get_ticks_msec() - start_ms, "ms")
		compose()
		var length = roundi(SECONDS[part] * FPS)
		for frame in length:
			var u = frame / float(length)
			if part == 0:
				app.cover.advance(1. / FPS)
			else:
				shoot(u, 1. / FPS)
			app.hud.queue_redraw()
			field.queue_redraw()
			if part == 7 and frame == length - 2:
				app.sound.silence()
			if sample:
				if frame in [2, length / 2, length - 2] or (part == 7 and frame in [22, 99, 132]):
					await process_frame
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(DEST + "scene%d-%03d.png" % [part, frame])
			else:
				await process_frame
			frames += 1
	print("Recorded ", frames, " frames in ", Time.get_ticks_msec() - start_ms, " ms")
	quit()


func look(pos, zoom, yaw, pitch):
	app.camera = pos
	app.zoom = zoom
	stage.yaw = yaw
	stage.pitch = pitch
	app.align_camera()


func compose():
	if part == 0:
		return
	app.map_id = [0, 0, 0, 3, 2, 1, 0, 0][part]
	app.level = 1
	stage.sky.mode = 2 if part == 7 else 1
	stage.climate.mode = 2 if part in [5, 6] else 1
	app.start()
	app.photo_mode(part != 2)
	app.selected.clear()
	app.notice_time = 0.
	game = app.game
	match part:
		1:
			game.build(0, "Hall", Vector2i(4, 17))
			game.build(0, "Farm", Vector2i(8, 15))
			app.sound.play("build", -14.)
			look(Vector2(5.6, 16.), 1.29, -.65, .656)
		2:
			blue = Company.new(1, 0)
			var enabled = app.sound.enabled
			app.sound.enabled = false
			for i in 842:
				blue.think(game)
				app.tick_game()
			app.sound.enabled = enabled
			app.sound.urgency = 0.
			field.clock = game.tick * .1
			app.tab = "Train"
			app.notice_time = 0.
			look(Vector2(9.4, 18.9), .736, .498, .72)
		3:
			for i in 5:
				var mount = game.spawn("Rider", 0, Vector2i(15 + i % 2, 17 + i))
				game.order([mount], "move", Vector2i(40, 17 + i))
			look(Vector2(16., 19.), 1.63, .96, .549)
			app.sound.play("horse", -12.)
		4:
			for j in 4:
				var soldier = game.spawn(
					"Rider" if j == 1 else "Pike" if j == 2 else "Bow", 0, Vector2i(20 + j, 11)
				)
				game.order([soldier], "move", Vector2i(29 + j, 7))
			look(Vector2(22.1, 11.6), 1., .77, .594)
		5:
			for side in 2:
				for j in 6:
					var p = Vector2i(24 + j % 2 if side == 0 else 35 - j % 2, 18 + j / 2)
					var u = game.spawn("Rider" if j == 0 else "Bow" if j % 2 == 0 else "Pike", side, p)
					game.order([u], "march", Vector2i(38 if side == 0 else 21, 18 + j / 2))
			look(Vector2(29.5, 18.83), .865, -.2, .758)
		6:
			for side in 2:
				for j in 12:
					var p = Vector2i(26 - j % 3 if side == 0 else 33 + j % 3, 18 + j / 3)
					var kind = "Rider" if j in [3, 6] else "Bow" if j % 3 == 2 else "Pike"
					var u = game.spawn(kind, side, p)
					game.order([u], "march", Vector2i(40 if side == 0 else 19, 18 + j / 3))
			look(Vector2(29.5, 18.7), 1.05, .63, .731)
		7:
			var fort = game.castles[1]
			var ram = game.spawn("Ram", 0, Vector2i(50, 22))
			var second = game.spawn("Ram", 0, Vector2i(52, 22))
			ram.cool = .26
			second.cool = .77
			var stone = game.spawn("Onager", 0, Vector2i(49, 26))
			var other = game.spawn("Onager", 0, Vector2i(51, 27))
			stone.cool = .64
			other.cool = 1.5
			game.order([ram, second, stone, other], "attack", null, fort.id)
			fort.hp = 642.
			game.spawn("Rider", 0, Vector2i(48, 20))
			for i in 3:
				game.spawn("Pike", 0, Vector2i(48, 21 + i))
				game.spawn("Pike", 1, Vector2i(49, 22 + i))
				game.spawn("Bow", 0, Vector2i(48 + i, 24))
			look(Vector2(50., 21.65), .903, -.672, .628)
	field.sight()
	field.blend = 1.
	field.animate(0.)


func shoot(u, dt):
	if app.state == "over":
		if app.finale > 0.:
			app.watch_fall(dt)
		return
	var e = smoothstep(0., 1., u)
	match part:
		1:
			look(
				Vector2(5.6, 16.).lerp(Vector2(6.33, 16.617), u),
				1.33 - .08 * e,
				-.64 + .32 * u,
				.68 - .071 * e
			)
		2:
			look(Vector2(9.4, 18.99), .74 + .055 * u, .46 + .143 * u, .699)
		3:
			var x = 15.7 + 3.8 * u * SECONDS[part]
			look(Vector2(x, 18.2), 1.38 + .194 * e, .823 - .49 * u, .543 - .03 * e)
		4:
			look(
				Vector2(22.1, 11.62).lerp(Vector2(26.9, 8.96), u),
				1.055 + .106 * u,
				.76 - .215 * u,
				.581 + .094 * e
			)
		5:
			look(Vector2(29.4, 18.83), .948 + .155 * e, -.326 + .442 * u, .781 - .151 * u)
		6:
			look(Vector2(29.47, 18.86), 1.051 + .164 * e, .63 - .42 * u, .731 - .091 * u)
		7:
			look(
				Vector2(50., 21.65).lerp(Vector2(50.38, 20.21), e),
				.901 + .133 * e,
				-.672 + .567 * u,
				.623 - .066 * u
			)
	var delta = dt * (2. if part == 1 else 1.)
	elapsed += delta
	while elapsed >= .1 - .000001 and app.state == "battle":
		elapsed -= .1
		if blue:
			blue.think(game)
		app.tick_game()
		if app.state == "over":
			print("Final blow at frame ", frames)
			return
	field.blend = maxf(elapsed * 10., 0.)
	app.notice_time -= delta
	field.animate(delta)
