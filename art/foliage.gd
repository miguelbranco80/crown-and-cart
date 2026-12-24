extends "res://art/mesh.gd"

static func material(grain,vision=null):
	var m=ShaderMaterial.new()
	m.shader=preload("res://art/botany.gdshader")
	m.set_shader_parameter("sprig",preload("res://art/sprig.svg"))
	m.set_shader_parameter("needles",preload("res://art/needles.svg"))
	m.set_shader_parameter("grain",grain)
	if vision:m.set_shader_parameter("vision",vision)
	else:m.set_shader_parameter("clear_view",true)
	return m

func spray(root,tip,side,n,c,code):
	var k=vertices.size()
	for xy in [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]:
		detail=Vector2(code,0)+xy
		var p=root.lerp(tip,1.-xy.y)+side*(xy.x-.5)
		vertex(p,(n+Vector3.UP*.24+side*(xy.x-.5)*.34).normalized(),c.darkened(.145*xy.y))
	indices.append_array(PackedInt32Array([k,k+1,k+2,k,k+2,k+3]))

func leaves(center,r,c):
	for i in 8:
		var n=ray(i,8,center.z)
		n.y=rng.randf_range(-.34,1.04)
		n=n.normalized()
		var side=n.cross(Vector3.UP).normalized()
		var vertical=side.cross(n).normalized()
		var mid=center+n*r*.886
		spray(mid-vertical*r*.79,mid+vertical*r*.91,side*r*1.61,n,c.lightened(rng.randf_range(-.071,.084)),8.)
	detail=Vector2(6,.84)

func fir(paint,ice=false):
	var bark=Color("553520")
	detail=Vector2(1,0)
	taper(Vector3.DOWN*.29,.082,.029,2.6,bark,7)
	for i in 7:
		var h=.326+i*.295
		var r=.877-i*.097
		var crown=Vector3(0,h+.638-i*.024,0)
		detail=Vector2(6,.53)
		taper(Vector3.UP*(h+.14),r*.55,.001,.467,paint.darkened(.173),7)
		for j in 11:
			var outward=ray(j,11,i*.753)
			var side=outward.cross(Vector3.UP)
			var end=outward*r*rng.randf_range(.91,1.08)+Vector3.UP*(h+rng.randf_range(-.052,.151))
			var tip=crown-outward*.045
			var c=paint.lightened(rng.randf_range(-.079,.064)+i*.016)
			if ice:c=c.lerp(Color("ecf3ec"),rng.randf_range(.377,.847))
			var n=(outward+Vector3.UP*.736).normalized()
			spray(tip,end,side*r*.879,n,c,12.)
			spray(tip,end,Vector3.UP*r*.32+side*.193,n,c,12.)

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
		oval(p,Vector3(.46,.47,.44),col.darkened(.05+rng.randf()*.17),6,4,.155,.39)
		for j in 3:
			var mid=p+ray(j,3,i)*.37+Vector3.UP*(.126+rng.randf()*.237)
			oval(mid,Vector3(.314,.316,.309),col.lightened(rng.randf_range(-.084,.103)),5,3,.195,.55)
		leaves(p+Vector3.UP*.158,.734,col)
	oval(Vector3.UP*2.049,Vector3(.75,.63,.76),col,7,4,.17,.64)
	leaves(Vector3.UP*2.076,.779,col.lightened(.074))

func bush(c):
	detail=Vector2(6,.31)
	for i in 5:
		var t=ray(i,5)*.14+Vector3.UP*rng.randf_range(.076,.163)
		oval(t,Vector3(.181,.203,.173),c.darkened(rng.randf()*.2),5,3,.234,.53)

	leaves(Vector3.UP*.156,.352,c)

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
