extends SceneTree
const Archive = preload("res://engine/archive.gd")
const Match = preload("res://engine/match.gd")
const Lord = preload("res://engine/lord.gd")
const FILE = "user://archive-test.ccsav"


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var g = Match.new(i)
		var ai = Lord.new(1)
		g.build(0, "Hall", Vector2i(4, 17))
		g.train(0, "Cart")
		for k in 900:
			ai.think(g)
			g.step()
		g.train(0, "Bow")
		var a = g.spawn("Onager", 0, Vector2i(45, 18))
		g.order([a], "attack", null, g.castles[1].id)
		ai.think(g)
		g.step()
		assert(g.missiles.size() == 1)
		var data = Archive.snapshot(g, ai)
		assert(Archive.write(data, FILE))
		var saved = Archive.read(FILE)
		assert(saved == data)
		var pair = Archive.world(saved)
		var loaded = pair[0]
		var rival = pair[1]
		assert(loaded.land.occupied == g.land.occupied)
		assert(is_same(loaded.actors[1], loaded.castles[0]))
		for k in 250:
			ai.think(g)
			rival.think(loaded)
			g.step()
			loaded.step()
			assert(g.actors == loaded.actors and g.gold == loaded.gold, "Diverged after %d ticks" % k)
		assert(Archive.snapshot(g, ai) == Archive.snapshot(loaded, rival))
		assert(saved == data)
		saved.actors.erase(1)
		assert(Archive.world(saved) == null and not Archive.write(saved, FILE))
		assert(Archive.read(FILE) == data)
	var file = FileAccess.open(FILE, FileAccess.READ_WRITE)
	file.seek(42)
	file.store_32(0)
	file.close()
	assert(Archive.read(FILE) == null)
	DirAccess.remove_absolute(FILE)
	print("Save, reload and play 250 more ticks identically on every map")
	quit()
