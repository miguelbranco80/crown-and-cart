extends Node2D
const DATA=preload("res://engine/rules.gd").DATA
const HEIGHTS={"Castle":4.7,"Tower":3.2,"Hall":2.7,"Farm":2.86,"Depot":1.92,"Stable":1.96,"Works":2.82,"Pike":1.42,"Bow":1.02,"Rider":1.75,"Ram":.94,"Cart":.99}
const INK=Color("16181f")
const GOLD=Color("f6c964")
const MINT=Color("a4ffca")
const SCARLET=Color("ff765e")
var clock=0.
var stage
var ui
var game
var effects = []
var fog: ImageTexture
var visible_cells := {}
var explored := {}
var previous := {}
var blend = 0.0


func sight():
	visible_cells.clear()
	var mask = Image.create(60, 40, false, Image.FORMAT_RGBA8)
	mask.fill(Color("0d182ddd"))
	for p in explored:
		mask.set_pixelv(p, Color("0d182d7c"))
	for u in game.actors.values():
		if u.side != 0:
			continue
		var r = 11 if u.kind == "Castle" else 9 if u.kind in ["Rider", "Tower"] else 7
		var center = Vector2i(u.pos.round())
		for y in range(maxi(0, center.y - r), mini(40, center.y + r + 1)):
			for x in range(maxi(0, center.x - r), mini(60, center.x + r + 1)):
				var p = Vector2i(x, y)
				if center.distance_squared_to(p) <= r * r:
					explored[p] = true
					visible_cells[p] = true
					mask.set_pixelv(p, Color.TRANSPARENT)
	if fog:
		fog.update(mask)
	else:
		fog = ImageTexture.create_from_image(mask)


func known(u):
	return u.side == 0 or u.kind == "Castle" or visible_cells.has(Vector2i(u.pos.round()))


func interpolated(u):
	return previous.get(u.id,u.pos).lerp(u.pos,blend)

func screen_pos(u):
	return stage.project(stage.surface.world(interpolated(u)))

func pick(screen):
	var best=INF
	var result=null
	var ground=stage.pick_ground(screen)
	for u in game.actors.values():
		if not known(u):continue
		var local=(screen-screen_pos(u))/stage.pixels
		var d=DATA[u.kind]
		if d.has("radius"):
			var r=d.radius+.48
			var base=(ground-u.pos).abs()
			if maxf(base.x,base.y)>r and (absf(local.x)>r*.8 or local.y>0 or local.y< -HEIGHTS[u.kind]*cos(stage.pitch)):
				continue
			if best>2.+base.length():
				best=2.+base.length()
				result=u
		else:
			var wide=u.kind in ["Rider","Ram","Cart"]
			var scale=Vector2(.59 if wide else .33,.7 if wide else .47)
			var score=((local+Vector2(0,scale.y*.61))/scale).length()
			if score<1.13 and score<best:
				best=score
				result=u
	return result

func add_effect(kind,p,q=Vector2.ZERO):
	effects.append({kind=kind,p=p,q=q,age=0.0})

func animate(dt):
	clock+=dt
	for i in range(effects.size()-1,-1,-1):
		effects[i].age+=dt
		if effects[i].age>.81:effects.remove_at(i)
	stage.time(clock)
	stage.company.sync(self,dt)
	stage.effects.update(self,dt)
	stage.company.place_ghost(ui.placing if ui.over_field() else "",ui.cursor_cell())

func shape(p,r,square=false):
	var pts=PackedVector2Array()
	if square:
		var corners=[Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]
		for corner in 4:
			for j in 10:
				var point=corners[corner].lerp(corners[(corner+1)%4],j/10.)
				pts.append(stage.project(stage.surface.world(p+point*r,.029)))
	else:
		for j in 64:
			var point=p+Vector2.from_angle(j*TAU/64.)*r
			pts.append(stage.project(stage.surface.world(point,.024)))
	pts.append(pts[0])
	return pts

func outline(u):
	var d=DATA[u.kind]
	var selected=ui.selected.has(u.id)
	var hovered=ui.hover==u.id
	var r=d.get("radius",-1)
	var p=interpolated(u)
	var xy=screen_pos(u)
	var structure=r>=0
	var tint=MINT if u.side==0 else SCARLET
	if hovered or selected:
		var ring=shape(p,r+.46 if structure else .48 if u.kind in ["Cart","Ram","Rider"] else .339,structure)
		draw_polyline(ring,Color("112016a1"),3.1,true)
		draw_polyline(ring,tint,1.46,true)
		if selected and structure and d.has("damage"):
			var area=shape(p,d.reach)
			for j in 32:
				draw_line(area[j*2],area[j*2+1],Color("fff5cc9b"),1.49,true)
		if selected and u.rally!=null:
			var mark=stage.project(stage.surface.world(u.rally))
			draw_dashed_line(xy,mark,Color("ffe9a988"),1.39,6.)
			draw_line(mark,mark-Vector2(0,30),INK,3)
			draw_colored_polygon(PackedVector2Array([mark-Vector2(0,30),mark+Vector2(17,-24),mark-Vector2(0,18)]),GOLD)
	if selected or hovered or u.left>0 or u.hp<d.hp or u.kind=="Castle":
		var offset=HEIGHTS[u.kind]*cos(stage.pitch)
		if u.left>0:offset*=maxf(.44,1.-u.left/d.time)
		var y=roundf(xy.y-offset*stage.pixels-7)
		if not ui.VIEW.grow(64).has_point(Vector2(xy.x,y)):return
		var w=88 if u.kind=="Castle" else 60 if structure else 34
		var x=roundf(xy.x-w/2.)
		var h=4 if structure else 3
		draw_rect(Rect2(x-1,y-1,w+2,h+2),INK)
		draw_rect(Rect2(x,y,w*clampf(u.hp/d.hp,0,1),h),Color("7bcf72") if u.side==0 else SCARLET)
		if u.left>0 or u.queue:
			var progress=1.-u.left/d.time if u.left>0 else u.work/DATA[u.queue[0]].time
			draw_rect(Rect2(x-1,y+h,w+2,5),INK)
			draw_rect(Rect2(x,y+h+1,w*progress,3),GOLD)
		if u.repairing:
			draw_line(Vector2(x-9,y-3),Vector2(x-9,y+7),MINT,3)
			draw_line(Vector2(x-14,y+2),Vector2(x-4,y+2),MINT,3)

func _draw():
	if not game:return
	for u in game.actors.values():
		if known(u):outline(u)
	for fx in effects:
		var r=fx.age/.81
		var p=stage.project(stage.surface.world(fx.p,.035))
		match fx.kind:
			"order":
				for j in 4:
					var dir=Vector2.from_angle(PI*.25+j*PI*.5)
					draw_line(p+dir*(9+23*r),p+dir*(17+24*r),Color(MINT,1-r),2.6,true)
			"gold":
				var pt=p-Vector2(17,49+r*39)
				draw_string_outline(ThemeDB.fallback_font,pt,"+75",-1,-1,17,4,Color(INK,1.-r))
				draw_string(ThemeDB.fallback_font,pt,"+75",-1,-1,17,Color(GOLD,1.-r))
	if ui.placing!="" and ui.over_field():
		var center=ui.cursor_cell()
		var c=Vector2(center)
		var size=DATA[ui.placing].radius+.5
		var valid=game.placement(0,ui.placing,center)==""
		var color=MINT if valid else SCARLET
		for u in game.actors.values():
			if u.side==0 and u.left<=0 and DATA[u.kind].has("radius"):
				draw_polyline(shape(u.pos,8.+DATA[u.kind].radius),Color("f7d78399"),1.35,true)
		for y in range(-3,4):
			for x in range(-3,4):
				draw_polyline(shape(c+Vector2(x,y),.5,true),Color("fffce432"),1.,true)
		var footprint=shape(c,size,true)
		draw_polyline(footprint,color,2.2,true)
		if not valid:
			var xy=stage.project(stage.surface.world(c,1.1))
			for a in [-1,1]:
				draw_line(xy-Vector2(19,a*19),xy+Vector2(19,a*19),SCARLET,4.,true)
