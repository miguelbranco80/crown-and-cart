extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var stage = app.stage
	var sky = stage.sky
	var field = app.field
	var daytime = stage.sun.light_energy
	assert(sky.dusk == 0. and daytime > .7)
	field.clock = 150.
	field.animate(.0)
	assert(sky.dusk > .99 and stage.sun.light_energy < daytime)
	assert(sky.lamps.any(func(n): return n.visible))
	assert(sky.lamps.filter(func(n): return n.visible).size() == 1)
	app.action("sky1")
	assert(sky.dusk == 0. and not sky.lamps.any(func(n): return n.visible))
	assert(is_equal_approx(daytime, stage.sun.light_energy))
	app.action("sky2")
	field.clock = 0.
	field.animate(.0)
	assert(sky.dusk == 1.)
	app.set_quality(0)
	field.animate(.0)
	assert(not sky.lamps.any(func(n): return n.visible))
	assert(app.game.tick == 0 and app.game.income[0] == 0)
	print("Time of day, fixed lighting, unseen camps and light budget passed")
	quit()
