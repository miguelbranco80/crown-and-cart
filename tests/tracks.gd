extends SceneTree


func _initialize():
	call_deferred("test")


func test():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.map_id = 1
	app.start()
	var traces = app.stage.effects.tracks
	var cart = app.game.find(0, "Cart")[0]
	var unit = app.game.spawn("Rider", 0, Vector2i(13, 19))
	var agent = app.game.find(1, "Cart")[0]
	app.game.order([unit], "move", Vector2i(17, 19))
	for i in 14:
		app.tick_game()
		app.field.blend = 1.
		app.field.animate(.1)
	assert(traces.origins.has(cart.id) and not traces.origins.has(agent.id))
	assert(traces.batch.count >= 13 and traces.snow)
	assert(traces.prints.any(func(p): return p[3].r == 1.))
	assert(traces.prints.any(func(p): return p[3].g == 1.))
	var count = traces.batch.count
	app.field.animate(0.)
	assert(count == traces.batch.count)
	app.field.clock += 15
	traces.update(app.field)
	assert(traces.prints.is_empty())
	print("Cart grooves and hoofprints respect distance, fog, pause and thaw")
	quit()
