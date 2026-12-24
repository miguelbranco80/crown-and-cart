extends SceneTree
var app


func _initialize():
	call_deferred("run")


func button(pos, index = MOUSE_BUTTON_LEFT, down = true, shift = false):
	var e = InputEventMouseButton.new()
	e.position = pos
	e.pressed = down
	e.button_index = index
	e.shift_pressed = shift
	app._input(e)


func click(pos, index = MOUSE_BUTTON_LEFT):
	button(pos, index)
	button(pos, index, false)


func press(code, ctrl = false):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.ctrl_pressed = ctrl
	app._input(e)


func run():
	app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	await process_frame
	click(Vector2(1150, 680))
	assert(app.settings)
	click(Vector2(1050, 623))
	assert(app.settings and app.state == "menu")
	press(KEY_ESCAPE)
	assert(not app.settings)
	await process_frame
	await process_frame
	click(Vector2(1050, 623))
	assert(app.state == "battle")
	await process_frame
	await process_frame
	click(Vector2(1070, 314))
	assert(app.placing == "Hall")
	click(app.stage.project(app.stage.surface.world(Vector2(4, 17))))
	assert(app.game.gold[0] == 590)
	assert(app.selection()[0].kind == "Hall")
	for i in 82:
		app.tick_game()
	click(Vector2(1195, 263))
	await process_frame
	await process_frame
	click(Vector2(1070, 315))
	assert(app.selection()[0].queue == ["Pike"])
	button(Vector2(429, 366))
	button(Vector2(707, 646), MOUSE_BUTTON_LEFT, false)
	assert(app.selection().size() == 3)
	press(KEY_1, true)
	click(app.field.screen_pos(app.game.castles[0]))
	assert(app.selection()[0].kind == "Castle")
	press(KEY_1)
	assert(app.selection().size() == 3)
	press(KEY_Q)
	click(Vector2(865, 310))
	assert(app.selection()[0].mode == "march")
	press(KEY_SPACE)
	assert(app.state == "pause")
	click(Vector2(1070, 315))
	assert(app.selection()[0].kind == "Pike" or app.selection()[0].kind == "Bow")
	assert(app.hud.buttons.is_empty() and app.state == "pause")
	var tick = app.game.tick
	await process_frame
	assert(app.game.tick == tick)
	press(KEY_SPACE)
	click(Vector2(1140, 146))
	assert(app.camera.x > 26)
	press(KEY_H)
	assert(app.camera.x < 12)
	app.field.animate(.02)
	assert(app.stage.sightlines.active)
	press(KEY_F2)
	app.field.animate(.02)
	assert(not app.stage.sightlines.active)
	assert(app.photo and not app.hud.visible and app.stage.center == Vector2(640, 360))
	press(KEY_SPACE)
	tick = app.game.tick
	app._process(.23)
	assert(app.frozen and app.game.tick == tick)
	app.zoom = 3.55
	press(KEY_ESCAPE)
	assert(not app.photo and app.hud.visible and not app.frozen and app.zoom == 2.42)
	for i in [0, 1, 2]:
		press(KEY_F3)
		assert(app.quality == i)
	press(KEY_F1)
	assert(app.help)
	press(KEY_ESCAPE)
	assert(not app.help)
	app.game.winner = 0
	app.tick_game()
	assert(app.state == "over")
	await process_frame
	await process_frame
	click(Vector2(650, 470))
	assert(app.state == "battle" and app.game.winner == -1)
	print("Mouse, keyboard, grouping and rematch passed")
	quit()
