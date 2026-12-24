extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var g = app.game
	var view = app.stage.company
	var stable = g.spawn("Stable", 0, Vector2i(7, 26))
	var forge = g.spawn("Works", 0, Vector2i(4, 23), true)
	app.field.sight()
	app.field.animate(.0)
	var pony = view.actors[stable.id].get_child(0)
	var head = pony.transform
	var anvil = view.actors[forge.id].get_child(1)
	var smith = view.actors[forge.id].get_child(0)
	var skip = view.mines[Vector2i(13, 15)].get_child(0)
	assert(not anvil.visible and not smith.visible and not skip.visible)
	var moved = false
	for i in 125:
		app.tick_game()
		app.field.blend = 1.
		app.field.animate(.1)
		if skip.visible and skip.position.z > .78:
			moved = true
		if i == 54:
			assert(not skip.visible)
	assert(moved and pony.transform != head)
	assert(smith.visible and not anvil.visible)
	assert(g.train(0, "Ram") == "")
	var hits = 0
	for i in 24:
		app.tick_game()
		app.field.animate(.1)
		if app.stage.effects.particles.any(func(p): return p.kind == "spark" and p.at.x < 5):
			hits += 1
	assert(hits > 0 and anvil.visible)
	var pose = smith.get_child(0).transform
	app.field.animate(.0)
	assert(pose == smith.get_child(0).transform)
	g.cancel(forge)
	app.field.animate(.1)
	assert(not anvil.visible)
	app.camera = Vector2(50, 23)
	app.align_camera()
	app.field.animate(.01)
	assert(not view.actors[stable.id].visible)
	for mine in view.mines.values():
		assert(not mine.get_child(1).visible)
	print("Work at the mine, forge and stable follows activity, visibility and animation time")
	quit()
