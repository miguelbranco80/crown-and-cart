extends Node3D
## Positive Z is forward. Rotations about X bend the limbs in the sagittal plane.
var joints = {}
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


func setup(template, mat, name_id, id):
	kind = name_id
	phase = fmod(id * 2.417, TAU)
	gait = phase
	material = mat
	for part in template:
		var joint = MeshInstance3D.new()
		joint.name = part[0]
		joint.mesh = part[3]
		joint.material_override = mat
		var parent = joints[part[1]] if part[1] != "" else self
		parent.add_child(joint)
		joint.position = part[2]
		if part[0].begins_with("wheel"):
			joint.rotation.y = PI * .5 if part[2].x > 0 else -PI * .5
		joints[part[0]] = joint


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


func walk_horse(t):
	var stride = gait
	var bob = .008 * sin(2.5 * t + phase) + .029 * cos(2 * stride) * pace
	joints.horse.position.y = .674 + bob
	joints.tail.rotation.y = .26 * sin(t * 3. + phase) + pace * .105 * sin(stride * 2.)
	joints.tail.rotation.x = .07 + pace * .346 + .06 * sin(t * 2.3 + phase)
	joints.neck.rotation.x = .078 * sin(t * 2.1 + phase) + .144 * pace * sin(2. * stride + .76)
	joints.neck.rotation.y = .099 * sin(t * 1.64 + phase) * (1. - pace)
	for i in 4:
		var rear = i >= 2
		var id = str(i)
		var cycle = stride + [0., PI, PI + .43, .43][i]
		var step_z = sin(cycle) * .228 * pace + (-.036 if rear else .026)
		var up = pow(maxf(0, cos(cycle)), 1.56) * .125 * pace
		var upper = joints["upper" + id]
		var shin = joints["shin" + id]
		var vertical = .529 + bob - up - absf(step_z) * .10
		bend(upper, shin, .304, .255, vertical, step_z, rear)
		joints["hoof" + id].rotation.x = -(upper.rotation.x + shin.rotation.x) + .35 * up * 5.


func reach(suffix,where,pole):
	var arm=joints["arm"+suffix]
	var hand=joints["wrist"+suffix]
	var d=where-arm.position
	var line=d.normalized()
	var length=clampf(d.length(),.021,.326)
	var normal=(pole-line*line.dot(pole)).normalized()
	var along=(.159*.159-.168*.168+length*length)/(2.*length)
	var joint=line*along+normal*sqrt(maxf(0.,.159*.159-along*along))
	arm.basis=Basis(Quaternion(Vector3.DOWN,joint.normalized()))
	hand.basis=arm.basis.inverse()*Basis(Quaternion(Vector3.DOWN,(d-joint).normalized()))


func draw_bow(attack):
	# Solve the two arms from the grip and nock, keeping both hands attached
	# through the raise, release and recovery phases.
	var bow=joints.bow
	var basis=Basis.from_euler(Vector3(-.102-.19*attack,.191*attack,-.41+.336*attack))
	var grip=Vector3(.086,.069+.166*attack,.21+.095*attack)
	var nock=Vector3(-.028,.04,-.173-attack*.147)
	reach("1",grip,Vector3(.6,-1.,-.33))
	reach("-1",grip+basis*nock,Vector3(-.84,-.299,-.367))
	bow.basis=(joints.arm1.basis*joints.wrist1.basis).inverse()*basis
	joints.shaft.position=nock
	for sign_y in [-1,1]:
		var p=Vector3(0,.04+sign_y*.37,-.173)
		var axis=Basis(Quaternion(Vector3.BACK,p.direction_to(nock)))
		joints["cord"+str(sign_y)].transform=Transform3D(axis.scaled_local(Vector3(1,1,p.distance_to(nock))),p)


func walk_person(t, attack):
	var ride = kind == "Rider"
	var arch = kind == "Bow"
	var stride = gait
	var breath = .006 * sin(t * 3.2 + phase)
	var bob = breath + .018 * cos(2 * stride) * pace
	if not ride:
		joints.body.position.y = .442 + bob
	else:
		joints.body.position.y = .016 + bob * .41
	joints.body.rotation.x = pace * .119 + attack * .217 + breath
	joints.body.rotation.y = (.083 * pace * sin(stride) + attack * .19) * (-1 if arch else 1)
	joints.head.rotation.y = .17 * sin(phase + t * 1.61) * (1. - pace) - joints.body.rotation.y
	joints.head.rotation.x = -joints.body.rotation.x * .854 - .044
	joints.cloak.rotation.x = .053 + .34 * pace + .07 * sin(t * 4.71 + phase)
	for i in 2:
		var sign_x = 1 if i == 0 else -1
		var id = str(sign_x)
		var thigh = joints["thigh" + id]
		var boot = joints["boot" + id]
		if ride:
			thigh.rotation.x = -1.0
			thigh.rotation.z = sign_x * .346
			boot.rotation.x = 1.24
		else:
			var cycle = stride + PI * i
			var dz = .148 * pace * sin(cycle) + sign_x * .046
			var up = maxf(0, cos(cycle)) * .116 * pace
			thigh.rotation.z = sign_x * .079
			bend(thigh, boot, .208, .203, .393 + bob - up - .149 * absf(dz), dz)
			thigh.rotation.x -= joints.body.rotation.x
		if arch:continue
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
	if arch:draw_bow(attack)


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
	var body = joints.wagon.transform * joints.driver.transform
	var head = joints.horse.transform * joints.neck.transform
	for side in [-1,1]:
		var start=body*Vector3(.125*side,.134,.229)
		var end=head*Vector3(.094*side,.225,.418)
		var axis=Basis(Quaternion(Vector3.BACK,start.direction_to(end)))
		axis=axis.scaled_local(Vector3(1.,1.,start.distance_to(end)))
		joints["rein"+str(side)].transform=Transform3D(axis,start)


func stride_by(dt, dist):
	advance += dist
	gait += dist * TAU / (1.29 if kind in ["Cart", "Rider"] else .849)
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
	if kind=="Cart":reins()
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


func follow(u, pos, goal, t, dt, delay, surface, blend):
	var motion = pos - prev
	var dist = motion.length() if grounded else 0.0
	if not grounded:
		if kind == "Cart":
			rotation.y = 2.61 if u.side == 0 else 2.61-PI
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
		if kind=="Cart":
			rotation.y=rotate_toward(rotation.y,atan2(motion.x,motion.y),dt*5.18)
		else:
			rotation.y = lerp_angle(rotation.y, atan2(motion.x, motion.y), minf(1, dt * 10.))
	elif u.mode=="guard" and u.get("heading",Vector2.ZERO)!=Vector2.ZERO:
		rotation.y=rotate_toward(rotation.y,atan2(u.heading.x,u.heading.y),dt*5.31)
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
			var release=elapsed-.1
			attack = maxf(1.-smoothstep(.08,.239,release), 1.-smoothstep(.06,.64,u.cool))
			joints.shaft.visible=release<.1 or u.cool<.654
		elif goal != null:
			attack = maxf(attack, (1. - smoothstep(0., .217, u.cool)) * .26)
	pose(t, dt, dist, u.hit * 2.6, attack, u.cargo > 0)
	align_ground(surface, pos, dt)
	grounded = true
