extends "res://art/masonry.gd"
const PLASTER=Color("eacfa1")
const BARK=Color("69391f")
const HAY=Color("dfac41")
const HUB=Vector3(-.31,1.9,.19)
const GREEN=Color("627545")

func barrel(p,r=.16):
	var old=shift(p)
	detail=TIMBER
	taper(Vector3.ZERO,r*.88,r,r*1.38,CEDAR,10)
	taper(U*r*1.38,r,r*.88,r*1.19,CEDAR,10)
	detail=METAL
	for i in [.26,1.28,2.13]:
		taper(U*(r*i),r*(1.03 if i==1.28 else .98),r*(1.03 if i==1.28 else .98),r*.24,IRON,10)
	frame=old

func crate(p,w):
	var old=shift(p)
	detail=TIMBER
	block(0,0,0,w,w,w,CEDAR)
	for i in 4:
		var prev=shift(Vector3.ZERO,i*PI/2)
		for j in [0,w*.87]:
			block(0,j,w*.5,w,w*.13,w*.084,ASH)
		beam(Vector3(-w*.4,.06,w*.53),Vector3(w*.4,w-.06,w*.53),.046,ASH)
		frame=prev
	frame=old

func fence(a,b,count):
	detail=TIMBER
	for i in count+1:
		var p=a.lerp(b,float(i)/count)
		box(p+U*.16,Vector3(.061,.52,.061),CEDAR)
		box(p+U*.42,Vector3(.079,.036,.079),ASH)
	for y in [.135,.32]:
		beam(a+U*y,b+U*y,.052,POST)

func floor_pad():
	detail=STONE
	block(0,-.32,0,2.77,.37,2.59,BLOCK,.52)
	block(0,.043,0,2.69,.047,2.56,Color("af8656"))

func gable(w,d,h,rise,paint):
	# Eaves and ridgeline run north-south.
	var y=h+rise
	detail=TIMBER
	block(0,.03,0,w,h-.035,d,PLASTER)
	for z in [d/2,-d/2]:
		tri(Vector3(-w/2,h,z),Vector3(w/2,h,z),Vector3(0,y,z),PLASTER)
		for x in [-w*.48,0,w*.48]:
			block(x,.07,z,.082,(y if x==0 else h)-.04,.098,POST)
		for gy in [.12,h*.5,h-.09]:
			block(0,gy,z,w,.092,.091,POST)
		for k in [-1,1]:
			beam(Vector3(k*w*.45,h,z),Vector3(k*w*.1,y-.135,z),.068,BARK)
			beam(Vector3(k*w*.5,h*.53,z),Vector3(k*w*.25,h-.05,z),.059,BARK)
	for k in [-1,1]:
		for i in 5:
			var f=i*.25
			var z=d*(f-.5)
			block(k*w*.5,.07,z,.07,h-.05,.094,POST)
			if i<4:
				var dir=shift(Vector3(k*w*.5,0,z+d*.125),k*PI/2)
				aperture(0,h*.54,0,d*.089,h*.23)
				frame=dir
		for gy in [.12,h*.44,h-.125]:
			block(k*w*.5,gy,0,.078,.092,d,POST)
		var ridge=Vector3(0,y+.1,d*.5+.175)
		var eave=Vector3(k*(w*.5+.17),h-.048,d*.5+.175)
		var back=Vector3(0,0,d+.35)
		detail=ROOF
		quad(eave,eave-back,ridge-back,ridge,paint,.84)
		detail=TIMBER
		beam(eave,eave-back,.083,BARK)
		for v in [0.0,d+.35]:
			beam(eave-FORWARD*v,ridge-FORWARD*v,.089,ASH)
	detail=ROOF
	beam(Vector3(0,y+.1,d*.5+.19),Vector3(0,y+.1,-d*.5-.19),.096,paint.lightened(.19))

func hall():
	floor_pad()
	var old=shift(Vector3(-.16,.02,-.31))
	gable(1.69,1.64,1.33,.93,roof)
	door_arch(0,.06,.86,.61,.57)
	for s in [-1,1]:
		standard(s*.64,1.26,.91,.28,.6)
	detail=METAL
	rod(Vector3(0,1.64,.88),Vector3(0,1.64,.96),.236,GILT,16)
	rod(Vector3(0,1.64,.96),Vector3(0,1.64,.99),.2,dye,16)
	for k in [-1,1]:
		beam(Vector3(k*.156,1.49,1.),Vector3(-k*.156,1.79,1.),.042,IVORY)
		beam(Vector3(k*.07,1.49,1.),Vector3(k*.147,1.57,1.),.028,GILT)
	flags(0,2.39,-.3,.69)
	frame=old
	for x in [-1.1,.79]:
		for j in 4:
			var base=Vector3(x+.065*j,.08,.86)
			rod(base,base+Vector3(.1*j-.15,1.09,0),.018,POST)
			rod(base+Vector3(.1*j-.15,1.09,0),base+Vector3(.11*j-.16,1.27,0),.042,IRON,5,0.)
		beam(Vector3(x-.073,.49,.89),Vector3(x+.26,.49,.89),.066,CEDAR)
	for i in 2:
		var p=Vector3(1.095,.52,-.74+i*.72)
		beam(p-U*.45,p,.062,BARK)
		for j in 4:
			rod(p+FORWARD*.021*j,p+FORWARD*.021*(j+1),.23-j*.051,IVORY if j%2==0 else dye,14)
	for i in range(3):
		block(-.16,.1,.77+i*.149,.84,.1-.027*i,.144,LIMESTONE)

func farm():
	detail=STONE
	var p=Vector3(-.31,0,-.39)
	taper(p-U*.38,.615,.584,.71,BLOCK,12)
	taper(p+U*.19,.536,.336,1.88,PLASTER,12,.72)
	taper(p+U*1.42,.492,.492,.087,POST,12)
	taper(p+U*2.02,.47,.451,.14,POST,12)
	detail=ROOF
	taper(p+U*2.16,.586,.101,.67,TILE,12)
	flags(p.x,2.79,p.z,.42)
	door_arch(p.x,0,p.z+.5,.34,.47)
	for i in range(0,8,2):
		var prev=shift(p,i*PI/4)
		aperture(0,.95,.441,.139,.247)
		frame=prev
	fence(Vector3(-1.31,0,1.25),Vector3(1.31,0,1.25),6)
	fence(Vector3(1.31,0,1.25),Vector3(1.31,0,-1.21),6)
	fence(Vector3(-1.31,0,1.25),Vector3(-1.31,0,-1.21),6)
	detail=Vector2.ZERO
	for row in 9:
		for k in 17:
			var v=Vector3(-1.17+k*.139,.0,-1.09+row*.265)
			if v.z<.36 and v.x>-.98 and v.x<.36:continue
			box(v+U*.071,Vector3(.145,.205,.227),Color("976527"))
			for stalk in 3:
				var c=HAY.lerp(IVORY,rng.randf()*.56)
				var h=rng.randf_range(.32,.49)
				var q=v+Vector3(rng.randf_range(-.056,.056),0,rng.randf_range(-.105,.105))
				detail=Vector2(6,.35)
				quad(q-Vector3(.034,-.12,0),q+Vector3(.034,.12,0),q+Vector3(.084,h,0),q+Vector3(.012,h+.05,0),c,.55)
	detail=TIMBER
	rod(HUB-FORWARD*.28,HUB,.108,POST,9)

func sails():
	# Rigid rotor with a hub pin and four braced linen panels.
	for i in 4:
		var prev=frame
		frame=Transform3D(Basis(FORWARD,i*PI/2.),Vector3.ZERO)
		detail=TIMBER
		block(0,0,.005,.059,1.24,.056,POST)
		block(.119,.42,0,.224,.76,.026,IVORY)
		for j in 6:
			block(.11,.4+j*.156,.02,.276,.025,.028,ASH)
		block(.228,.4,.024,.036,.82,.038,CEDAR)
		block(.119,1.08,.019,.21,.1,.031,dye)
		frame=prev
	detail=METAL
	rod(Vector3.ZERO,FORWARD*.147,.14,CEDAR,10)
	oval(FORWARD*.134,Vector3.ONE*.071,GILT,7,4)

func stable():
	floor_pad()
	var old=shift(Vector3(0,.063,-.5),PI/2)
	gable(1.085,2.21,.996,.534,TILE)
	frame=old
	for i in 3:
		var x=-.72+i*.72
		detail=TIMBER
		block(x,.09,.082,.62,.83,.095,NIGHT)
		for k in 6:
			block(x-.242+k*.096,.11,.147,.091,.36,.068,CEDAR)
		block(x,.41,.177,.623,.066,.104,ASH)
		if i!=1:
			detail=Vector2.ZERO
			var c=Color("8a482d") if i==0 else Color("b78b57")
			oval(Vector3(x,.707,.209),Vector3(.115,.157,.196),c,9,6)
			oval(Vector3(x,.584,.358),Vector3(.098,.087,.142),c.darkened(.31),9,5)
			for j in [-1,1]:
				taper(Vector3(x+j*.078,.809,.157),.046,.013,.135,c,5)
				oval(Vector3(x+j*.095,.73,.294),Vector3.ONE*.022,NIGHT,6,4)
			beam(Vector3(x,.784,.335),Vector3(x,.635,.427),.039,IVORY)
	for i in [-1,1]:
		fence(Vector3(i*1.19,.09,.18),Vector3(i*1.19,.09,1.12),3)
		fence(Vector3(i*1.19,.09,1.12),Vector3(i*.44,.09,1.12),2)
		for j in 3:
			block(.71*i,.09,.56+j*.151,.44,.245,.14,HAY)
	standard(0,1.17,.205,.31,.46)
	flags(-.82,1.68,-.5,.69)
