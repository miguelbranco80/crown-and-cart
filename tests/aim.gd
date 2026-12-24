extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var g = app.game
	var cart = g.find(0, "Cart")[0]
	var mines = g.land.mines
	var right = InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.pressed = true
	for yaw in [.1, .88, -.75, 3.44]:
		for pitch in [.49, .84, 1.1]:
			app.stage.yaw = yaw
			app.stage.pitch = pitch
			for tile in mines:
				app.selected = [cart.id]
				app.camera = Vector2(tile)
				app.align_camera()
				right.position = app.stage.project(app.stage.surface.world(tile, 1.04))
				app._input(right)
				assert(cart.mine == tile, str(tile, yaw, pitch))
				app.selected = [g.castles[0].id]
				right.position = app.MAP.position + (Vector2(tile) + Vector2(.5, .5)) * 4.
				app._input(right)
				assert(g.castles[0].rally == tile)
	app.selected.clear()
	app.action("army")
	right.position = app.MAP.position + (g.castles[1].pos + Vector2(.5, .5)) * 4.
	app._input(right)
	for u in app.selection():
		assert(u.target == g.castles[1].id)
	var pick = InputEventMouseButton.new()
	app.stage.pitch = .68
	app.stage.yaw = .46
	app.center_base()
	pick.position = app.field.screen_pos(g.find(0, "Pike")[0])
	pick.double_click = true
	pick.pressed = true
	pick.button_index = MOUSE_BUTTON_LEFT
	app._input(pick)
	assert(app.selection().size() == 2)
	g.order(app.selection(), "harvest")
	assert(app.selection()[0].mode == "attack")
	right.shift_pressed = true
	right.position = app.MAP.position + (Vector2(17, 19) + Vector2(.5, .5)) * 4.
	app._input(right)
	assert(app.field.route().size() == 3)
	assert(app.field.route().back() == Vector2(17, 19))
	app.action("hold")
	assert(app.field.route().is_empty())
	print("Ore clicks at twelve angles, minimap mines and attacks, double-click same type passed")
	quit()
