extends Node3D
## Positive Z is forward. Rotations about X bend the limbs in the sagittal plane.
var joints = {}
var sections = []
var kind: String
var gait = 0.0
var advance = 0.0
var pace = 0.0
var phase = 0.0
var prev: Vector2
var grounded = false
var material
var pitch = 0.0
var roll = 0.0
var offset = 0.0


func setup(template, mat, name_id, id, batches = null):
	kind = name_id
	phase = fmod(id * 2.417, TAU)
	gait = phase
	material = mat
	for part in template:
		var joint = Node3D.new() if batches else MeshInstance3D.new()
		joint.name = part[0]
		if not batches:
			joint.mesh = part[3]
			joint.material_override = mat
		var parent = joints[part[1]] if part[1] != "" else self
		parent.add_child(joint)
		joint.position = part[2]
		if part[0].begins_with("wheel"):
			joint.rotation.y = PI * .5 if part[2].x > 0 else -PI * .5
		joints[part[0]] = joint
	if batches:
		batches.enlist(self, template)


func bend(a, b, upper, lower, dy, dz, backwards = false):
	# Inverse kinematics, measured from hip to planted foot. This keeps the feet
	# near ground through the vertical bob and independent changing limb angles.
	var distance = clampf(Vector2(dy, dz).length(), absf(upper - lower) + .0001, upper + lower - .0001)
	var angle = acos(
		clampf((upper * upper + distance * distance - lower * lower) / (2. * upper * distance), -1, 1)
	)
	var knee = acos(
		clampf((distance * distance - upper * upper - lower * lower) / (2. * upper * lower), -1, 1)
	)
	var sign_k = -1 if backwards else 1
	a.rotation.x = -atan2(dz, dy) - angle * sign_k
	b.rotation.x = knee * sign_k


# A working trot alternates diagonal pairs. At a gallop, the hind pair
# strikes first, the fore pair follows, then all four feet leave the ground.
# While a hoof bears weight it travels back exactly as far as the body
# travels forward. Only the free phase uses an eased recovery arc.
const STRIDE = 1.78
const TROT = 1.15
const CANTER_BEATS = [.387, .543, .0, .156]
const TROT_BEATS = [.0, .5, .5, .0]
var feet = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


func walk_horse(t):
	var gallop = kind == "Rider"
	var stride = STRIDE if gallop else TROT
	var beats = CANTER_BEATS if gallop else TROT_BEATS
	var support = .215 if gallop else .358
	var breath = .006 * sin(2.5 * t + phase)
	var tilt = .092 * sin(gait - 2.47) * pace if gallop else 0.
	var bounce = .038 * cos(gait + 1.221) if gallop else -.026 * cos(2. * gait - 2.16)
	var height = lerpf(.667 + breath, .661 + bounce, pace)
	joints.horse.rotation.x = tilt
	joints.tail.rotation.y = .26 * sin(t * 3. + phase) + pace * .105 * sin(gait * 2.)
	joints.tail.rotation.x = .07 + pace * .412 + .06 * sin(t * 2.3 + phase)
	joints.neck.rotation.x = (
		.078 * sin(t * 2.1 + phase)
		+ pace * (.125 * sin(gait - 1.) if gallop else .129 * sin(2. * gait + .76))
	)
	joints.neck.rotation.y = .099 * sin(t * 1.64 + phase) * (1. - pace)
	for i in 4:
		var step = fposmod(gait / TAU - beats[i], 1.)
		var travel = (.5 * support - step) * stride
		var lift = 0.
		if step > support:
			var f = (step - support) / (1. - support)
			var carry = 1. - 2. * f
			travel = (
				stride
				* (
					support * (smoothstep(.0, 1., f) - .5)
					- (1. - support) * f * (1. - f) * carry * carry * carry
				)
			)
			lift = (.199 if gallop else .136) * pow(maxf(0., sin(PI * f)), 1.28)
		var z = lerpf(-.028 if i >= 2 else .022, travel, pace)
		lift *= pace
		# Undo the forward shift of the hip as the horse pitches.
		var at = joints["upper" + str(i)].position
		var hip = joints.horse.basis * at
		z += at.z - hip.z
		feet[i] = Vector2(z, lift)
		# Both long bones have a finite reach. Lower the body on the
		# planted pair before solving the other legs, rather than skating.
		height = minf(height, sqrt(.557 * .557 - z * z) + .116 + lift - hip.y)
	joints.horse.position.y = height
	for i in 4:
		var id = str(i)
		var upper = joints["upper" + id]
		var shin = joints["shin" + id]
		var hip = joints.horse.basis * upper.position
		var vertical = height + hip.y - .116 - feet[i].y
		var local = joints.horse.basis.transposed() * Vector3(.0, -vertical, feet[i].x)
		bend(upper, shin, .304, .255, -local.y, local.z, i >= 2)
		joints["hoof" + id].rotation.x = -(tilt + upper.rotation.x + shin.rotation.x) + feet[i].y * 1.94


func reach(suffix, where, pole):
	var arm = joints["arm" + suffix]
	var hand = joints["wrist" + suffix]
	var d = where - arm.position
	var line = d.normalized()
	var length = clampf(d.length(), .021, .326)
	var normal = (pole - line * line.dot(pole)).normalized()
	var along = (.159 * .159 - .168 * .168 + length * length) / (2. * length)
	var joint = line * along + normal * sqrt(maxf(0., .159 * .159 - along * along))
	arm.basis = Basis(Quaternion(Vector3.DOWN, joint.normalized()))
	hand.basis = arm.basis.inverse() * Basis(Quaternion(Vector3.DOWN, (d - joint).normalized()))


func draw_bow(attack):
	# Solve the two arms from the grip and nock, keeping both hands attached
	# through the raise, release and recovery phases.
	var bow = joints.bow
	var basis = Basis.from_euler(Vector3(-.102 - .19 * attack, .191 * attack, -.41 + .336 * attack))
	var grip = Vector3(.086, .069 + .166 * attack, .21 + .095 * attack)
	var nock = Vector3(-.028, .04, -.173 - attack * .147)
	reach("1", grip, Vector3(.6, -1., -.33))
	reach("-1", grip + basis * nock, Vector3(-.84, -.299, -.367))
	bow.basis = (joints.arm1.basis * joints.wrist1.basis).inverse() * basis
	joints.shaft.position = nock
	for sign_y in [-1, 1]:
		var p = Vector3(0, .04 + sign_y * .37, -.173)
		var axis = Basis(Quaternion(Vector3.BACK, p.direction_to(nock)))
		joints["cord" + str(sign_y)].transform = Transform3D(
			axis.scaled_local(Vector3(1, 1, p.distance_to(nock))), p
		)


const MARCH = .849
const STANCE = .391
var legs = [Vector3.ZERO, Vector3.ZERO]
var flexes = [.0, .0]


# Keep the sole in world space during support. The trailing leg folds at
# the knee and carries the heel forward on the recovery swing. Lower the
# hips before solving either leg so neither needs to stretch to land.
func footwork(bob):
	var body = joints.body
	var height = lerpf(.442 + bob, .428 + .014 * cos(2. * gait - TAU * STANCE), pace)
	for i in 2:
		var side = 1 - i * 2
		var step = fposmod(gait / TAU - i * .5, 1.)
		var offset_z = (.5 * STANCE - step) * MARCH
		var lift = .0
		var flex = .0
		if step > STANCE:
			var f = (step - STANCE) / (1. - STANCE)
			var carry = 1. - 2. * f
			offset_z = (
				MARCH
				* (
					STANCE * (smoothstep(.0, 1., f) - .5)
					- (1. - STANCE) * f * (1. - f) * carry * carry * carry
				)
			)
			var arc = maxf(.0, sin(PI * f))
			lift = .131 * pow(arc, 1.26) * (1. + .304 * carry) * pace
			flex = .744 * sin(TAU * f) * arc * pace
		var foot = Vector3(side * lerpf(.101, .077, pace), .048 + lift, lerpf(side * .046, offset_z, pace))
		var hip = body.basis * joints["thigh" + str(side)].position
		var diff = foot - hip
		height = minf(height, diff.y + sqrt(maxf(.0, .410 * .410 - diff.x * diff.x - diff.z * diff.z)))
		feet[i] = Vector2(offset_z, lift)
		legs[i] = diff
		flexes[i] = flex
	body.position.y = height
	for i in 2:
		var id = str(1 - 2 * i)
		var thigh = joints["thigh" + id]
		var shin = joints["boot" + id]
		var shoe = joints["shoe" + id]
		var offset_hip = legs[i] - Vector3.UP * height
		var plane = Basis(Vector3.BACK, atan2(offset_hip.x, -offset_hip.y))
		var target = plane.transposed() * offset_hip
		thigh.basis = Basis.IDENTITY
		bend(thigh, shin, .208, .203, -target.y, target.z)
		thigh.basis = body.basis.transposed() * plane * thigh.basis
		shoe.basis = (body.basis * thigh.basis * shin.basis).transposed() * Basis(Vector3.RIGHT, flexes[i])


func walk_person(t, attack):
	var ride = kind == "Rider"
	var arch = kind == "Bow"
	var stride = gait
	var breath = .006 * sin(t * 3.2 + phase)
	var bob = breath + .018 * cos(2 * stride) * pace
	if ride:
		joints.body.position.y = .016 + bob * .41
	joints.body.rotation.x = pace * .119 + attack * .217 + breath
	if ride:
		joints.body.rotation.x += pace * .082 - joints.horse.rotation.x * .71
	joints.body.rotation.y = (.083 * pace * sin(stride) + attack * .19) * (-1 if arch else 1)
	if not ride:
		footwork(bob)
	joints.head.rotation.y = .17 * sin(phase + t * 1.61) * (1. - pace) - joints.body.rotation.y
	joints.head.rotation.x = -joints.body.rotation.x * .854 - .044
	joints.cloak.rotation.x = .053 + .34 * pace + .07 * sin(t * 4.71 + phase)
	for i in 2:
		var sign_x = 1 if i == 0 else -1
		var id = str(sign_x)
		if ride:
			var thigh = joints["thigh" + id]
			var boot = joints["boot" + id]
			thigh.rotation.x = -1.0
			thigh.rotation.z = sign_x * .346
			boot.rotation.x = 1.24
		if arch:
			continue
		var arm = joints["arm" + id]
		var wrist = joints["wrist" + id]
		arm.rotation.z = sign_x * .267
		if i == 0:
			arm.rotation.x = -.30 - .146 * pace * sin(stride) - .293 * attack
			wrist.rotation.x = -1.0 + .312 * attack
			joints.shield.rotation.x = -arm.rotation.x - wrist.rotation.x - .113
			joints.shield.position.z = -.067
			joints.shield.rotation.y = .446
			joints.shield.rotation.z = -.213
		else:
			arm.rotation.x = -.21 + .145 * pace * sin(stride) - .972 * attack
			wrist.rotation.x = -1.163 + .86 * attack
			var thrust = lerpf(.315 + pace * .234, 1.58, attack)
			joints.pike.rotation.x = thrust - arm.rotation.x - wrist.rotation.x - joints.body.rotation.x
			joints.pike.rotation.z = .218
			joints.pike.position.z = .042
			joints.pike.position.y = -.192
	if arch:
		draw_bow(attack)


func walk_wagon(cargo, attack, t):
	if kind == "Onager":
		joints.spoon.rotation.x = lerpf(-1.27, .419, attack)
		joints.stone.visible = attack < .92 if joints.stone.visible else attack < .04
	elif kind == "Cart":
		joints.load.visible = cargo
		joints.driver.rotation.x = .1 + pace * .074 * sin(advance * 14.)
		joints.driver.rotation.z = -pace * .022 * sin(advance * 10.)
		joints.bonnet.rotation.y = sin(t * 1.38 + phase) * (.51 - pace * .36)
		joints.bonnet.rotation.x = -.08 + .052 * cos(t * 2.1 + phase)
	else:
		joints.log.position.z = attack * .231 - .15
	joints.wagon.rotation.z = pace * .036 * sin(advance * 10.)
	joints.wagon.position.y = .008 + pace * .017 * sin(advance * 14.)
	for i in 4:
		joints["wheel" + str(i)].rotation.z = advance / .177 * (1 if i % 2 == 0 else -1)


func reins():
	var driver = kind == "Cart"
	var body = (
		joints.wagon.transform * joints.driver.transform
		if driver
		else joints.horse.transform * joints.saddle.transform * joints.body.transform
	)
	var head = joints.horse.transform * joints.neck.transform
	for side in [-1, 1]:
		var start = body * Vector3(.125 * side, .134, .229)
		if not driver:
			var sleeve = body * joints["arm" + str(side)].transform * joints["wrist" + str(side)].transform
			start = sleeve * Vector3(0., -.168, .0)
		var end = head * Vector3(.094 * side, .225, .418)
		var axis = Basis(Quaternion(Vector3.BACK, start.direction_to(end)))
		axis = axis.scaled_local(Vector3(1., 1., start.distance_to(end)))
		joints["rein" + str(side)].transform = Transform3D(axis, start)


func stride_by(dt, dist):
	advance += dist
	gait += dist * TAU / (STRIDE if kind == "Rider" else TROT if kind == "Cart" else MARCH)
	if dt > 0:
		pace = move_toward(pace, clampf(dist / dt * .71, 0., 1.), dt * 11)


func pose(t, dt, dist, hit, attack, cargo):
	stride_by(dt, dist)
	if kind in ["Cart", "Rider"]:
		walk_horse(t)
	if kind in ["Rider", "Pike", "Bow"]:
		walk_person(t, attack)
	if kind in ["Cart", "Ram", "Onager"]:
		walk_wagon(cargo, attack, t)
	if kind in ["Cart", "Rider"]:
		reins()
	rotation.z = sin(hit * PI) * .112
	rotation.x = -hit * .099


# Fit a plane through front and rear contacts. Axles and hooves follow the
# grade while the rider stays more upright than the mount. Cap the incline
# near cliffs, where one sample may be outside the walkable world.
func align_ground(surface, pos, dt):
	var long = kind in ["Ram", "Onager", "Cart", "Rider"]
	var span = .826 if kind == "Cart" else .42 if long else .16
	var half_width = .287 if long else .127
	var forward = Vector2(sin(rotation.y), cos(rotation.y))
	var lateral = Vector2(forward.y, -forward.x)
	var front = surface.height(pos + forward * span)
	var back = surface.height(pos - forward * span)
	var left = surface.height(pos - lateral * half_width)
	var right = surface.height(pos + lateral * half_width)
	var gain = 1. - exp(-21. * dt) if grounded else 1.
	var lean = 1. if long else .39
	var tilt = clampf(atan2(back - front, 2. * span), -.269, .269)
	var bank = clampf(atan2(right - left, 2. * half_width), -.189, .189)
	pitch = lerpf(pitch, tilt * lean, gain)
	roll = lerpf(roll, bank * lean, gain)
	var lift = clampf((front + back) * .5 - position.y, -.026, .081)
	offset = lerpf(offset, lift, gain)
	position.y += offset
	rotation.x += pitch
	rotation.z += roll
	if kind == "Rider":
		joints.body.rotation.x -= pitch * .63
		joints.body.rotation.z = -roll * .62
		reins()


func follow(u, pos, goal, t, dt, delay, surface, blend):
	var motion = pos - prev
	var dist = motion.length() if grounded else 0.0
	if not grounded:
		if kind == "Cart":
			rotation.y = 2.61 if u.side == 0 else 2.61 - PI
		else:
			rotation.y = 1.16 if u.side == 0 else -1.94
	elif kind == "Cart" and u.mine != null and u.loading > 0. and not u.walking:
		var bay = (pos - Vector2(u.mine)).orthogonal()
		var direction = atan2(bay.x, bay.y)
		if cos(direction - rotation.y) < 0:
			direction += PI
		rotation.y = rotate_toward(rotation.y, direction, dt * 3.62)
	elif goal != null and not u.walking:
		var look = Vector2(goal) - pos
		rotation.y = lerp_angle(rotation.y, atan2(look.x, look.y), minf(1, dt * 14.))
	elif dist > .002:
		if kind == "Cart":
			rotation.y = rotate_toward(rotation.y, atan2(motion.x, motion.y), dt * 5.18)
		else:
			rotation.y = lerp_angle(rotation.y, atan2(motion.x, motion.y), minf(1, dt * 10.))
	elif u.mode == "guard" and u.get("heading", Vector2.ZERO) != Vector2.ZERO:
		rotation.y = rotate_toward(rotation.y, atan2(u.heading.x, u.heading.y), dt * 5.31)
	prev = pos
	# Keep heading and cadence continuous off camera. Defer solving all
	# joint transforms and sampling the contact plane until they can be seen.
	if not visible:
		stride_by(dt, dist)
		grounded = true
		return
	var attack = 0.0
	if u.cool > 0.0:
		var elapsed = delay - u.cool + .1 * blend
		attack = (1. - smoothstep(.092, .404, elapsed)) * smoothstep(-.047, .076, elapsed)
		if kind == "Onager":
			attack = (1. - smoothstep(.65, 3.82, elapsed)) * smoothstep(.1, .205, elapsed)
		elif kind == "Bow":
			var release = elapsed - .1
			attack = maxf(1. - smoothstep(.08, .239, release), 1. - smoothstep(.06, .64, u.cool))
			joints.shaft.visible = release < .1 or u.cool < .654
		elif goal != null:
			attack = maxf(attack, (1. - smoothstep(0., .217, u.cool)) * .26)
	pose(t, dt, dist, u.hit * 2.6, attack, u.cargo > 0)
	align_ground(surface, pos, dt)
	grounded = true
