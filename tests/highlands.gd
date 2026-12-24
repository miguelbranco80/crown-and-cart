extends SceneTree
const Land = preload("res://engine/land.gd")
const Surface = preload("res://art/surface.gd")
const Highlands = preload("res://art/highlands.gd")


func _init():
	var s = Surface.new(Land.new(1))
	var kit = Highlands.new(707)
	kit.make(s)
	var highest = 0.
	var walls = 0
	for i in kit.vertices.size():
		var p = kit.vertices[i]
		assert(p.is_finite() and kit.normals[i].is_finite())
		assert(p.x >= 26.4 and p.x <= 32.6)
		assert(p.z < 17.59 or p.z > 21.41)
		if p.y > 3.:
			highest = maxf(highest, p.y)
		if kit.normals[i].y < .25:
			walls += 1
	assert(kit.mesh() and highest > 3. and highest < 6. and walls > 100 and kit.ledges.size() > 4)
	print("Pass stays open beneath both spines, peak elevation ", highest, ", ledges ", kit.ledges.size())
	quit()
