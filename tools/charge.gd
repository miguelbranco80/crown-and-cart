extends SceneTree
## Tracking shot, filmed at the same scale as the P lens in photo mode.
## Riders are deployed by the camera script, then follow ordinary move
## orders through The Long March. Use a fixed 24 FPS movie writer.
const OUT = "res://build/showcase/"
const FPS = 24
const DURATION = 5.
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
	app.map_id = 3
	app.stage.sky.mode = 1
	app.stage.climate.mode = 1
	app.start()
	app.photo_mode(true)
	app.stage.perspective(true)
	var field = app.field
	var army = []
	for i in 5:
		var u = app.game.spawn("Rider", 0, Vector2i(13 - abs(2 - i), 17 + i))
		army.append(u)
		app.game.order([u], "move", Vector2i(39, 17 + i))
	field.sight()
	for step in 7:
		app.tick_game()
		field.blend = 1.
		field.animate(.1)
	var t = 0.
	for frame in int(FPS * DURATION):
		t += 1. / FPS
		while t >= .1 - .000001:
			t -= .1
			app.tick_game()
		field.blend = maxf(.0, t * 10.)
		var u = frame / (FPS * DURATION)
		var swing = smoothstep(.0, 1., u)
		app.camera = field.interpolated(army[2]) + Vector2(-.52 + .39 * swing, .34)
		app.zoom = 2.35 + .43 * sin(u * PI) - .636 * swing
		app.stage.yaw = 1.19 - 1.401 * swing
		app.stage.pitch = .105 + .136 * swing
		app.align_camera()
		field.animate(1. / FPS)
		if sample:
			if frame in [1, 28, 48, 69, 87, 108, 118]:
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OUT + "riders-%03d.png" % frame)
				print("Captured ", frame)
		else:
			await process_frame
	assert(army[2].pos.x > 31.)
	print("Five riders crossed the wheat field")
	quit()
