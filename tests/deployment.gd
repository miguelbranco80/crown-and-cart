extends SceneTree
var app


func _initialize():
	call_deferred("test")


func key(code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	app._input(e)


func mouse(screen, down = true, shift = false):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = down
	e.position = screen
	e.shift_pressed = shift
	app._input(e)


func test():
	app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	app.session.slot = "user://deployment-test.ccsav"
	var g = app.game
	g.spawn("Rider", 0, Vector2i(14, 20))
	g.spawn("Onager", 0, Vector2i(13, 17))
	app.action("army")
	app.camera = Vector2(16, 21)
	app.align_camera()
	var spot = app.stage.project(app.stage.surface.world(Vector2(17, 20)))
	mouse(spot)
	assert(app.deployment != null)
	key(KEY_T)
	var motion = InputEventMouseMotion.new()
	motion.position = spot + Vector2(84, 56)
	app._input(motion)
	key(KEY_T)
	var team = app.selection()
	var layout = app.deployment.layout
	assert(layout.slots.size() == team.size() and app.formation == 2)
	assert(layout.facing.is_equal_approx(app.stage.plane_delta(Vector2(84, 56)).normalized()))
	app.field.animate(.04)
	assert(app.stage.markers.rings.count >= team.size() * 2)
	app.hud.queue_redraw()
	app.field.queue_redraw()
	await process_frame
	await process_frame
	assert(app.hud.buttons.filter(func(b): return b[1].begins_with("shape")).size() == 3)
	mouse(motion.position, false)
	assert(app.deployment == null)
	for u in team:
		assert(u.goal == layout.slots[u.id] and u.heading == layout.facing and u.mode == "move")
	mouse(spot, true, true)
	key(KEY_ESCAPE)
	mouse(spot, false)
	assert(app.deployment == null and app.state == "battle" and team[0].orders.is_empty())
	mouse(spot, true, true)
	mouse(spot, false)
	assert(team[0].orders.size() == 1)
	app.action("save")
	app.formation = 0
	app.session.restore(app, app.session.stored)
	assert(app.formation == 2)
	mouse(spot)
	app.action("pause")
	assert(app.deployment == null)
	DirAccess.remove_absolute(app.session.slot)
	print("Right drag, live preview, T, orientation, route, cancellation and saved shape passed")
	quit()
