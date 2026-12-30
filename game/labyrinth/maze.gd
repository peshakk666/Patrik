extends Node3D
const Gems=preload("res://pilgrimage/gems.gd")
const Places=preload("res://pilgrimage/sites.gd")
const NAMES=["Brána zapomnění","Údolí stínů","Myší průchod","Les kamenných věží","Zahrada ztracených duší","Katedrála ozvěn","Vyhlídka bezmeznosti","Jeskyně posledního tónu","Martinův kruh ticha"]
const LORE=[
	"Na první stuze ještě rozeznáš písmo. Kdybych zapomněl cestu, pověs mi na každé rozcestí kousek mé košile.",
	"Z druhé strany rokle se vrací tvůj krok. Chvíli jste na cestě dva.",
	"Na stěně jsou zářezy až po ramena. Patrik prošel pod nejnižším z nich.",
	"Skály vrhají dlouhé stíny. Někdo sem kdysi vyryl hodiny, které ukazují, kdy je čas odejít domů.",
	"Dvě postavy mlčky posunou kámen. Na lavici se právě uvolnilo třetí místo.",
	"Vítr se opírá do tří skulin. V jeskyni zopakuj jejich pořadí od nejhlubšího tónu přes nejvyšší ke střednímu.",
	"Vítr obrací světlejší strany listů k nebi. Vždycky tam byly.",
	"Po třetím tónu se ozve čtvrtý. Tentokrát to byla kapka. Necháváš jí poslední slovo.",
	"Pod stříškou leží růžová nit a dvě ladičky. Jedna je ohlazená přesně tam, kam dosáhne palec."]
const P=[Vector2(-40,-81),Vector2(-109,-165),Vector2(-179,-201),Vector2(-277,-237),Vector2(-364,-153),Vector2(-204,-123),Vector2(-136,-61),Vector2(-325,-324),Vector2(-72,-98)]
# Vertices are also used by the physical walkthrough test. Keep the original eastern approach.
const TRACKS=[
	[P[0],Vector2(-52,-94),Vector2(-62,-97.5),Vector2(-67,-98),P[8]],
	[P[0],Vector2(-44,-124),Vector2(-83,-144),P[1]],
	[P[1],Vector2(-141,-171),Vector2(-179,-184),P[2],Vector2(-179,-213),Vector2(-225,-223),P[3]],
	[P[3],Vector2(-322,-222),Vector2(-342,-179),P[4]],
	[P[4],Vector2(-334,-121),Vector2(-281,-146),Vector2(-237,-151),P[5]],
	[P[5],Vector2(-192,-86),Vector2(-169,-72),Vector2(-143,-94),Vector2(-136,-94),Vector2(-136,-91),P[6]],
	[P[5],Vector2(-159,-134),Vector2(-129,-141),P[1]],
	[P[3],Vector2(-273,-271),Vector2(-310,-287),P[7]],
	[P[4],Vector2(-401,-163),Vector2(-434,-136)],
	[P[1],Vector2(-80,-211),Vector2(-101,-265),Vector2(-67,-354)],
	[P[5],Vector2(-227,-196),P[3]],
	[P[1],Vector2(-78,-126),Vector2(-72,-118),Vector2(-72,-104),P[8]],
	[P[1],Vector2(-113,-157),Vector2(-123,-155)],
	[P[3],Vector2(-289,-245),Vector2(-297,-243)]]
const SPURS=["Na mechovém prahu","Okno do borovic"]

var geo
var w
var f
var stone=preload("res://labyrinth/stacks.gd").new()
var tiles={}
var ribbons={}
var corridors={}
var total=0
var shortcut
var resonance=[]
var last=-1
var last_point=Vector2.INF
var rose
var glint
var clock=0.

func setup(app,land):
	w=app
	geo=land
	f=land.f
	geo.maze=self
	rose=f.mat("e65b99",.49)
	glint=f.mat("97eddb",1.3)
	stone.setup(f)
	var rng=RandomNumberGenerator.new()
	rng.seed=1779
	for line in TRACKS:
		for i in range(1,line.size()):
			var a=line[i-1]
			var b=line[i]
			var tangent=(b-a).normalized()
			var count=ceili(a.distance_to(b)/9.)
			for j in count:
				var p=a.lerp(b,float(j)/count)
				var side=tangent.orthogonal()
				var pt=p+side*2.15
				if pt.distance_to(P[8])>8 and pt.distance_to(P[2])>7:add_at(ribbons,pt,pt)
				var key=geo.tile(p)
				for x in range(-1,2):
					for y in range(-1,2):
						var cell=key+Vector2i(x,y)
						if not corridors.has(cell):corridors[cell]=[]
						corridors[cell].append([p,p+tangent*a.distance_to(b)/count])
	var centers=[]
	for i in 1450:
		var p=Vector2(rng.randf_range(-425,-25),rng.randf_range(-355,-47))
		if p.x> -108 and p.y> -129:continue
		if p.x> -67 and p.y> -215:continue
		var k=rng.randi_range(0,23)
		var r=3.55+k%6*.88
		if reserved(p,r*1.72+1.6) or Places.reserved(p) or geo.soil.get_pixelv(geo.pixel(p.x,p.y)).r>.21:continue
		if p.distance_to(P[6])<39 or p.distance_to(P[7])<12:continue
		var ok=true
		for other in centers:
			if p.distance_squared_to(other)<156:ok=false;break
		if not ok:continue
		add_at(tiles,p,[p,k,rng.randf()*TAU])
		centers.append(p)
		total+=1
		if total>=255:break
	for i in SPURS.size():
		var end=TRACKS[12+i][-1]
		var at=geo.ground(end.x,end.y)
		for j in 3:
			var v=geo.ground(end.x-2.8,end.y+j-1.)
			f.ball(self,v,Vector3(1.37,.67,1.11),f.pbr("stone"))
			f.show_mesh(self,geo.woods.plants[1],v+Vector3.UP*.29,Vector3.ONE,geo.woods.foliage)
		f.ring(self,at+Vector3.UP*.06,.84,.014,glint)
	for i in P.size():landmark(i,geo.ground(P[i].x,P[i].y))
func add_at(table,p,row):
	var key=geo.tile(p)
	if not table.has(key):table[key]=[]
	table[key].append(row)
func reserved(p,dist=2.65):
	if p.x> -19 or p.y> -30 or p.x< -450 or p.y< -375:return false
	for edge in corridors.get(geo.tile(p),[]):
		if Geometry2D.get_closest_point_to_segment(p,edge[0],edge[1]).distance_squared_to(p)<dist*dist:return true
	return false
func build(n,key):
	for row in tiles.get(key,[]):
		var p=row[0]
		stone.place(n,geo.ground(p.x,p.y),row[1],row[2])
	var posts=[]
	var flags=[]
	for v in ribbons.get(key,[]):
		var p=geo.ground(v.x,v.y)
		posts.append(Transform3D(Basis.from_scale(Vector3(.092,1.32,.092)),p+Vector3.UP*.58))
		flags.append(Transform3D(Basis(Vector3.FORWARD,.54).scaled_local(Vector3(.16,.71,.12)),p+Vector3(.14,.94,.02)))
	f.batch(n,f.unit_box,posts,f.pbr("bark"),58)
	f.batch(n,f.unit_box,flags,rose,58)

func landmark(i,p):
	var wood=f.pbr("bark")
	var rock=f.pbr("stone")
	var n=f.group(self)
	n.name="Mistni_znameni_"+str(i)
	if i in [2,5,7,8]:
		var steps=[]
		var ribbons_near=[]
		for j in 24:
			var t=TAU*j/24.
			var v=geo.ground(p.x+cos(t)*3.1,p.z+sin(t)*3.1)
			if i in [8,5]:
				steps.append(Transform3D(Basis(Vector3.UP,-t).scaled_local(Vector3(.34,.087,.66)),v))
			elif i==2 and j<9:
				for side in [-1,1]:
					var anchor=geo.ground(p.x+side*.88,p.z+j*1.14-5)
					steps.append(Transform3D(Basis(Vector3.UP,t).scaled_local(Vector3(.38,.17,.3)),anchor))
			elif i==7:
				var entry=P[7].lerp(TRACKS[7][-2],j/24.)
				var drop=geo.ground(entry.x+1.6,entry.y)
				ribbons_near.append(Transform3D(Basis.from_scale(Vector3(.18,.28,.18)),drop+Vector3.UP*.25))
		if i==8:
			for side in [-1,1]:
				var foot=geo.ground(p.x+side*3.54,p.z+.46)
				f.stem(n,foot,foot+Vector3.UP*2.84,.041,wood)
				for k in 6:
					var v=foot+Vector3(side*.115*k,2.38-.12*cos(k),0.)
					ribbons_near.append(Transform3D(Basis(Vector3.BACK,side*(.22+.041*k)).scaled_local(Vector3(.091,.65+.12*sin(k),.035)),v))
			for j in 19:
				var t=PI*j/18.
				ribbons_near.append(Transform3D(Basis(Vector3.BACK,t).scaled_local(Vector3(.065,.55,.033)),p+Vector3(3.55*cos(t),2.81-.8*sin(t),.46)))
		if i==5:
			var rays=ShaderMaterial.new()
			rays.shader=preload("res://echo/ray.gdshader")
			for j in 3:
				var sheet=QuadMesh.new()
				sheet.size=Vector2(1.83+j*.7,21.)
				var beam=f.show_mesh(n,sheet,p+Vector3(1.+j*2.,9.,-3.),Vector3.ONE,rays)
				beam.rotation.z=.36
				beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				beam.visibility_range_end=56
		f.batch(n,f.unit_box,steps,rock,56)
		f.batch(n,f.unit_ball if i==7 else f.unit_box,ribbons_near,glint if i==7 else rose,78)
	if i==0:
		for d in [-1,1]:
			var q=p+Vector3(8*d,0,-4*d)
			stone.place(n,q,21,d*.33)
			for m in [[geo.woods.trunks[2],wood],[geo.woods.types[2],geo.woods.foliage]]:
				f.show_mesh(n,m[0],q+Vector3.UP*19.7,Vector3.ONE,m[1]).rotation.z=.22*d
			for j in 6:
				var a=q+Vector3(-d*3,19,j*.34)
				f.stem(n,a,a+Vector3(-2*d,-4,sin(j)),.092,wood)
		for j in 6:
			var q=geo.ground(p.x+.49*j,p.z+.65*j)
			f.box(n,q,Vector3(2,.105,.71),rock,false,.65)
		w.ruins.particles(n,p+Vector3.UP*.23,f.mat("b5b5c5"),30,.062,Vector3(9,.41,8),Vector3(.22,.03,.16),7.)
	if i==1:
		for j in 18:
			var q=geo.ground(p.x+sin(j*3.1)*5.,p.z+cos(j*3.1)*7.)
			f.ball(n,q,Vector3(.95,.42,.71),f.mat("325444"))
			f.cyl(n,q+Vector3.UP*.32,.042,.32,rock)
			f.ball(n,q+Vector3.UP*.5,Vector3(.31,.16,.29),glint)
			f.show_mesh(n,geo.woods.plants[1],q+Vector3.RIGHT,Vector3.ONE*1.5,geo.woods.foliage)
		f.light(n,p+Vector3.UP*2,"5485de",2.5,8.)
	if i==2:
		for d in [-1.,1.]:
			for j in range(-2,3):
				var q=geo.ground(p.x+d*3.15,p.z+j*3.5)
				stone.place(n,q,24,0.)
		stone.place(n,p+Vector3.UP*8,25,.2)
	if i==3 or i==4:
		for d in 9:
			var a=d*TAU/9.
			var loc=Vector2(p.x,p.z)+Vector2.RIGHT.rotated(a)*(15.+cos(a*3.1)*2)
			if not reserved(loc,7.):stone.place(n,geo.ground(loc.x,loc.y),[6,12,18][d%3],a)

		for j in range(3 if i==4 else 6):
			var q=geo.ground(p.x+cos(j)*4,p.z+sin(j)*4)
			f.cyl(n,q+Vector3.UP*.72,.31,1.57,rock)
			Gems.knot(n,f,q+Vector3.UP*1.78,.41,glint)
			if i==4 and j!=1:
				f.ball(n,q+Vector3.UP*2.3,Vector3(.45,.58,.48),glint)
				f.ball(n,q+Vector3.UP*1.85,Vector3(.89,1.52,.83),f.mat("63649c",.42))
				w.ruins.particles(n,q+Vector3.UP*2.,glint,13,.043,Vector3(.64,1,.64),Vector3(0,.15,0),5.)
	if i in [5,7]:
		if i==7:
			stone.place(n,p+Vector3.UP*6,25,.3)
			for x in [-5.,5.]:stone.place(n,p+Vector3(x,0,0),24,.1)
			f.ball(n,p+Vector3(0,0,-1),Vector3(3.71,.075,2.1),f.mat("386283",.34))
			w.ruins.particles(n,p+Vector3(0,2,-1),glint,21,.041,Vector3(2,.3,1),Vector3(0,-.8,0),2.)
		for d in 32:
			var a=d*2.39
			var q=geo.ground(p.x+cos(a)*(3.+d*.126),p.z+sin(a)*(3.+d*.126))
			f.show_mesh(n,geo.woods.plants[d%3],q,Vector3.ONE*1.41,geo.woods.foliage)
		for j in 3:
			var q=geo.ground(p.x+(j-1)*3+(7 if i==5 else 0),p.z-4)
			if i==5:stone.place(n,q+Vector3(j*4,0,-9),[16,22,18][j],.4*j)
			Gems.vein(n,f,q,j,[3.,5.,4.][j])
			resonance.append(f.light(n,q+Vector3.UP*2,["59e7c7","ce7afc","ffc982"][j],1.,6))
	if i==8:
		var q=geo.ground(-75,-101)
		for x in [-1.4,1.4]:
			f.cyl(n,q+Vector3(x,1,0),.087,2.71,wood)
			for j in 5:
				f.box(n,q+Vector3(x-.18*j,2.08,.12),Vector3(.1,.68+sin(j)*.25,.04),rose).rotation.z=j*.138
		f.box(n,q+Vector3(0,2.45,0),Vector3(3.54,.18,2.),wood).rotation.x=.18
		f.box(n,q+Vector3.UP*.54,Vector3(2.94,.26,.7),wood,true)
		var brass=f.mat("d99c57",.52)
		for x in [-.087,.087]:f.cyl(n,q+Vector3(x,1.23,.19),.021,.39,brass)
		f.cyl(n,q+Vector3(0,.86,.19),.026,.38,brass)
		f.box(n,q+Vector3(0,1.04,.19),Vector3(.21,.045,.05),brass)
		f.cyl(n,q+Vector3(.55,.79,.05),.13,.22,rose)
		Gems.knot(n,f,q+Vector3(0,1.64,-.55),.47,glint)
		var bar=geo.ground(-72,-116)
		shortcut=f.group(n,bar)
		f.box(shortcut,Vector3.UP*.7,Vector3(5.3,1.67,.43),wood,true)
		for x in [-4.6,4.6]:stone.place(n,bar+Vector3.RIGHT*x,24,0)
		f.box(shortcut,Vector3(0,1,.25),Vector3(2.5,.1,.11),rose)
func tick(p,dt):
	clock+=dt
	if p.distance_squared_to(last_point)>.04:
		last_point=p
		last=-1
		for i in P.size():
			if p.distance_squared_to(P[i])<12.25:last=i;break
	melody(dt)
	var data=w.byti.record
	if last==8:data["ribbon"]=true
	var closed=not data.get("ribbon",false) and not w.byti.s.has("f2")
	if shortcut.visible!=closed:
		shortcut.visible=closed
		shortcut.process_mode=Node.PROCESS_MODE_INHERIT if closed else Node.PROCESS_MODE_DISABLED
	if last in [5,7]:
		for j in resonance.size():
			resonance[j].light_energy=lerpf(resonance[j].light_energy,1.+(.5+.5*sin(clock*4-j*2))*(4. if w.veil.resonance>0 or w.veil.spirit.effect>.25 else 1.),minf(1.,dt*5.))
func pause_at(i):
	w.byti.record["spur_"+str(i)]=true
	w.ui.note(["Pod mechem je studený kámen. Tady se kroky mění v šepot.","Když se vítr opře do borovic, zaslechneš v korunách stejný tón jako v kameni."][i])
	w.veil.spirit.chime(w.hero.position,.61+.15*i)

func actions(opts):
	if w.byti.zone()=="hrad":
		for i in SPURS.size():
			var end=TRACKS[12+i][-1]
			if w.byti.here().distance_to(end)<2.6:opts.append([SPURS[i]+"   ·   Zastavit se",pause_at.bind(i),end])
	if last!=-1 and w.byti.zone()=="hrad" and w.byti.here().distance_to(P[last])<=3.5:
		opts.append([NAMES[last]+"   ·   "+("Rozeznít" if last in [5,7] else "Rozhlédnout se"),explore.bind(last),P[last],.58])
func explore(i):
	if i==7 and not w.byti.record.get("cadence",false):
		w.ui.panel("tones",NAMES[i],590,395)
		w.ui.label(w.ui.card,"Ozvěna z Katedrály. Který tón uslyšíš poslední?")
		for j in 3:w.ui.btn(w.ui.card,["Nízký","Vysoký","Střední"][j],answer.bind(j))
		w.ui.btn(w.ui.card,"Odejít",w.play)
		return
	w.byti.record["stone_"+str(i)]=true
	if i==5:play_scale()
	else:w.veil.spirit.chime(w.hero.position,.61+i*.078)
	if i==6:w.veil.meditation=8.
	var hint=LORE[i]
	if i==1 and not w.byti.record.get("spur_0",false):hint+="   Za západní stuhou je měkký mech."
	if i==3 and not w.byti.record.get("stone_7",false):hint+="   Modré kapky na severu vedou do Jeskyně posledního tónu."
	if i==7 and not w.rpg.phase("lastbeat"):hint+="   Zeptej se Martina v kruhu ticha."
	w.ui.note(hint)
func answer(j):
	w.play()
	if j==2:
		w.byti.record["cadence"]=true
		explore(7)
	else:
		w.veil.spirit.chime(w.hero.position,.54+j)
		w.ui.note("Zvuk odezněl. Mezi krystaly Katedrály je ještě jeden tón.")
func notes():
	w.ui.panel("stones","Martinovy stuhy",620,540)
	for i in P.size():
		if w.byti.record.get("stone_"+str(i),false):w.ui.btn(w.ui.card,"◇   "+NAMES[i],read_stone.bind(i))
		else:w.ui.label(w.ui.card,"·    …",18)
	w.ui.btn(w.ui.card,"Zpět",w.book.open.bind(4))

# The same sequence can be heard, seen on the crystal lights, or read in the notebook.
var beats=0
var count_in=0.
func play_scale():
	beats=3
	count_in=0.
func melody(dt):
	if last not in [5,7]:
		if beats>0:beats=0
		return
	count_in-=dt
	if count_in<=0 and beats>0:
		count_in=.68
		var tone=3-beats
		beats-=1
		w.veil.spirit.chime(w.hero.position,[.75,1.5,1.][tone])
		resonance[tone+(3 if last==7 else 0)].light_energy=6.
func read_stone(i):
	w.ui.panel("stone_note",NAMES[i],648,336)
	var text=w.ui.label(w.ui.card,LORE[i],19)
	text.custom_minimum_size=Vector2(566,116)
	text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	w.ui.btn(w.ui.card,"Ukázat místo na mapě",w.book.open.bind(1,P[i]))
	w.ui.btn(w.ui.card,"Zpět ke stuhám",notes)
