extends SceneTree


func _initialize():
	call_deferred("run")


func run():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.sound.silence()
	a.start()
	var ptr = a.pointer
	var g = a.game
	var screen = Vector2(743, 232)
	var cart = g.find(0, "Cart")[0]
	var mine = g.land.mines.keys()[0]
	var enemy = g.castles[1]
	var mini = a.MAP.position + (enemy.pos + Vector2.ONE * .5) * 4.
	var vein = a.MAP.position + (Vector2(mine) + Vector2.ONE * .5) * 4.
	assert(ptr.which(a, mini) == ptr.POINT)
	a.ore = mine
	assert(ptr.which(a, screen) == ptr.GOLD and ptr.which(a, vein) == ptr.GOLD)
	a.issue(Vector2(mine), null, true)
	assert(g.castles[0].rally == mine)
	a.ore = null
	a.action("army")
	assert(ptr.which(a, screen) == ptr.MOVE and ptr.which(a, mini) == ptr.ATTACK)
	assert(ptr.which(a, vein) == ptr.MARCH)
	a.hover = enemy.id
	assert(ptr.which(a, screen) == ptr.ATTACK)
	a.issue(enemy.pos, null, true)
	assert(a.selection().all(func(u): return u.mode == "attack" and u.target == enemy.id))
	a.selected = [cart.id]
	assert(ptr.which(a, mini) == ptr.BLOCKED)
	a.issue(enemy.pos, null, true)
	assert(a.notice.contains("cannot fight") and cart.mode == "harvest")
	a.action("march")
	assert(not a.marching)
	a.hover = cart.id
	assert(ptr.which(a, screen) == ptr.GOLD)
	a.selected.clear()
	assert(ptr.which(a, screen) == ptr.SELECT)
	a.action("army")
	a.action("march")
	assert(ptr.which(a, mini) == ptr.MARCH)
	a.marching = false
	var hall = g.spawn("Hall", 0, Vector2i(4, 17))
	a.selected = [hall.id]
	assert(ptr.which(a, mini) == ptr.FLAG)
	a.issue(enemy.pos, null, true)
	assert(hall.rally == g.land.nearest(Vector2i(enemy.pos)))
	a.help = true
	assert(ptr.which(a, mini) == ptr.POINT)
	a.help = false
	a.photo_mode(true)
	assert(ptr.which(a, mini) == ptr.POINT)
	print("Cursor, rally, cart, mine, minimap, attack and photo mode passed")
	quit()
