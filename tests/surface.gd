extends SceneTree
const Surface = preload("res://art/surface.gd")
const Land = preload("res://engine/land.gd")


func _init():
	for i in preload("res://engine/land.gd").TITLES.size():
		var now = Time.get_ticks_msec()
		var land = Land.new(i)
		var s = Surface.new(land)
		var tiles = s.terrain_tiles()
		var area = 0.
		var bounds = tiles[0].get_aabb()
		for mesh in tiles:
			var box = mesh.get_aabb()
			bounds = bounds.merge(box)
			area += box.size.x * box.size.z
		assert(is_equal_approx(area, 6300.))
		var spans = preload("res://art/crossings.gd").new()
		spans.make(s)
		assert(spans.mesh().get_aabb().size.x > 20.)
		assert(bounds.size.y > 1.0)
		for p in land.terrain:
			if land.terrain[p] == "bridge":
				assert(s.height(p) > 0.0)
		for y in land.SIZE.y:
			for x in land.SIZE.x:
				var point = Vector2i(x, y)
				if not land.free_tile(point):
					continue
				var high = s.height(point)
				if land.index in [0, 2]:
					assert(
						high > Surface.BANK or s.signed_water(point) > .8,
						str("Wet footpath ", i, " ", point, " ", high)
					)
				for dir in [Vector2i.RIGHT, Vector2i.DOWN]:
					if land.free_tile(point + dir):
						assert(
							absf(high - s.height(point + dir)) < .48, str("Cliff in path ", i, " ", point)
						)
		for p in land.homes:
			assert(absf(s.height(p)) < 0.1)
		print(land.TITLES[i], " height field ", Time.get_ticks_msec() - now, " ms")
	quit()
