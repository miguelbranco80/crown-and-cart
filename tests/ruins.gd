extends SceneTree
const Battle = preload("res://engine/match.gd")
const Arch = preload("res://art/abbey.gd")


func _init():
	var g = Battle.new(3)
	var setpiece = Arch.new(1151)
	setpiece.ruin()
	var mesh = setpiece.mesh()
	assert(mesh != null and mesh.get_aabb().end.y > 2.)
	var arches = g.land.ruins
	assert(arches.size() == 2 and g.land.mirror(arches.front()) == arches.back())
	for arch in arches:
		assert(g.land.free_tile(arch) and not g.land.free_tile(arch + Vector2i.LEFT))
		assert(
			(
				not g.land.free_tile(arch + Vector2i.RIGHT)
				and g.placement(0, "Tower", arch) == "Ground blocked"
			)
		)
		var rider = g.spawn("Rider", 0, arch + 2 * Vector2i.UP)
		var goal = arch + Vector2i.DOWN * 2
		g.order([rider], "move", goal)
		var crossed = false
		for i in 20:
			g.step()
			if Vector2i(rider.pos.round()) == arch:
				crossed = true
		assert(crossed and rider.pos == Vector2(goal))
	print("Both arches frame real one-tile cavalry routes")
	quit()
