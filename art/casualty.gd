extends RefCounted
## A fall starts in the last rendered pose. Limbs fold at their actual
## joints. Dropped equipment follows a separate arc and lands on the slope.
const U = Vector3.UP
const FORWARD = Vector3.BACK
const X = Vector3.RIGHT
var actor
var turn: float
var start: Vector3
var ground: float
var joints = []
var pieces = []
var fx
var dust = false
var end_pose = false


func _init(model, side, host):
	fx = host
	actor = model
	turn = side
	start = actor.rotation
	ground = actor.position.y
	var unit = actor.kind
	var arms = actor.joints
	if unit in ["Bow", "Pike", "Rider"]:
		fold(arms.head, Vector3(.51, turn * .21, .19), .066, .32)
		fold(arms.body, Vector3(.364, .17, turn * .28), .019, .36)
		fold(arms.cloak, Vector3(.28, 0., -.38 * turn), .15, .56)
		for s in [-1., 1.]:
			var n = str(int(s))
			fold(arms["arm" + n], Vector3(-.82 + s * .41, 0., s * .59), .014, .451)
			fold(arms["wrist" + n], Vector3(-1.31 + s * .388, 0., -.24 * s), .081, .54)
			if unit != "Rider":
				fold(arms["thigh" + n], Vector3(-.71 + s * .27, 0., s * .21), .021, .306)
				fold(arms["boot" + n], Vector3(1.38 + .16 * s, 0., 0.), .0, .284)
		if unit != "Bow":
			loose(arms.shield, Vector3(0., .09, 0.), .54, .47, Vector3(0., 0., 1.), .38)
			loose(arms.pike, U * .411, .64, .52, U, 1.1)
		else:
			arms.shaft.hide()
			loose(arms.bow, Vector3(0, .04, 0), .41, .39, U, .7)
	if unit in ["Cart", "Rider"]:
		fold(arms.neck, Vector3(1.27, .36 * turn, .07), .076, .551)
		fold(arms.tail, Vector3(.09, .86 * turn, .26), .0, .496)
		for i in 4:
			var sign_k = -1. if i >= 2 else 1.
			fold(arms["upper" + str(i)], Vector3(-1.194 * sign_k, 0., .18 * turn), .0, .325)
			fold(arms["shin" + str(i)], Vector3(1.86 * sign_k, 0., .0), .08, .41)
			fold(arms["hoof" + str(i)], Vector3(-.43 * sign_k, 0., .0), .0, .41)
		arms["rein-1"].hide()
		arms.rein1.hide()
		if unit == "Cart":
			fold(arms.driver, Vector3(.76, .11, .36 * turn), .08, .34)
	if unit in ["Ram", "Cart", "Onager"]:
		var wheel = arms.wheel2 if turn > 0. else arms.wheel3
		loose(wheel, Vector3.ZERO, .743, .698, FORWARD, 1.43)
		if unit == "Ram":
			loose(arms.log, Vector3.ZERO, .32, .34, FORWARD, .33)
		if unit == "Onager":
			arms.stone.hide()
			fold(arms.spoon, Vector3(1.56, 0., .32 * turn), .04, .49)
		for i in 8:
			var velocity = fx.drift(1.48) + U * fx.rng.randf_range(.83, 2.71)
			fx.emit("chip", actor.position + U * .346, velocity, .69, .149, Color("995c2c"), 9.81)


func fold(joint, target, delay, duration):
	joints.append([joint, joint.quaternion, Quaternion.from_euler(target), delay, duration])


# Keep detached meshes as children for automatic cleanup. Top-level
# transforms prevent their subsequent rotation with the falling body.
func loose(mesh, center, duration, height, axis, distance):
	var pose = mesh.global_transform
	mesh.top_level = true
	mesh.global_transform = pose
	var p = pose * center
	var offset = fx.drift(distance)
	var q = fx.stage.surface.world(Vector2(p.x + offset.x, p.z + offset.z))
	var side = Vector3(cos(actor.rotation.y), 0., -sin(actor.rotation.y))
	var h = fx.stage.surface.height(Vector2(q.x + side.x * .34, q.z + side.z * .34))
	side.y = (h - q.y) / .34
	var orthogonal = side.normalized()
	var forward = Vector3.FORWARD.rotated(U, actor.rotation.y)
	forward.y = (fx.stage.surface.height(Vector2(q.x + forward.x * .34, q.z + forward.z * .34)) - q.y) / .34
	var slope = orthogonal.cross(forward).normalized()
	var flat = Basis.IDENTITY
	var up = axis == FORWARD and mesh != actor.joints.get("log")
	if up:
		flat = Basis(Quaternion(axis, slope)) * Basis(axis, turn * .932)
	else:
		flat = Basis(Quaternion(axis, orthogonal)) * Basis(axis, turn * .794)
	var lift = .112 if mesh == actor.joints.get("log") else .055
	pieces.append(
		[
			mesh,
			center,
			p,
			q + U * lift,
			pose.basis.get_rotation_quaternion(),
			flat.get_rotation_quaternion(),
			duration,
			height
		]
	)


func tumble(seconds, progress):
	if not end_pose:
		for part in joints:
			var t = smoothstep(part[3], part[3] + part[4], seconds)
			part[0].quaternion = part[1].slerp(part[2], t)
		if seconds > .77:
			joints.clear()
			end_pose = true
	var cart = actor.kind in ["Ram", "Onager", "Cart"]
	var heavy = cart or actor.kind == "Rider"
	var t = smoothstep(.064, .552 if heavy else .42, seconds)
	var sink = smoothstep(.621, 1., progress)
	var tilt = .391 if cart else 1.306 if heavy else 1.424
	var rebound = (
		.097 * sin(seconds * 31.) * smoothstep(.268, .433, seconds) * (1. - smoothstep(.433, .67, seconds))
	)
	actor.rotation = Vector3(
		start.x + t * (.186 if cart else .42), start.y, start.z + turn * (t * tilt + rebound)
	)
	var lower = .195 if cart else .28 if heavy else .144
	actor.position.y = ground + (.015 if cart else .041) * t - lower * sin(PI * t) - sink * 1.282
	for part in pieces:
		var mesh = part[0]
		var f = minf(1., seconds / part[6])
		var position = part[2].lerp(part[3], f)
		position.y += part[7] * 4. * f * (1. - f)
		var bounce = clampf((seconds - part[6]) / .174, 0., 1.)
		position.y += .067 * 4. * bounce * (1. - bounce) - sink * .36
		var spin = Basis(part[4].slerp(part[5], smoothstep(.0, 1., f)))
		mesh.global_transform = Transform3D(spin, position - spin * part[1])
	if not dust and t > .68:
		dust = true
		var p = Vector3(actor.position.x, ground + .12, actor.position.z)
		for i in 5 if heavy else 3:
			fx.emit("puff", p + fx.drift(.247), fx.drift(.32) + U * .24, .62, .79, Color(fx.DUST, .396))
