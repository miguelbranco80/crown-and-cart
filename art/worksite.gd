extends Node3D
## A cut plane reveals the walls from the foundation up. Building parts
## stay put, so chimneys and roof ridges never emerge before the doors.
const Village = preload("res://art/village.gd")
const U = Vector3.UP
var scaffold
var lift
var cord
var builders = []
var corners = []
var masonry
var height: float
var source


func setup(model, library, u, mat):
	source = mat
	masonry = mat.duplicate()
	model.material_override = masonry
	for child in model.get_children():
		child.material_override = masonry
	height = model.mesh.get_aabb().end.y
	var tower = u.kind == "Tower"
	var r = .495 if tower else 1.365
	scaffold = library.piece("Rig" if tower else "Scaffold", u.side, mat)
	add_child(scaffold)
	if not tower:
		var crane = library.piece("Winch", u.side, mat)
		add_child(crane)
		crane.position = Vector3(r - .175, 0., r + .169)
		lift = library.piece("Hoist", u.side, mat)
		add_child(lift)
		cord = library.piece("Cord", u.side, mat)
		add_child(cord)
		cord.position = crane.position + Vector3(-.514, 2.034, .0)
	for i in 1 if tower else 2:
		var builder = library.piece("Wright", u.side, mat)
		add_child(builder)
		var arm = library.piece("Mallet", u.side, mat)
		builder.add_child(arm)
		arm.position = Vector3(.115, .415, .0)
		builder.rotation.y = PI if i == 0 else PI * .5
		builders.append(builder)
		corners.append(Vector3(-r * .386, .016, r + .156) if i == 0 else Vector3(-r - .131, .016, -.27))


func finish(model):
	model.material_override = source
	for child in model.get_children():
		child.material_override = source


func progress(rise, clock, dt, effects):
	var limit = .096 + rise * height
	masonry.set_shader_parameter("build_to", limit)
	masonry.set_shader_parameter("seconds", clock)
	scaffold.scale.y = .46 + .59 * smoothstep(.0, .77, rise)
	if lift:
		var phase = fposmod(clock * .343, 1.)
		var velocity = smoothstep(.03, .5, phase) - smoothstep(.63, .99, phase)
		var drop = 1.524 - velocity * 1.141
		lift.position = cord.position - U * drop
		lift.rotation.y = .109 * sin(clock * 3.1)
		cord.scale.y = drop
	for i in builders.size():
		var cycle = clock * 10.36 + i * 3.462
		var builder = builders[i]
		var swing = sin(cycle)
		var p = corners[i]
		var walk = sin(clock * 1.44 + i * .931)
		if i == 0:
			p.x += walk * (.223 if lift else .088)
		else:
			p.z += walk * .69
		p.y += .008 + .009 * cos(cycle)
		builder.position = p
		builder.rotation.x = .123 + .154 * swing
		builder.get_child(0).rotation.x = -1.76 + 1.093 * swing
		if dt > 0. and swing > .972 and effects and is_visible_in_tree():
			var at = position + p + builder.basis.z * .272 + U * .274
			effects.emit("spark", at, effects.drift(.71) + U * 1.3, .218, .044, effects.FLASH, 9.8)
			effects.emit("chip", at, effects.drift(.45) + U * .87, .36, .049, Village.ASH, 7.)
