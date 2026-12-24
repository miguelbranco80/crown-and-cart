extends SceneTree
const FILE = "user://session-test.ccsav"


func _initialize():
	call_deferred("test")


func key(app, code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	app._input(e)


func test():
	var app = load("res://main.tscn").instantiate()
	app.session.slot = FILE
	root.add_child(app)
	app.set_process(false)
	app.action("map2")
	app.action("level2")
	app.start()
	for i in 109:
		app.tick_game()
	app.action("army")
	app.camera = Vector2(24, 12)
	app.stage.pitch = .62
	app.stage.yaw = 1.623
	app.zoom = 1.65
	app.action("Train")
	app.groups[KEY_1] = app.selected.duplicate()
	app.field.explored[Vector2i(28, 8)] = true
	key(app, KEY_F5)
	assert(app.session.stored.tick == 109)
	for i in 27:
		app.tick_game()
	key(app, KEY_F9)
	assert(app.state == "pause" and app.confirm == "load")
	key(app, KEY_ESCAPE)
	assert(app.game.tick == 136 and app.confirm == "" and app.state == "pause")
	app.action("menu")
	key(app, KEY_ENTER)
	app.action("map0")
	app.action("level0")
	assert(app.state == "menu")
	app.session.read_options(app)
	app.action("load")
	assert(app.state == "battle" and app.game.tick == 109)
	assert(app.level == 2 and app.map_id == 2 and app.tab == "Train")
	assert(app.stage.surface.land.index == app.map_id)
	assert(app.stage.aim == Vector2(24, 12) and is_equal_approx(app.stage.yaw, 1.623))
	assert(is_equal_approx(app.zoom, 1.65) and is_equal_approx(app.stage.pitch, .62))
	assert(app.groups[KEY_1] == app.selected and app.selected.size() == 3)
	assert(app.field.explored.has(Vector2i(28, 8)))
	app.tick_game()
	key(app, KEY_F9)
	key(app, KEY_ENTER)
	assert(app.game.tick == 109)
	DirAccess.remove_absolute(FILE)
	print("Save shortcuts, cancel, confirmation, selections, map, camera and exploration passed")
	quit()
