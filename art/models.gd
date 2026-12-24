extends RefCounted
const Village = preload("res://art/village.gd")
const Fort = preload("res://art/citadel.gd")
const Troops = preload("res://art/figures.gd")
const Puppet = preload("res://art/puppet.gd")
const Rules = preload("res://engine/rules.gd")
var cache = {}
var shared_parts = {}


func blueprint(kind, side, id = 0):
	var coat = (id * 3) % 5 if kind == "Rider" else 0
	var key = kind + str(side) + str(coat)
	if cache.has(key):
		return cache[key]
	var data
	if kind in Rules.UNITS:
		var figure = Troops.new()
		figure.shared_parts = shared_parts
		data = figure.build_unit(kind, side, coat)
	elif kind in ["Castle", "Tower", "GateLeaf"]:
		var b = Fort.new()
		if kind == "Castle":
			b.castle(side)
		elif kind == "GateLeaf":
			b.leaf()
		else:
			b.watch(side)
		data = b.mesh()
		if kind == "Castle":
			data.set_meta("cuts", b.cuts)
	else:
		var b = Village.new()
		b.build(kind, side)
		data = b.mesh()
	cache[key] = data
	return data


func piece(kind, side, mat, id = 0, batches = null):
	if kind in Rules.UNITS:
		var node = Puppet.new()
		node.setup(blueprint(kind, side, id), mat, kind, id, batches)
		return node
	var node = MeshInstance3D.new()
	node.name = kind
	node.mesh = blueprint(kind, side)
	node.material_override = mat
	preload("res://art/trades.gd").attach(self, node, kind, side, mat)
	if kind == "Castle":
		for axis in 2:
			var gate = Node3D.new()
			gate.name = "Postern" if axis == 0 else "Gate"
			node.add_child(gate)
			gate.rotation.y = (1 - axis) * PI * .5 + PI * side
			gate.position = gate.basis.z * (2.283 if axis == 1 and side == 0 else 2.269) + Vector3.UP * .087
			for direction in [-1, 1]:
				var panel = piece("GateLeaf", side, mat)
				gate.add_child(panel)
				panel.position.x = .396 * direction
				panel.scale.x = -direction
	if kind == "Farm":
		var rotor = piece("Sails", side, mat)
		node.add_child(rotor)
		rotor.position = Village.HUB
	return node
