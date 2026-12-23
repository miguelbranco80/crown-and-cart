extends "res://view/miniatures.gd"
const Land = preload("res://engine/land.gd")
const TYPE = preload("res://fonts/DejaVuSerifCondensed-Bold.ttf")
const NAVY = Color("11212b")
const PANEL = Color("1d333d")
const TEAL = Color("30515a")
const FAINT = Color("acc3bf")
const TRIM = Color("8f784d")
const MINT = Color("89e3bb")
const DIFFICULTIES = ["Squire","Knight","Baron"]
var ui
var buttons = []
var mouse = Vector2.ZERO

func label(x,y,value,size=16,c=WHITE,title=false,width=-1):
	var font = TYPE if title else ThemeDB.fallback_font
	var alignment = HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font,Vector2(x,y),str(value),alignment,width,size,c)

func button(x,y,w,h,value,action,selected=false,primary=false):
	var rect = Rect2(x,y,w,h)
	var hover = rect.has_point(mouse)
	var bg = GOLD if primary else TEAL if selected else PANEL
	bar(x,y,w,h,bg.lightened(0.1) if hover else bg,GOLD if selected or primary or hover else TEAL)
	label(x,y+h/2.0+6,value,19 if primary else 16,NAVY if primary else WHITE,primary,w)
	buttons.append([rect,action])

func map_view(land,x,y,scale,preview=false):
	var w = 60*scale
	var h = 40*scale
	bar(x,y,w,h,Color("718a51"),TRIM)
	for t in land.terrain:
		var tint = {"pine":"31573a","water":"317b9b","bridge":"cd9d67","rock":"56595d"}[land.terrain[t]]
		box(x+t.x*scale,y+t.y*scale,scale+0.25,scale+0.25,Color(tint))
	for t in land.mines:
		if land.mines[t]>0:
			oval(x+(t.x+0.5)*scale,y+(t.y+0.5)*scale,3,3,GOLD,true)
	if preview:
		for i in 2:
			var pos = land.homes[i]*scale
			bar(x+pos.x-6,y+pos.y-6,14,14,BLUE if i==0 else RED,WHITE)

func crown(x,y,s):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*s)
	polygon([-25,-10,-12,0,0,-17,12,0,25,-10,19,11,-19,11],GOLD,true)
	bar(-20,13,40,5,LIGHT)
	polygon([-4,4,0,-2,4,4,0,9],NAVY)
	draw_set_transform(Vector2.ZERO)

func landscape():
	for i in 100:
		box(0,i*7.2,1280,8,Color("5498ab").lerp(Color("ffe0a2"),minf(1,i/53.0)))
	for i in range(5,0,-1):
		oval(624,260,90+i*20,90+i*20,Color("fff1bd1b"))
	oval(624,260,88,88,Color("fff6c4"))
	for i in 12:
		var x = (i*319+clock*3) as int % 1150 - 100
		var y = 105+i*53%212
		oval(x,y,68,5,Color("fff0cd85"))
		oval(x+39,y-8,52,8,Color("fff0cd85"))
	for i in 3:
		var c = [Color("9da794"),Color("658e83"),Color("427675")][i]
		for j in 8:
			var x = j*152-i*64
			var y = 224+i*61+sin(j*14.2+i)*63
			polygon([x-206,510,x-80,y+60,x-42,y+44,x,y,x+65,y+73,x+96,y+83,x+221,510],c)
			if i==0:
				polygon([x-42,y+44,x,y,x+52,y+58,x+12,y+33,x+19,y+50,x-10,y+30],Color("ffebc6"))
	for i in 5:
		var x = 577+i*29
		var y = 189+sin(i*1.2)*14
		line(x,y,x+6,y+4,NAVY,2)
		line(x+6,y+4,x+14,y-2,NAVY,2)
	oval(530,570,684,168,Color("769453"))
	oval(610,632,780,183,Color("a0ad54"))
	oval(114,579,523,125,Color("819849"))
	box(0,566,900,154,Color("819849"))
	polygon([297,482,333,482,431,552,599,596,810,720,364,720,397,640,303,546],Color("d1a85f"))
	for i in 120:
		var x = i*137%850
		var y = 487+i*59%260
		line(x,y,x+7,y-4,Color("f4dc8266"),3)
	cloth = BLUE
	draw_set_transform(Vector2(300,430),0,Vector2.ONE*1.28)
	castle()
	for i in 2:
		draw_set_transform(Vector2(558+i*107,459+i*30),0,Vector2.ONE*(0.8+i*0.24))
		house("Farm" if i==0 else "Hall")
	for i in 3:
		draw_set_transform(Vector2(106+i*120,535+i*22),0,Vector2.ONE*2.1)
		troop("Pike" if i!=1 else "Bow",true)
	draw_set_transform(Vector2(508,602),0,Vector2.ONE*3.3)
	troop("Cart",true,0,true)
	draw_set_transform(Vector2(688,652),0,Vector2.ONE*4.1)
	troop("Rider",true)
	draw_set_transform(Vector2.ZERO)
	for i in 10:
		oval(i*80,735+sin(i)*44,138,52,Color("214539"))
	for i in 12:
		var x = i*19-20
		var y = 710-i*8%60
		line(x,y+64,x+7,y,Color("426544"),5)
		oval(x+7,y,5,5,GOLD)
	box(0,0,850,144,Color("11212be6"))
	crown(90,70,1.55)
	label(154,85,"Crown & Cart",66,WHITE,true)
	label(160,119,"M E D I E V A L     •     S K I R M I S H",16,GOLD)

func menu():
	landscape()
	box(814,0,466,720,NAVY)
	box(815,0,3,720,TRIM)
	box(823,0,1,720,TRIM)
	label(858,59,"Choose your field",31,WHITE,true)
	label(858,93,"Destroy the rival castle. Protect your own.",16,FAINT)
	for i in 4:
		button(858+i%2*195,119+floori(i/2.0)*53,182,42,Land.TITLES[i],"map"+str(i),ui.map_id==i)
	map_view(ui.preview,898,243,5,true)
	label(830,479,Land.NOTES[ui.map_id],14,WHITE,false,441)
	label(858,519,"RIVAL LORD",14,GOLD)
	for i in 3:
		button(858+i*130,537,117,39,DIFFICULTIES[i],"level"+str(i),ui.level==i)
	button(858,602,377,55,"Begin skirmish","start",false,true)
	button(858,675,182,32,"Field guide","help")
	button(1053,675,182,32,"Quit","quit")

func _draw():
	mouse = get_global_mouse_position()
	buttons.clear()
	if ui.state=="menu":
		menu()
