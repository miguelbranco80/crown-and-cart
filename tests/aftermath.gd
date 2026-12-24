extends SceneTree


func _initialize():
	call_deferred("run")


func run():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.sound.silence()
	a.start()
	var view = a.field
	var ground = a.stage.surface
	var fx = a.stage.effects
	var debris = fx.aftermath
	var game = a.game
	var victim = Vector2(11, 18)
	var unchanged = game.land.occupied.duplicate()
	var before = a.stage.pasture.wear_map.get_data()
	fx.impact({aim = victim, from = Vector2(16., 17.), target_kind = "Pike"})
	view.animate(.02)
	assert(debris.sites.size() == 1 and debris.rock.count == 13)
	var site = debris.sites.front()
	assert(debris.scars.count == 1 and debris.wood.count == 0)
	assert(a.stage.pasture.wear_map.get_data() != before)
	for item in site.pieces:
		assert(item.path.size() == 3)
		for arc in item.path:
			var middle = debris.position(item, arc[2] + arc[3] * .5)
			assert(middle.y > arc[0].lerp(arc[1], .5).y)
			assert(debris.position(item, arc[2] + arc[3]).distance_to(arc[1]) < .0001)
		var rest = debris.position(item, 6.)
		assert(rest == item.end and item.basis.is_finite())
		var altitude = rest.y - ground.height(Vector2(rest.x, rest.z))
		assert(altitude > 0 and altitude < .085)
	view.animate(.0)
	assert(site.age == .02)
	var sight = view.visible_cells
	view.visible_cells = {}
	view.animate(.1)
	assert(
		debris.scars.count == 0 and debris.rock.count == 0 and a.stage.pasture.wear_map.get_data() == before
	)
	view.visible_cells = sight
	view.animate(.1)
	assert(debris.scars.count == 1)
	debris.strike(ground.world(Vector2(29.5, 19.5), .25), false)
	assert(debris.sites.back().planks)
	assert(debris.sites.back().pieces.any(func(bit): return bit.wood))
	debris.strike(ground.world(Vector2(31.4, 23.5)), false)
	assert(debris.sites.size() == 2, "Open water can't hold rubble")
	for i in 40:
		debris.strike(ground.world(Vector2(13, 19), 1.), true, true)
	assert(debris.sites.size() == debris.MAX_SITES)
	view.animate(.07)
	assert(debris.wood.count > 0 and debris.rock.count > 0)
	debris.update(view, 41., fx.contacts)
	assert(debris.sites.is_empty() and debris.rock.count == 0 and debris.wood.count == 0)
	assert(game.land.occupied == unchanged and a.stage.pasture.wear_map.get_data() == before)
	print("Impact arcs, footprints, bridge wood, water, fog, pause, expiry and clearance passed")
	quit()
