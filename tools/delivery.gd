extends SceneTree
## A continuous, normal-speed tracking shot of the first gold run from a
## fresh Three Fords skirmish. Use --fixed-fps 24 and --write-movie.
const FPS = 24
const OUT = "res://build/showcase/"
var sample = "--sample" in OS.get_cmdline_user_args()


func _initialize():
	call_deferred("run")


func run():
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	var app = load("res://main.tscn").instantiate()
	app.session.slot = OUT + "empty"
	app.session.preferences = OUT + "empty.cfg"
	root.add_child(app)
	app.sound.silence()
	app.set_process(false)
	app.set_process_input(false)
	app.set_quality(2)
	app.stage.sky.mode = 1
	app.start()
	app.photo_mode(true)
	var field = app.field
	var t = 0.
	for frame in FPS * 8:
		t += 1. / FPS
		while t >= .1 - .000001:
			t -= .1
			app.tick_game()
		var now = frame / float(FPS)
		var move_out = smoothstep(0., 1.32, now)
		var return_trip = smoothstep(4.1, 6.1, now)
		var ride_back = smoothstep(6.5, 8., now)
		var to_mine = move_out - return_trip + .76 * ride_back
		app.camera = (
			Vector2(11.61, 18.09).lerp(Vector2(12.071, 15.47), to_mine)
			+ return_trip * Vector2(-.39, 1.01)
			- ride_back * Vector2(-.39, 1.01)
		)
		app.zoom = 1.53 + smoothstep(0., 3.5, now) * 1.13 - .42 * return_trip - .61 * ride_back
		app.stage.yaw = 1.41 - 1.09 * smoothstep(-1., 4.7, now) + .91 * smoothstep(4., 7.5, now)
		app.stage.pitch = .626 - .1 * move_out + .063 * return_trip
		app.align_camera()
		field.blend = maxf(t * 10., 0.)
		field.animate(1. / FPS)
		if sample:
			if frame in [2, 27, 71, 114, 130, 142, 148, 163, 190]:
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OUT + "trip-%03d.png" % frame)
		else:
			await process_frame
	assert(app.game.income[0] == 75)
	print("One delivery in ", app.game.tick, " simulation steps")
	quit()
