extends SceneTree
const Surface=preload("res://art/surface.gd")
const Land=preload("res://engine/land.gd")

func _init():
	for i in 4:
		var now=Time.get_ticks_msec()
		var land=Land.new(i)
		var s=Surface.new(land)
		var m=s.terrain_mesh()
		var spans=preload("res://art/crossings.gd").new()
		spans.make(s)
		assert(spans.mesh().get_aabb().size.x>20.)
		assert(m.get_aabb().size.y>1.0)
		for p in land.terrain:
			if land.terrain[p]=="bridge":assert(s.height(p)>0.0)
		for p in land.homes:
			assert(absf(s.height(p))<0.1)
		print(land.TITLES[i]," height field ",Time.get_ticks_msec()-now," ms")
	quit()
