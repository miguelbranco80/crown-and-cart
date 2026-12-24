extends SceneTree
const Models = preload("res://art/models.gd")


func _init():
	for kind in ["Rider", "Cart"]:
		var mounted = kind == "Rider"
		var mount = Models.new().piece(kind, 0, null, 2)
		var j = mount.joints
		var stride = mount.STRIDE if mounted else mount.TROT
		var previous = {}
		var maximum_slip = 0.
		var airborne = 0
		var contacts = 0
		mount.pace = 1.
		mount.gait = 0.
		for frame in 200:
			var step = stride / 200.
			mount.pose(
				frame / 200., step / (3.8 if mounted else 2.8), step, 0., sin(frame * PI / 200.), false
			)
			var planted = {}
			for i in 4:
				var id = str(i)
				var foot = (
					j.horse.transform
					* j["upper" + id].transform
					* j["shin" + id].transform
					* j["hoof" + id].transform
				)
				var sole = foot * Vector3(.0, -.116, .042)
				assert(sole.y >= -.001, str(kind, " ", frame, " ", sole))
				if mount.feet[i].y < .00001:
					assert(absf(sole.y) < .001, str(kind, " ", frame, " ", sole))
					planted[i] = sole.z + mount.advance
					if previous.has(i):
						contacts += 1
						maximum_slip = maxf(maximum_slip, absf(planted[i] - previous[i]))
			if planted.is_empty():
				airborne += 1
			if not mounted:
				assert(planted.has(0) == planted.has(3))
				assert(planted.has(1) == planted.has(2))
			previous = planted
			for side in [-1, 1]:
				var line = j["rein" + str(side)].transform
				var bit = j.horse.transform * j.neck.transform * Vector3(.094 * side, .225, .418)
				assert((line * Vector3.BACK).distance_to(bit) < .001)
				if mounted:
					var arm = (
						j.horse.transform
						* j.saddle.transform
						* j.body.transform
						* j["arm" + str(side)].transform
						* j["wrist" + str(side)].transform
					)
					assert(line.origin.distance_to(arm * Vector3(.0, -.168, .0)) < .001)
		print(
			kind, " ground contacts ", contacts, " largest slide ", maximum_slip, " air frames ", airborne
		)
		assert(contacts > 128 and airborne > 20 and maximum_slip < .001)
		mount.free()
	quit()
