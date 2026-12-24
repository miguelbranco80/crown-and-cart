extends SceneTree


func _initialize():
	call_deferred("run")


func run():
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.start()
	var g = app.game
	var view = app.stage.company
	var fx = app.stage.effects
	var castle = g.castles[0]
	castle.hp -= 108
	app.action("repair")
	assert(castle.repairing)
	var flashed = false
	for i in 48:
		app.tick_game()
		app.field.animate(.1)
		if fx.particles.any(func(p): return p.kind == "glint"):
			flashed = true
	assert(flashed and castle.hp == g.DATA.Castle.hp and not castle.repairing)
	var tower = g.spawn("Tower", 0, Vector2i(4, 21))
	tower.hp = 96.
	g.repair(tower)
	app.field.animate(.3)
	assert(fx.fire.count > 0 and view.actors.has(tower.id))
	g.sell(tower)
	app.field.animate(.1)
	assert(not view.actors.has(tower.id))
	print("Repair sparks, fire, full recovery and sale passed")
	quit()
