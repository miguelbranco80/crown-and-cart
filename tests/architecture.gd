extends SceneTree
const Fort = preload("res://art/citadel.gd")
const Village = preload("res://art/village.gd")


func _init():
	for side in 2:
		var b = Fort.new()
		b.castle(side)
		assert(b.mesh().get_aabb().size.y > 5)
		for kind in [
			"Farm", "Hall", "Stable", "Works", "Depot", "Mine", "Exhausted", "Scaffold", "Sails", "Rig"
		]:
			var m = Village.new()
			m.build(kind, side)
			var bounds = m.mesh().get_aabb()
			assert(bounds.size.x > .3)
			assert(bounds.size.y > .8)
	print("Architecture assembled for both factions")
	quit()
