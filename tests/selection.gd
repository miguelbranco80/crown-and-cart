extends SceneTree


func _initialize():
	call_deferred("test")


func key(app, code, ctrl = false):
	var e = InputEventKey.new()
	e.keycode = code
	e.ctrl_pressed = ctrl
	e.pressed = true
	app._input(e)


func test():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var g = a.game
	for kind in ["Ram", "Onager", "Rider"]:
		g.spawn(kind, 0, Vector2i(20, 22))
	a.action("army")
	a.selected.append(g.find(0, "Cart")[0].id)
	a.hud.queue_redraw()
	await process_frame
	await process_frame
	var slots = a.hud.buttons.filter(func(b): return b[1].begins_with("filter_"))
	assert(slots.size() == 6 and slots[-1][0].end.x <= 1260)
	var press = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = slots[0][0].get_center()
	press.pressed = true
	a._input(press)
	assert(a.selection().size() == 2 and a.selection()[0].kind == "Pike")
	a.action("army")
	a.action("filter_Pike", true)
	assert(a.selection().size() == 4 and not a.selection().any(func(u): return u.kind == "Pike"))
	key(a, KEY_3, true)
	a.camera = Vector2(45, 30)
	key(a, KEY_3)
	assert(a.camera.x == 45)
	key(a, KEY_3)
	assert(a.camera.x < 21 and a.stage.aim == a.camera)
	a.warn(g.castles[1], "Invalid")
	assert(a.distress == null)
	g.spawn("Ram", 1, Vector2i(5, 20))
	a.tick_game()
	assert(a.distress == g.castles[0].pos)
	key(a, KEY_V)
	assert(a.camera == g.castles[0].pos)
	a.photo_mode(true)
	var old = a.selected.duplicate()
	press.position = a.field.screen_pos(g.castles[0])
	press.double_click = true
	a._input(press)
	assert(a.selected == old)
	print("Roster clicks, shift filtering, camera groups, distress call and photo selection lock passed")
	quit()
