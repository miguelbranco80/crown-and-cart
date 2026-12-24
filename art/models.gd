extends RefCounted
const Village = preload("res://art/village.gd")
const Fort = preload("res://art/citadel.gd")
const Troops = preload("res://art/figures.gd")
const Puppet = preload("res://art/puppet.gd")
const Rules = preload("res://engine/rules.gd")
var cache={}

func blueprint(kind,side,id=0):
	var coat=(id*3)%5 if kind=="Rider" else 0
	var key=kind+str(side)+str(coat)
	if cache.has(key):return cache[key]
	var data
	if kind in Rules.UNITS:
		data=Troops.new().build_unit(kind,side,coat)
	elif kind in ["Castle","Tower"]:
		var b=Fort.new()
		if kind=="Castle":b.castle(side)
		else:b.watch(side)
		data=b.mesh()
		if kind=="Castle":data.set_meta("cuts",b.cuts)
	else:
		var b=Village.new()
		b.build(kind,side)
		data=b.mesh()
	cache[key]=data
	return data

func piece(kind,side,mat,id=0):
	if kind in Rules.UNITS:
		var node=Puppet.new()
		node.setup(blueprint(kind,side,id),mat,kind,id)
		return node
	var node=MeshInstance3D.new()
	node.name=kind
	node.mesh=blueprint(kind,side)
	node.material_override=mat
	if kind=="Farm":
		var rotor=piece("Sails",side,mat)
		node.add_child(rotor)
		rotor.position=Village.HUB
	return node
