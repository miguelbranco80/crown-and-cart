extends SceneTree
const Surface = preload("res://art/surface.gd")
const Land = preload("res://engine/land.gd")
const Pads = preload("res://art/wetlands.gd")


func _init():
	for i in [0, 2]:
		var s = Surface.new(Land.new(i))
		var bed = Pads.new(850 + i)
		bed.make(s)
		assert(bed.vertices.size() > 200)
		for v in bed.vertices:
			var p = Vector2(v.x, v.z)
			assert(s.signed_water(p) < .0 and not s.bridge(p))
			assert(absf(v.y - Surface.BANK) < .32)
	print("Both lily beds stay in water, clear of the bridges")
	quit()
