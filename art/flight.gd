extends RefCounted
## Three black-tipped river gulls. The tangent gives each bird's heading,
## the changing curvature controls banking and the two wing joints flex
## independently. No simulation state or random stream is consumed.
const Kit = preload("res://art/mesh.gd")
const Batch = preload("res://art/batch.gd")
const WHITE = Color("fffaf0")
const BLUE = Color("bfcfdb")
const DARK = Color("27323c")
const GOLD = Color("ffab28")
const U = Vector3.UP
var body
var inner
var tips
var stage
var lake


func _init(fx):
	stage = fx.stage
	lake = stage.surface.land.index == 2
	var kit = Kit.new()
	kit.oval(Vector3.ZERO, Vector3(.043, .048, .113), WHITE, 7, 4)
	kit.oval(Vector3(.0, .021, .094), Vector3(.038, .04, .045), WHITE, 7, 4)
	kit.rod(Vector3(.0, .019, .114), Vector3(.0, .008, .193), .019, GOLD, 5, .003)
	kit.quad(
		Vector3(-.024, .0, -.059),
		Vector3(.024, .0, -.059),
		Vector3(.067, .013, -.184),
		Vector3(-.067, .013, -.184),
		BLUE
	)
	for i in [-1., 1.]:
		kit.oval(Vector3(i * .032, .03, .11), Vector3.ONE * .008, DARK, 5, 3)
	body = Batch.new(fx, stage.mats.troops, kit.mesh(), 3, true)
	kit = Kit.new()
	kit.quad(
		Vector3(0, .0, .055),
		Vector3(.166, .01, .052),
		Vector3(.18, .0, -.048),
		Vector3(.0, .0, -.068),
		BLUE
	)
	kit.tri(Vector3(.0, .002, .055), Vector3(.166, .012, .052), Vector3(.21, .0, .038), WHITE)
	for i in 4:
		var x = i * .039
		kit.tri(
			Vector3(x, .0, -.043),
			Vector3(x + .04, .0, -.034),
			Vector3(x + .048, -.006, -.088 + i * .004),
			WHITE
		)
	inner = Batch.new(fx, stage.mats.troops, kit.mesh(), 6, true)
	kit = Kit.new()
	kit.tri(Vector3(-.013, .008, .056), Vector3(.176, .0, -.02), Vector3(-.011, .0, -.052), WHITE)
	for i in 5:
		var a = Vector3(-.012, .0, .055 - i * .02)
		var b = Vector3(.147 - .017 * i, -.004, -.018 - .014 * i)
		var c = Vector3(.226 - .027 * i, -.009, -.053 - .012 * i)
		kit.tri(a, b, a + Vector3(.0, .0, -.024), BLUE)
		kit.tri(a.lerp(b, .64), c, b - Vector3.BACK * .025, DARK)
	tips = Batch.new(fx, stage.mats.troops, kit.mesh(), 6, true)


func route(t):
	if lake:
		var a = t * .338 - 2.962
		return Vector3(29.5 + 8.9 * cos(a), 1.49 + .78 * cos(a * 3.), 19.5 + 7.82 * sin(a))
	var z = 19.5 + 13.6 * sin(t * .278 + .32)
	return Vector3(
		29.5 + 2.4 * sin((z - 19.5) * .25) + 1.67 * cos(t * .278 + .32), 2.2 + .54 * sin(t * 1.13), z
	)


func update(field):
	for batch in [body, inner, tips]:
		batch.begin(stage.cam)
	if stage.quality > 0 and stage.sky.dusk < .59:
		for i in 3:
			var t = field.clock - i * .38
			var point = route(t)
			var forward = (route(t + .08) - route(t - .08)).normalized()
			var right = U.cross(forward).normalized()
			var up = forward.cross(right)
			point += right * [0., .48, -.67][i] + U * (.161 * sin(t * 1.55 + i * 1.74) + .107 * i)
			if not stage.on_stage(point, 1.3):
				continue
			if not field.visible_cells.has(Vector2i(roundi(point.x), roundi(point.z))):
				continue
			var bend = clampf(
				(route(t + .28) - 2. * route(t) + route(t - .28)).dot(right) * 2.41, -.56, .56
			)
			var axis = Basis(right, up, forward) * Basis(Vector3.BACK, bend)
			var phase = t * 17.3 + i * .562
			var beating = smoothstep(-.4, .38, sin(t * 1.74 + i * .56))
			var flap = .196 + .61 * sin(phase) * beating
			var flex = -.16 + .42 * sin(phase - 1.12) * beating
			var scale = (
				Vector3.ONE * (1. - smoothstep(.13, .59, stage.sky.dusk)) * (.97 + .097 * cos(i * 3.4))
			)
			axis = axis.scaled_local(scale)
			body.put(point, axis, Color.WHITE)
			for side in [-1., 1.]:
				var wing = axis.scaled_local(Vector3(side, 1., 1.)) * Basis(Vector3.BACK, flap)
				inner.put(point, wing, Color.WHITE)
				tips.put(point + wing.x * .174, wing * Basis(Vector3.BACK, flex), Color.WHITE)
	for batch in [body, inner, tips]:
		batch.end()
