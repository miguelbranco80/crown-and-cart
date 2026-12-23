extends RefCounted
const Land = preload("res://engine/land.gd")
const Rules = preload("res://engine/rules.gd")
const DATA = Rules.DATA
const DT = 0.1
var land
var actors := {}
var serial := 0
var gold := [850,850]
var income := [0,0]
var kills := [0,0]
var castles := []
var tick := 0
var winner := -1
var events := []

func _init(which=0):
	land = Land.new(which)
	for side in 2:
		var home = land.homes[side]
		var sign_x = 1-2*side
		castles.append(spawn("Castle",side,home))
		spawn("Cart",side,home+Vector2i(3,-2)*sign_x)
		for offset in [Vector2i(4,1),Vector2i(4,2),Vector2i(3,3)]:
			spawn("Bow" if offset.x==3 else "Pike",side,home+offset*sign_x)

func spawn(kind,side,p,building=false):
	serial += 1
	var d = DATA[kind]
	var u = {id=serial,kind=kind,side=side,pos=Vector2(p),hp=10.0 if building else float(d.hp),
		left=float(d.time) if building else 0.0,queue=[],work=0.0,rally=null,
		mode="harvest" if kind=="Cart" else "guard",goal=null,target=0,
		mine=null,cargo=0,loading=0.0,face=1-2*side,walking=false,hit=0.0,cool=0.0}
	actors[serial] = u
	if d.has("radius"):
		land.block(p,d.radius,true)
	return u

func find(side,kind,ready=true):
	var found = []
	for u in actors.values():
		if u.side==side and u.kind==kind and (not ready or u.left<=0):
			found.append(u)
	return found

func population(side):
	var count = 0
	for u in actors.values():
		if u.side==side:
			count += u.queue.size() if DATA[u.kind].has("radius") else 1
	return count

func capacity(side):
	return mini(60,12+10*find(side,"Farm").size())

func requirement(side,kind):
	var d = DATA[kind]
	var need = d.get("requires",d.get("from",""))
	if need!="" and find(side,need).is_empty():
		return "Needs "+need
	if d.has("from") and population(side)>=capacity(side):
		return "Unit limit" if capacity(side)==60 else "Build a farm"
	if gold[side]<d.cost:
		return "Need %d gold" % d.cost
	return ""

func placement(side,kind,p):
	var radius = DATA[kind].radius
	for t in land.cells(land.footprint(p,radius)):
		if not land.free_tile(t) or land.terrain.has(t) or land.mines.has(t):
			return "Ground blocked"
	var near = false
	for u in actors.values():
		var delta = (Vector2(p)-u.pos).abs()
		var r = DATA[u.kind].get("radius",0)
		if maxf(delta.x,delta.y) < radius+r+0.95:
			return "Ground occupied"
		if u.side==side and u.left<=0 and DATA[u.kind].has("radius") and delta.length()<=8+r:
			near = true
	return "" if near else "Build closer to your base"

func build(side,kind,p):
	var error = requirement(side,kind)
	if error=="":
		error = placement(side,kind,p)
	if error=="":
		gold[side] -= DATA[kind].cost
		spawn(kind,side,p,true)
	return error

func train(side,kind,preferred=0):
	var error = requirement(side,kind)
	if error!="":
		return error
	var sites = find(side,DATA[kind].from)
	var site = sites[0]
	for b in sites:
		if b.id==preferred and b.queue.size()<5:
			site = b
			break
		if b.queue.size()<site.queue.size():
			site = b
	if site.queue.size()>=5:
		return "Queue full"
	gold[side] -= DATA[kind].cost
	site.queue.append(kind)
	return ""

func cancel(site):
	if not site.queue.is_empty():
		gold[site.side] += DATA[site.queue.pop_back()].cost
		if site.queue.is_empty():
			site.work = 0

func production(b):
	if b.left>0:
		var d = DATA[b.kind]
		b.left = maxf(0,b.left-DT)
		b.hp = minf(d.hp,b.hp+DT*d.hp/d.time)
		if b.left==0:
			events.append(["ready",b])
	elif not b.queue.is_empty():
		b.work += DT
		var kind = b.queue.front()
		if b.work>=DATA[kind].time:
			var tile = Vector2i(b.pos)+Vector2i(0,DATA[b.kind].radius+1)
			var unit = spawn(kind,b.side,land.nearest(tile))
			b.queue.pop_front()
			b.work = 0
			if b.rally!=null and kind!="Cart":
				unit.mode = "march"
				unit.goal = b.rally
			events.append(["ready",unit])

func travel(u,p,radius=-1):
	var step = land.next_step(u.pos,p,radius)
	var old = u.pos
	u.pos = u.pos.move_toward(step,DT*DATA[u.kind].speed)
	u.walking = u.pos!=old
	if absf(u.pos.x-old.x)>0.01:
		u.face = signf(u.pos.x-old.x)
	return u.pos==step and (radius>=0 or step==Vector2(p))

func harvest(u):
	var tile = Vector2i(u.pos.round())
	if u.cargo>0:
		var best = INF
		var dest = null
		for b in [castles[u.side]]+find(u.side,"Depot"):
			var dist = land.field(Vector2i(b.pos),DATA[b.kind].radius).get(tile,INF)
			if dist<best:
				dest = b
				best = dist
		if best==0:
			gold[u.side] += u.cargo
			income[u.side] += u.cargo
			u.cargo = 0
			events.append(["gold",u])
		elif dest:
			travel(u,Vector2i(dest.pos),DATA[dest.kind].radius)
		return
	if u.mine==null or land.mines.get(u.mine,0)<=0:
		var best = INF
		u.mine = null
		for p in land.mines:
			if land.mines[p]>0:
				var dist = land.field(p).get(tile,INF)
				if dist<best:
					best = dist
					u.mine = p
	if u.mine==null:
		return
	if tile==u.mine:
		u.loading += DT
		if u.loading>=4:
			u.loading = 0.0
			u.cargo = mini(75,land.mines[u.mine])
			land.mines[u.mine] -= u.cargo
	else:
		travel(u,u.mine)

func step():
	events.clear()
	if winner>=0:
		return
	tick += 1
	for u in actors.values():
		u.walking = false
		if DATA[u.kind].has("radius"):
			production(u)
		elif u.mode=="harvest":
			harvest(u)
