extends Node3D
const Trades = preload("res://art/trades.gd")
const Rules = preload("res://engine/rules.gd")
const Models = preload("res://art/models.gd")
var library = Models.new()
var actors = {}
var rigs = {}
var mines = {}
var ghost
var preview_type = ""
var stage
var last_sites = []
var battalion


func reset(scene):
	for child in get_children():
		child.free()
	actors.clear()
	rigs.clear()
	mines.clear()
	last_sites = []
	ghost = null
	preview_type = ""
	stage = scene
	battalion = preload("res://art/battalion.gd").new(self, stage.mats.troops)
	for tile in stage.surface.land.mines:
		var mine = library.piece("Mine", 0, stage.mats.model)
		add_child(mine)
		mine.position = stage.surface.world(tile)
		mine.scale = Vector3(.765, .90, .765)
		mines[tile] = mine


func place_ghost(kind, cell):
	if preview_type != kind:
		if is_instance_valid(ghost):
			ghost.free()
		ghost = null
		preview_type = kind
		if not kind.is_empty():
			ghost = library.piece(kind, 0, stage.mats.ghost)
			add_child(ghost)
			ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ghost:
		ghost.position = stage.surface.world(cell)


func retire(u):
	if actors.has(u.id):
		if u.kind in Rules.UNITS:
			battalion.detach(actors[u.id])
		stage.effects.fall(actors[u.id], u.kind)
		actors.erase(u.id)
	if rigs.has(u.id):
		rigs[u.id].free()
		rigs.erase(u.id)


# Doors use known traffic only. Neither gate reveals hidden enemy carts.
func move_gates(field, keep, node, carts, dt):
	var gates = field.game.receiving_gates(keep)
	for i in gates.size():
		var gate = node.get_child(i)
		var dist = INF
		for u in carts:
			if u.mode != "harvest" or not field.known(u):
				continue
			var range_to_gate = field.interpolated(u).distance_to(Vector2(gates[i]))
			if u.cargo > 0 or range_to_gate < 1.04:
				dist = minf(dist, range_to_gate)
		var target = (1. - smoothstep(.58, 2.38, dist)) * 1.48
		var angle = move_toward(gate.get_child(1).rotation.y, target, dt * 3.72)
		gate.get_child(0).rotation.y = -angle
		gate.get_child(1).rotation.y = angle


func sync(field, dt):
	var g = field.game
	var sites = []
	var loading = {}
	var visible_buildings = []
	for u in g.actors.values():
		var knows = field.known(u)
		if not knows and not actors.has(u.id):
			continue
		var stats = Rules.DATA[u.kind]
		var structure = stats.has("radius")
		if not actors.has(u.id):
			var model = library.piece(
				u.kind, u.side, stage.mats.model if structure else stage.mats.troops, u.id, battalion
			)
			add_child(model)
			actors[u.id] = model
		var node = actors[u.id]
		if not knows:
			node.hide()
			if rigs.has(u.id):
				rigs[u.id].hide()
			if not structure:
				node.grounded = false
			continue
		var pos = field.interpolated(u)
		node.position = stage.surface.world(pos)
		node.visible = stage.on_stage(node.position, 7.5 if structure else 3.6)
		if structure:
			sites.append(u.id)
			visible_buildings.append(u)
			if u.left > 0:
				var rise = 1.0 - u.left / stats.time
				if not rigs.has(u.id):
					var rig = preload("res://art/worksite.gd").new()
					add_child(rig)
					rig.setup(node, library, u, stage.mats.model)
					rigs[u.id] = rig
				var scaffold = rigs[u.id]
				scaffold.position = node.position
				scaffold.visible = node.visible
				scaffold.progress(rise, field.clock, dt, stage.effects)
			elif rigs.has(u.id):
				rigs[u.id].finish(node)
				rigs[u.id].free()
				rigs.erase(u.id)
			if u.kind in ["Stable", "Works"] and node.visible:
				for detail in node.get_children():
					detail.visible = u.left <= 0.
				if u.left <= 0. and u.kind == "Stable":
					Trades.stable(node, u, field.clock)
				if u.left <= 0. and u.kind == "Works":
					Trades.forge(node, u, field.clock, dt, stage.effects)
			if u.kind == "Castle" and node.visible:
				move_gates(field, u, node, g.find(u.side, "Cart"), dt)
			if u.kind == "Farm":
				var sails = node.get_child(0)
				sails.visible = u.left < .88
				sails.rotation.z = -field.clock * .942 - .42 if u.left <= 0 else -.42
		else:
			if u.kind == "Cart" and u.loading > 0. and u.mine != null and u.mode == "harvest":
				loading[u.mine] = maxf(loading.get(u.mine, 0.), u.loading - .1 * (1. - field.blend))
			var target = g.actors.get(u.target)
			node.follow(
				u,
				pos,
				target.pos if target else null,
				field.clock,
				dt,
				stats.get("delay", 0.),
				stage.surface,
				field.blend
			)
			if node.visible:
				battalion.draw(node)
	battalion.flush()
	for id in actors.keys():
		if not g.actors.has(id):
			actors[id].free()
			actors.erase(id)
			if rigs.has(id):
				rigs[id].free()
				rigs.erase(id)
	for tile in mines:
		var mine = mines[tile]
		if g.land.mines[tile] <= 0:
			mine.mesh = library.blueprint("Exhausted", 0)
		var active = (
			field.visible_cells.has(tile) and g.land.mines[tile] > 0 and stage.on_stage(mine.position, 2.)
		)
		Trades.mine(mine, loading.get(tile, 0.) if active else 0., dt, stage.effects)
	if last_sites != sites:
		stage.pasture.refresh(visible_buildings)
		last_sites = sites
