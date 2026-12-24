extends SceneTree
const Blueprint = preload("res://art/figures.gd")


func _init():
	for kind in preload("res://engine/rules.gd").UNITS:
		var b = Blueprint.new()
		b.build_unit(kind, 0)
		var pivots = [""]
		for pair in b.parts:
			assert(pair[1] in pivots)
			assert(pair[0] not in pivots)
			assert(pair[3] != null)
			pivots.append(pair[0])
		assert(("head" if kind not in ["Ram", "Cart", "Onager"] else "wagon") in pivots)
		var actor = preload("res://art/puppet.gd").new()
		actor.setup(b.parts, null, kind, 7)
		for t in 60:
			actor.pose(t / 30., 1.0 / 30, .084, .06, float(t % 10) * .1, t < 30)
			if kind == "Bow":
				var j = actor.joints
				var nock = j.shaft.position
				for direction in [-1, 1]:
					var cord = j["cord" + str(direction)].transform
					assert((cord * Vector3.BACK).distance_to(nock) < .0001)
				var grip = j.arm1.transform * j.wrist1.transform * j.bow.transform
				var fingers = j["arm-1"].transform * j["wrist-1"].transform * (Vector3.DOWN * .168)
				assert((grip * nock).distance_to(fingers) < .002, "Nock slips from fingers")
			for node in actor.joints.values():
				assert(node.transform.is_finite())
		if kind == "Cart":
			assert(not actor.joints.load.visible)
			assert(not actor.joints.has("saddle"))
			var j = actor.joints
			for side in [-1, 1]:
				var line = j["rein" + str(side)].transform
				var bit = j.horse.transform * j.neck.transform * Vector3(.094 * side, .225, .418)
				assert((line * Vector3.BACK).distance_to(bit) < .001)
				var fist = j.wagon.transform * j.driver.transform * Vector3(.125 * side, .134, .229)
				assert(line.origin.distance_to(fist) < .001)
		actor.pose(1., 0., 0., 0., 0., true)
		actor.align_ground(Grade.new(), Vector2.ZERO, .1)
		assert(actor.pitch < 0. and actor.roll < 0.)
		if kind in ["Cart", "Ram", "Rider", "Onager"]:
			for q in [Vector3(.28, 0, .45), Vector3(-.28, 0, -.45)]:
				var foot = actor.transform * q
				assert(absf(foot.y - Grade.new().height(Vector2(foot.x, foot.z))) < .01)
		actor.free()
	print("Animated joints, equipment and geometry passed")
	quit()


class Grade:
	func height(pos):
		return pos.y * .204 - pos.x * .15
