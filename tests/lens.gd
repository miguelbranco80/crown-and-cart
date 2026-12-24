extends SceneTree
const Battle = preload("res://main.tscn")


func _initialize():
	call_deferred("test")


func key(app, code):
	var event = InputEventKey.new()
	event.pressed = true
	event.keycode = code
	app.key_input(event)


func test():
	var app = Battle.instantiate()
	root.add_child(app)
	app.set_process(false)
	app.map_id = 1
	app.start()
	var stage = app.stage
	var cam = stage.cam
	var pitch = stage.pitch
	var previous = app.selection()[0].id
	key(app, KEY_P)
	assert(stage.lens == null)
	key(app, KEY_F2)
	key(app, KEY_SPACE)
	key(app, KEY_P)
	assert(app.photo and app.frozen and stage.lens != null)
	assert(cam.projection == Camera3D.PROJECTION_PERSPECTIVE and cam.environment.fog_enabled)
	var checked = 0
	for view in [Vector2(8., 20.), Vector2(28., 18.), Vector2(30., 10.), Vector2(59., 39.)]:
		app.camera = view
		for zoom in [.55, 1.12, 3.65]:
			app.zoom = zoom
			for angle in [.06, .19, .9]:
				stage.pitch = angle
				for rot in range(8):
					stage.yaw = TAU * rot / 8.
					app.align_camera()
					var p = cam.position
					assert(p.y >= stage.surface.height(Vector2(p.x, p.z)) + .5)
					var target = stage.surface.world(view)
					target.y = maxf(stage.surface.BANK, target.y) + .82
					assert(stage.project(target).distance_to(Vector2(640, 360)) < .002)
					assert(stage.on_stage(target, .5))
					assert(not stage.on_stage(p + cam.basis.z * 10., .62))
					for offset in [Vector3(.4, .3, .2), Vector3(-.75, .3, -.34)]:
						var error = stage.project(target + offset).distance_to(
							cam.unproject_position(target + offset)
						)
						assert(error < .007, str(view, " ", error))
						checked += 1
	app._process(.12)
	assert(app.game.tick == 0 and app.selection()[0].id == previous)
	key(app, KEY_P)
	assert(cam.projection == Camera3D.PROJECTION_ORTHOGONAL and not cam.environment.fog_enabled)
	assert(stage.lens == null and stage.pitch == pitch and app.photo and app.frozen)
	key(app, KEY_P)
	key(app, KEY_ESCAPE)
	assert(not app.photo and not app.frozen and app.zoom <= 2.42)
	assert(stage.lens == null and app.stage.center == Vector2(500, 365))
	app._process(.15)
	assert(app.game.tick > 0 and app.selection()[0].id == previous)
	key(app, KEY_F2)
	key(app, KEY_P)
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(app.state == "pause" and not app.photo and not stage.lens)
	print(checked, " perspective projections, terrain clearance, focus loss and lens exit passed")
	quit()
