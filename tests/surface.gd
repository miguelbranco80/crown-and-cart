extends SceneTree
const Surface=preload("res://art/surface.gd")
const Land=preload("res://engine/land.gd")

func _init():
	for i in 4:
		var now=Time.get_ticks_msec()
		var land=Land.new(i)
		var s=Surface.new(land)
		var tiles=s.terrain_tiles()
		var area=0.
		var bounds=tiles[0].get_aabb()
		for mesh in tiles:
			var box=mesh.get_aabb()
			bounds=bounds.merge(box)
			area+=box.size.x*box.size.z
		assert(is_equal_approx(area,6300.))
		var spans=preload("res://art/crossings.gd").new()
		spans.make(s)
		assert(spans.mesh().get_aabb().size.x>20.)
		assert(bounds.size.y>1.0)
		for p in land.terrain:
			if land.terrain[p]=="bridge":assert(s.height(p)>0.0)
		for p in land.homes:
			assert(absf(s.height(p))<0.1)
		print(land.TITLES[i]," height field ",Time.get_ticks_msec()-now," ms")
	quit()
