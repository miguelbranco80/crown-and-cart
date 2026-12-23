extends "res://art/mesh.gd"

func fir(paint,ice=false):
	var bark=Color("553520")
	detail=Vector2(1,0)
	taper(Vector3.DOWN*.29,.082,.029,2.6,bark,7)
	for i in 5:
		var h=.34+i*.384
		var r=.78-i*.117
		var crown=Vector3(0,h+.979-i*.074,0)
		for j in 18:
			var v=ray(j,18,i*1.1)
			var w=ray(j+1,18,i*1.1)
			var a=v*r*(1. if j%2==1 else .69)+Vector3.UP*(h+(.13 if j%2==0 else 0.))
			var b=w*r*(1. if j%2==0 else .69)+Vector3.UP*(h+(.13 if j%2==1 else 0.))
			var c=paint.lightened(rng.randf_range(-.085,.03)+i*.033)
			detail=Vector2(6,.26+i*.08)
			tri(a,b,crown,c)
			tri(b,a,Vector3.UP*(h+.05),c.darkened(.5))
			if ice:
				tri(a.lerp(crown,.29),b.lerp(crown,.28),crown+Vector3.UP*.06,Color("dde5db"))
			if j%2==0:
				var tip=a.lerp(b,.47)+v*.097-Vector3.UP*.096
				tri(tip,b,crown.lerp(a,.32),c.darkened(.12))
				tri(a,tip,crown.lerp(a,.32),c)

func oak(col):
	detail=Vector2(1,0)
	var bark=Color("69472a")
	taper(Vector3.DOWN*.285,.155,.067,1.83,bark,8,.64)
	for i in 6:
		var p=ray(i,6)*rng.randf_range(.39,.695)+Vector3.UP*rng.randf_range(1.19,1.77)
		detail=Vector2(1,0)
		rod(Vector3.UP*.657,p,.064,bark,4,.031)
		rod(Vector3.UP*.26,ray(i,6)*.36-Vector3.UP*.067,.072,bark,4,.036)
		detail=Vector2(6,.8)
		oval(p,Vector3(.55,.553,.51),col.darkened(.05+rng.randf()*.17),6,4,.155,.39)
		for j in 3:
			var mid=p+ray(j,3,i)*.37+Vector3.UP*(.126+rng.randf()*.237)
			oval(mid,Vector3(.39,.376,.379),col.lightened(rng.randf_range(-.084,.103)),5,3,.195,.55)
	oval(Vector3.UP*2.049,Vector3(.75,.63,.76),col,7,4,.17,.64)

func bush(c):
	detail=Vector2(6,.31)
	for i in 5:
		var t=ray(i,5)*.14+Vector3.UP*rng.randf_range(.076,.163)
		oval(t,Vector3(.181,.203,.173),c.darkened(rng.randf()*.2),5,3,.234,.53)

func pebble(c):
	oval(Vector3.ZERO,Vector3(.76,.68,.734),c,5,3,.24,.69)

func crag(c,snow=false):
	var radius=Vector3(.64,.73,.69)
	for i in 4:
		var v=(ray(i,4)*.407 if i else Vector3.ZERO)
		var scale=rng.randf_range(.34,.593) if i else 1.
		oval(v,radius*scale,c.darkened(rng.randf_range(-.073,.204)),7,5,.316,.52)
	if snow:
		oval(Vector3.UP*.528,Vector3(.591,.209,.611),Color("ecf5ef"),7,4,.154)

func blades(color,flowers):
	for i in (8 if flowers else 6):
		var dir=ray(i,7,rng.randf()*.44)
		var p=dir*rng.randf_range(.01,.11)
		var side=dir.cross(Vector3.UP)*.026
		var top=p+dir*rng.randf_range(.021,.104)+Vector3.UP*rng.randf_range(.074,.247)
		detail=Vector2(6,.19)
		tri(p-side,p+side,top,color.darkened(rng.randf()*.27))
		if flowers and i%2==0:
			oval(top,Vector3(.046,.03,.041),[Color("ffe3a5"),Color("f6be3d"),Color("a0a1ef")][(i/2)%3],4,2)

func reed():
	for i in 9:
		var v=ray(i,9)
		var a=v*.126-Vector3.UP*.102
		var b=a+Vector3.UP*rng.randf_range(.392,.696)+v*.087
		detail=Vector2(6,.56)
		quad(a,a+v.cross(Vector3.UP)*.033,b+v.cross(Vector3.UP)*.031,b,Color("84963c"),.41)
		if i%3==0:rod(b,b+Vector3.UP*.128,.026,Color("8e5027"),4)
