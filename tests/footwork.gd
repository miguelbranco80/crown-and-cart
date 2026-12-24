extends SceneTree
## Measure heel and toe at the end of the full transform chain. A turning
## torso and reaching arms should never pull the planted leg off the road.
const Models = preload("res://art/models.gd")


func _init():
	for kind in ["Bow", "Pike"]:
		var unit = Models.new().piece(kind, 0, null)
		var j = unit.joints
		var maximum_slip = 0.
		var peak = 0.
		var measured = 0
		var low = 1.
		var last = {}
		unit.gait = 0.
		unit.pace = 1.
		for frame in 650:
			var travel = unit.MARCH / 200. if frame < 400 else 0.
			var dt = travel / 2.15 if frame < 400 else .01
			unit.pose(frame * dt, dt, travel, 0., .5 - .5 * cos(frame * .077), false)
			var stamps = {}
			for i in 2:
				var id = str(1 - 2 * i)
				var shoe = (
					j.body.transform
					* j["thigh" + id].transform
					* j["boot" + id].transform
					* j["shoe" + id].transform
				)
				var heel = shoe * Vector3(0, -.047, -.048)
				var toe = shoe * Vector3(0, -.047, .094)
				assert(shoe.is_finite())
				low = minf(low, minf(heel.y, toe.y))
				peak = maxf(peak, heel.y)
				if unit.feet[i].y > .00001 or (unit.pace > 0. and unit.pace < 1.):
					continue
				assert(absf(heel.y - .001) < .0002 and absf(toe.y - .001) < .0002)
				stamps[i] = heel + Vector3.BACK * unit.advance
				if last.has(i):
					var slip = stamps[i].distance_to(last[i])
					maximum_slip = maxf(maximum_slip, slip)
					measured += 1
			last = stamps
		print(
			kind,
			" planted frames ",
			measured,
			" largest slip ",
			maximum_slip,
			" lowest ",
			low,
			" heel lift ",
			peak
		)
		assert(peak > .11 and low > -.004 and measured > 765 and maximum_slip < .00001)
		unit.free()
	quit()
