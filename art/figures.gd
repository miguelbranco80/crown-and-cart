extends "res://art/village.gd"
## Each entry records a local joint pivot and its mesh. Blueprints are shared
## between all units of a type, only transforms are unique to each actor.
const SKIN=Color("d19360")
const CHAIN=Color("536576")
const PLATE=Color("acc1cb")
const LEATHER=Color("663b25")
const BLACK=Color("251d20")
const X=Vector3.RIGHT
const Z=Vector3.BACK
var parts=[]

func joint(id:String,parent:String,at=Vector3.ZERO):
	parts.append([id,parent,at,mesh()])
	vertices=PackedVector3Array()
	normals=PackedVector3Array()
	colors=PackedColorArray()
	params=PackedVector2Array()
	indices=PackedInt32Array()
	detail=Vector2.ZERO
	frame=Transform3D.IDENTITY

func segment(a,b,r,s,c):
	rod(a,b,r,c,7,s)

func shield():
	detail=METAL
	# Heater shield with a reinforced perimeter, blue or red enamel and a star.
	for layer in 3:
		var t=[1.0,.91,.83][layer]
		var col=[IRON,GILT,dye][layer]
		var z=.011*layer
		var a=Vector3(-.137,.155,z)
		var b=Vector3(.137,.155,z)
		var c=Vector3(.108,-.061,z+.021)
		var d=Vector3(0,-.184,z+.032)
		var e=Vector3(-.108,-.061,z+.021)
		quad(e*t,c*t,b*t,a*t,col)
		tri(e*t,d*t,c*t,col)
	detail=Vector2.ZERO
	var mid=Vector3(0,.03,.047)
	for i in 8:
		var r=.103 if i%2==0 else .034
		var s=.034 if i%2==0 else .103
		var p=Vector3(cos(i*PI/4),sin(i*PI/4),0)*r
		var q=Vector3(cos((i+1)*PI/4),sin((i+1)*PI/4),0)*s
		tri(mid,mid+p,mid+q,IVORY)
	oval(mid+Z*.006,Vector3.ONE*.024,GILT,6,4)

func head(kind):
	var is_bow=kind=="Bow"
	detail=Vector2.ZERO
	oval(Vector3(0,.022,.008),Vector3(.082,.103,.081),SKIN,9,6)
	oval(Vector3(0,.012,.083),Vector3(.018,.023,.019),SKIN,6,4)
	for s in [-1,1]:
		oval(Vector3(s*.03,.035,.086),Vector3(.014,.009,.006),BLACK,5,3)
	if is_bow:
		oval(Vector3(0,.031,-.033),Vector3(.108,.123,.107),dye,9,6)
		oval(Vector3(0,.084,.023),Vector3(.106,.068,.093),dye,9,5)
		segment(Vector3(0,.125,0),Vector3(0,.13,-.159),.059,.006,velvet)
		segment(Vector3(0,.095,0),Vector3(.093,.193,-.122),.026,.0,GILT)
		oval(Vector3(0,-.037,.059),Vector3(.055,.051,.034),LEATHER,7,4)
	else:
		detail=METAL
		oval(Vector3(0,.022,-.023),Vector3(.104,.112,.094),CHAIN,9,6)
		taper(U*.032,.112,.094,.072,PLATE,10)
		oval(U*.089,Vector3(.10,.062,.099),PLATE,10,5)
		taper(U*.035,.126,.119,.022,GILT,10)
		if kind=="Rider":
			taper(U*-.058,.076,.11,.078,PLATE,10)
			for i in range(-2,3):
				block(i*.023,-.041,.09-abs(i)*.006,.009,.043,.012,NIGHT)
		block(0,-.004,.109,.023,.087,.021,PLATE)
		detail=Vector2.ZERO
		segment(U*.128,U*.219,.026,.046,pennant)
		segment(U*.205,Vector3(0,.211,-.112),.052,.039,pennant)
		segment(Vector3(0,.211,-.112),Vector3(0,.102,-.195),.046,.014,dye)

func bow():
	detail=TIMBER
	for s in [-1,1]:
		var a=Vector3(0,.04,0)
		for j in 5:
			var t=(j+1)/5.
			var b=Vector3(0,.04+s*t*.37,-.173*t*t+.018*sin(t*PI))
			segment(a,b,.018-t*.006,.018-t*.007,ASH)
			a=b
		segment(a,Vector3(0,.04,-.249),.004,.003,IVORY)
	rod(Vector3(0,.04,-.249),Vector3(0,.04,.238),.008,POST)
	segment(Vector3(0,.04,.238),Vector3(0,.04,.3),.024,.0,PLATE)

func lance(knight):
	detail=TIMBER
	var length=1.41 if knight else 1.12
	segment(U*-.48,U*length,.023,.016,ASH)
	detail=METAL
	taper(U*(length-.136),.031,.029,.139,IRON,6)
	taper(U*length,.053,0,.208,PLATE,5)
	detail=Vector2.ZERO
	if knight:
		var a=U*(length-.06)
		tri(a,a-U*.168,a-U*.19-Z*.35,dye)
		tri(a,a-U*.036,a-U*.14-Z*.34,GILT)
	else:
		taper(U*(length-.149),.033,.033,.044,GILT,6)

func human(kind):
	var ride=kind=="Rider"
	var ranged=kind=="Bow"
	# Hips, breastplate and belt.
	oval(Vector3(0,.137,0),Vector3(.139,.163,.09),dye,9,6)
	taper(-U*.077,.144,.102,.15,dye,10)
	taper(-U*.077,.149,.148,.022,GILT,10)
	taper(U*.022,.123,.124,.041,LEATHER,10)
	box(Vector3(0,.044,.123),Vector3(.053,.047,.023),GILT)
	detail=METAL
	taper(U*.177,.126,.146,.079,CHAIN if ranged else PLATE,10)
	taper(U*.248,.152,.103,.05,velvet if ranged else CHAIN,10)
	block(0,.107,.092,.108,.162,.023,dye)
	block(0,.149,.113,.032,.113,.009,IVORY)
	detail=Vector2.ZERO
	if ranged:
		segment(Vector3(.056,-.021,-.113),Vector3(.111,.309,-.144),.048,.051,LEATHER)
		for j in 4:
			var a=Vector3(.095+j*.018,.25,-.136)
			var p=a+Vector3(0,.141+.023*(j%2),-.008)
			segment(a,p,.007,.007,ASH)
			segment(p,p+U*.046,.013,.006,IVORY)
	joint("body","saddle" if ride else "",Vector3.ZERO if ride else U*.477)
	head(kind)
	joint("head","body",U*.364)
	# Short flowing surcoat.
	quad(Vector3(-.193,-.306,-.136),Vector3(.193,-.306,-.136),Vector3(.113,0,0),Vector3(-.113,0,0),dye,.58)
	quad(Vector3(-.193,-.308,-.14),Vector3(.193,-.308,-.14),Vector3(.188,-.286,-.129),Vector3(-.188,-.286,-.129),GILT)
	joint("cloak","body",Vector3(0,.25,-.084))
	for s in [-1,1]:
		var suffix=str(s)
		detail=METAL
		oval(Vector3.ZERO,Vector3(.078,.076,.079),LEATHER if ranged else PLATE,8,5)
		segment(Vector3.ZERO,-U*.167,.055,.041,dye)
		segment(-U*.134,-U*.164,.048,.052,GILT if not ranged else LEATHER)
		joint("arm"+suffix,"body",Vector3(s*.142,.23,0))
		detail=METAL
		segment(Vector3.ZERO,-U*.153,.046,.033,LEATHER if ranged else CHAIN)
		segment(-U*.054,-U*.093,.052,.041,PLATE if not ranged else ASH)
		oval(-U*.168,Vector3(.046,.052,.05),LEATHER,7,5)
		joint("wrist"+suffix,"arm"+suffix,-U*.159)
		detail=METAL
		segment(Vector3.ZERO,-U*.207,.061,.047,CHAIN)
		oval(-U*.195,Vector3(.052,.054,.066),PLATE if not ranged else LEATHER,7,5)
		joint("thigh"+suffix,"body",Vector3(s*(.162 if ride else .069),0,0))
		segment(Vector3.ZERO,-U*.185,.052,.034,LEATHER)
		segment(-U*.021,-U*.061,.055,.053,ASH if ranged else PLATE)
		oval(Vector3(0,-.203,.022),Vector3(.048,.048,.093),BLACK,7,4)
		joint("boot"+suffix,"thigh"+suffix,-U*.208)
	if ranged:
		bow()
		joint("bow","wrist1",Vector3(0,-.178,.007))
	else:
		lance(ride)
		joint("pike","wrist-1",Vector3(-.016,-.171,.031))
		shield()
		joint("shield","wrist1",Vector3(.031,-.181,-.021))
