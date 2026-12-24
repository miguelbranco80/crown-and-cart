extends SceneTree


func _initialize():
	call_deferred("check")


func check():
	var a = load("res://main.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.start()
	var c = a.stage.climate
	var sun = a.stage.sun
	a.action("sky1")
	var clear = sun.light_energy
	assert(not c.sheet.visible and c.wet == 0.)
	var seed = a.game.tick
	var data = a.game.actors.duplicate(true)
	a.field.clock = 103.
	a.field.animate(.0)
	assert(c.sheet.visible and c.rain > .98 and c.wet > .81)
	assert(a.sound.rain == c.rain and a.sound.levels()[3] > .385)
	var lit = sun.light_energy
	a.field.animate(.0)
	assert(is_equal_approx(lit, sun.light_energy) and lit < clear)
	a.field.clock = 136.
	a.camera = Vector2(29.5, 19.5)
	a.align_camera()
	a.field.animate(.0)
	assert(c.wet > .83 and c.rain == .0 and a.sound.shore > .95)
	a.action("weather1")
	assert(not c.sheet.visible and c.wet == 0.)
	a.action("weather2")
	assert(c.sheet.visible and c.rain == 1.)
	assert(seed == a.game.tick and data == a.game.actors)
	a.map_id = 1
	a.start()
	assert(not c.sheet.visible and c.snow == 1. and c.rain == .0)
	assert(a.sound.shore == 0. and a.sound.wind > .64)
	a.action("weather1")
	assert(c.snow == 0.)
	a.sound.environment(null)
	assert(a.sound.wind == 0. and a.sound.rain == 0. and a.sound.country == 1.)
	for item in a.sound.BEDS:
		assert(item.get_length() > 6.)
	print("Showers, snow, gradual drying, camera ambience and weather overrides verified")
	quit()
