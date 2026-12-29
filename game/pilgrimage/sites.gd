extends Node3D
# Index 0..3 corresponds to the four feather trials. All sites are fictional.
const Gems=preload("res://pilgrimage/gems.gd")
const SITES=[
	["Třináctá šprycle","Žernov",true,Vector2(70,-717),"f6bf66","Za dvířky ve dvoře leží jediné zrno. Na zemi jsou dvoje stopy. Tam i zpátky."],
	["Stěna stínů","Pod Troskami",false,Vector2(-30,-106),"f56b56","Korouhev se nehýbe. Její stín na prknech přesto počítá čas."],
	["Krmítko zapomenutých","Sýkořice",true,Vector2(-167,203),"5ee5bd","V misce je míň zrní než včera. A přitom sem podle stop nikdo nepřišel."],
	["Borový hřeben","Les nad údolím",false,Vector2(1691,-1661),"ffcb75","Na hřebeni se vítr na okamžik obrátí. Nese vůni ohně z nádvoří."],
	["Studna beze dna","Žernov",true,Vector2(62,-759),"9784ff","Vhoď do studny vzpomínku na první dům. Místo žbluňknutí se ze tmy ozve otočení klíče."],
	["Zvony utopených","Sýkořice",true,Vector2(-173,227),"6ef5e0","Podrž křídlo těsně pod zvonem. Všechny tři se rozezní, každý v jiném roce."],
	["Oltář dvou měsíců","U hradu",false,Vector2(23,-139),"69edd9","Přilož pero na oltář. Mezi měsíci vyjde třetí světlo, které nevrhá stín."],
	["Průchod němých","Černý les",false,Vector2(2040,-2933),"db788e","Zavři oči. Těch několik kroků, které slyšíš dál, už nepatří tobě."],
	["Sněm prázdných kápí","Žernov",true,Vector2(39,-745),"db8cf2","Vstup mezi prázdné pláště. Jedno místo zůstalo volné. V trávě pod ním je otisk tvých nohou."],
	["Hodiny obrácené noci","Sýkořice",true,Vector2(-140,224),"fabb71","Otoč prstencem. Na jediný nádech se hvězdy vrátí tam, kde byly při tvém narození."]
]
const RANGES=[Vector2(-37,-107),Vector2(-119,-79),Vector2(-31,-49),Vector2(17,-142),Vector2(110,-185),Vector2(179,-247),Vector2(2040,-2933),Vector2(1691,-1661),Vector2(2092,-2839)]
var f
var source
var village
var rng=RandomNumberGenerator.new()
var disks=[]
var lamps=[]
var lights=[]
var shapes=[]
var clock=0.
var index
var tint
var pulse=0.

static func reserved(p):
	if preload("res://wild/index.gd").reserved(p):return true
	for s in SITES:
		if s[2]:continue
		var d=p-s[3]
		if d.length_squared()<100 or (d.y>0 and d.y<32 and absf(d.x-.24*d.y)<9.7):return true
	return false

static func terrain_tile(land,parent,key):
	for i in SITES.size():
		var s=SITES[i]
		if not s[2] and land.tile(s[3])==key:
			var site=new()
			parent.add_child(site)
			site.setup(land,false,i,land.f)
	# Sparse sandstone ribs on wooded slopes, never on a road or pilgrim route.
	var scatter=RandomNumberGenerator.new()
	scatter.seed=4073+key.x*7919+key.y*57419
	for attempt in 4:
		var hub=Vector2(key)*land.TILE+Vector2(scatter.randf_range(14.,82.),scatter.randf_range(14.,82.))
		if hub.length()<200. or land.soil.get_pixelv(land.pixel(hub.x,hub.y)).g<.53:continue
		var axis=Vector2.RIGHT.rotated(scatter.randf()*PI)
		for j in 3:
			var p=hub+axis*(j-1)*3.9
			var r=scatter.randf_range(1.7,2.7)
			if clear_of_path(land,p,r):
				var at=land.ground(p.x,p.y)
				var h=scatter.randf_range(4.5,13.2)
				block(parent,land.f,scatter,at,r,h)
				if j==1 and scatter.randf()<.33:Gems.vein(parent,land.f,at+Vector3.UP*(h*.96),scatter.randi_range(0,2),3.7)
		break
	for i in RANGES.size():
		var hub=RANGES[i]
		if land.tile(hub)!=key:continue
		var rng2=RandomNumberGenerator.new()
		rng2.seed=9711+i
		for j in 17:
			var p=hub+Vector2.RIGHT.rotated(rng2.randf()*TAU)*rng2.randf_range(3.,16.)
			var r=rng2.randf_range(1.05,3.05)
			if not clear_of_path(land,p,r):continue
			var h=rng2.randf_range(3.2,12.6)
			var pos=land.ground(p.x,p.y)
			block(parent,land.f,rng2,pos,r,h)
			if j%4==0:Gems.vein(parent,land.f,pos+Vector3.UP*(h*.95),i%3,r*1.52)

static func clear_of_path(land,p,r):
	if land.maze and land.maze.reserved(p,r+2.):return false
	if reserved(p):return false
	for s in SITES:
		if not s[2] and s[3].distance_to(p)<6.+r*1.6:return false
	if p.distance_to(Vector2(-72,-98))<12:return false
	for j in range(1,land.route.size()):
		if Geometry2D.get_closest_point_to_segment(p,land.route[j-1],land.route[j]).distance_to(p)<r*1.65+3.:return false
	for j in 9:
		var q=p+Vector2.RIGHT.rotated(TAU*j/8.)*(r*1.2 if j else 0.)
		if land.exclude.get_pixelv(land.pixel(q.x,q.y)).r>.1:return false
	return true

static func block(parent,factory,random,pos,r,h):
	# Ring profiles share weathering vertically, with thin undercut strata.
	var st=factory.surface()
	var prev=[]
	var widths=[]
	for i in 12:widths.append(random.randf_range(.8,1.08))
	var lean=random.randf_range(-.32,.32)
	for pair in [[-2.6,1.14],[0.,1.],[h*.26,.98],[h*.39,.89],[h*.43,1.],[h*.74,.91],[h*.77,.79],[h*.81,.86],[h*.96,.78],[h,.57],[h*1.02,0.]]:
		var row=[]
		for j in 12:
			var a=TAU*j/12.
			var x=cos(a)
			var z=sin(a)
			var span=r*pair[1]*widths[j]*random.randf_range(.96,1.05)
			row.append(Vector3(signf(x)*pow(absf(x),.66)*span+r*lean*pair[0]/h,pair[0]+span*.065*sin(3.*a),signf(z)*pow(absf(z),.66)*span*.84))
		if prev:
			for j in 12:
				factory.tri(st,prev[j-1],prev[j],row[j])
				if pair[1]>0.:factory.tri(st,prev[j-1],row[j],row[j-1])
		prev=row
	var rock=factory.finish(parent,st,Gems.stone(factory),true)
	rock.position=pos
	rock.get_child(0).get_child(0).shape.backface_collision=true
	rock.visibility_range_end=245.
	rock.add_to_group("patrik_crags")

func floor_at(x,z):
	var at=position+Vector3(x,0,z)
	at.y=source.terrain.elevation(at) if village else source.altitude(at.x,at.z)
	return at-position

func setup(world,local,i,factory):
	source=world
	village=local
	f=factory
	index=i
	rng.seed=417+i
	var info=SITES[i]
	var p=info[3]
	position=world.residents.position_at(p) if local else world.ground(p.x,p.y)
	add_to_group("patrik_sites")
	tint=f.mat(info[4],1.75)
	var wood=f.pbr("bark")
	var stone=f.pbr("stone")
	var metal=f.mat("916535",.15)
	var dim=f.mat("17152a")
	var cen=Vector3.UP*.94
	match i:
		0,1:
			for j in 13:
				var p0=floor_at((j-6)*.31,0)
				var h=1.3+rng.randf_range(-.13,.14)+i*.86
				var board=f.box(self,p0+Vector3.UP*(h*.5-.05),Vector3(.269,h+.2,.135),wood,true)
				shapes.append(board)
				if j%3==0:f.box(self,p0+Vector3.UP*.92+Vector3.BACK*.079,Vector3(.049,.18,.019),tint)
			f.box(self,cen+Vector3.BACK*.18,Vector3(4.2,.11,.14),wood)
			if i==0:
				f.box(self,Vector3(.0,.73,.27),Vector3(.65,.12,.1),metal)
				f.ring(self,Vector3(0,.68,.33),.13,.02,tint).rotation.x=PI/2
			else:
				for side in [-1,1]:
					block(self,f,rng,floor_at(side*3,-.4),1.25,4.2)
				f.box(self,Vector3(0,3.75,-.53),Vector3(6.7,.98,2.1),stone,true)
				var shadow=f.group(self,Vector3(0,1.2,.28))
				for side in [-1,1]:
					for j in 5:
						f.ball(shadow,Vector3(side*(.3+.22*j),.11*j,0),Vector3(.24,.91-j*.09,.093),dim).rotation.z=side*-.44
				shapes.append(shadow)
		2:
			f.box(self,Vector3.UP*.35,Vector3(2.4,.64,.76),wood,true)
			for j in 44:
				f.ball(self,Vector3(rng.randf_range(-1.,1.),.71,rng.randf_range(-.27,.27)),Vector3(.08,.069,.154),tint if j%7==0 else metal)
			for j in [-1,1]:f.box(self,floor_at(j*1.14,0)+Vector3.UP*.93,Vector3(.13,2.13,.13),wood)
			for j in [-1,1]:f.box(self,Vector3(0,1.89,.32*j),Vector3(2.96,.14,.88),wood).rotation.x=.59*j
		3,6,9:
			for j in 3:
				f.cyl(self,Vector3.UP*(j*.23),1.58-.22*j,.32,stone,true)
			for j in 2:
				var disc=f.group(self,Vector3.UP*2.08)
				disks.append(disc)
				f.ring(disc,Vector3.ZERO,1.22-j*.25,.043,tint if j==0 else metal).rotation.x=PI/2
				for a0 in 12:
					var v=Vector3.RIGHT.rotated(Vector3.BACK,TAU*a0/12.)
					f.box(disc,v*(1.22-j*.25),Vector3(.11,.11,.099),tint).rotation.z=PI*.25
			if i==9:f.stem(self,Vector3.UP*2.08,Vector3(0,.98,0),.045,tint)
			if i==6:
				for side in [-1,1]:f.ball(self,Vector3(side*.48,2.12,0),Vector3.ONE*.53,tint)
		4:
			for j in 13:
				var a=TAU*j/13.
				f.box(self,Vector3(sin(a),.38,cos(a)),Vector3(.51,1.12,.34),stone,true,a)
			f.cyl(self,Vector3.UP*.79,.88,.03,dim)
			f.ring(self,Vector3.UP*.81,.68,.018,tint)
			for side in [-1,1]:f.box(self,Vector3(side,1.41,0),Vector3(.17,2.5,.18),wood)
			f.box(self,Vector3(0,2.67,0),Vector3(2.61,.17,.18),wood)
			f.stem(self,Vector3.UP*.88,Vector3.UP*2.65,.022,metal)
		5,7:
			for side in [-1,1]:
				var foot=floor_at(side*2.2,0)
				if i==7:block(self,f,rng,foot,.98,5.1)
				else:f.box(self,foot+Vector3.UP*1.68,Vector3(.3,3.85,.3),wood,true)
			f.box(self,Vector3.UP*3.48,Vector3(5.4,.33,.41),wood)
			for j in [-1,0,1]:
				var bell=f.group(self,Vector3(j*1.12,3.39,0))
				shapes.append(bell)
				f.stem(bell,Vector3.ZERO,Vector3.DOWN*.49,.027,metal)
				f.show_mesh(bell,f.unit_cone,Vector3.DOWN*.76,Vector3(.6,.81,.61),metal)
				f.ring(bell,Vector3.DOWN*1.14,.31,.029,tint)
				f.ball(bell,Vector3.DOWN*1.23,Vector3.ONE*.145,tint)
		8:
			for j in 5:
				var a=PI*(j-2)*.24
				var ghost=preload("res://echo/spirit.gd").new()
				ghost.profile={"id":"empty-"+str(j),"outfit":"302348"}
				add_child(ghost)
				ghost.position=floor_at(sin(a)*3,-cos(a)*3)+Vector3.UP*.96
				ghost.rotation.y=PI-a
				shapes.append(ghost)
	var kind={1:2,3:0,6:1,7:2,4:2,5:1,8:2,9:0}.get(i,0)
	if not local:
		for side in [-1,1]:
			var foot=floor_at(2.84*side,-.85 if i!=7 else .96)
			Gems.vein(self,f,foot,kind,3.98 if side<0 else 3.08)
			Gems.vein(self,f,floor_at(2.9*side,1.58),kind,1.29)
			f.light(self,foot+Vector3(0,1.2,.9),Gems.HUES[kind],1.68,4.6)
			var spire=floor_at(side*5.7,-5.3)
			block(self,f,rng,spire,2.33,9.3+side)
			var tree=floor_at(side*4.85,-2.1)-Vector3.UP*.15
			f.show_mesh(self,source.woods.trunks[1],tree,Vector3.ONE*.96,wood)
			f.show_mesh(self,source.woods.types[1],tree,Vector3.ONE*.96,source.woods.foliage)
			f.solid(self,tree+Vector3.UP*2.,Vector3(.51,4,.51),0,true)
		var grass=[]
		for j in 420:
			var v=Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(2.1,7.9)
			if v.y>0 and absf(v.x)<1.17:continue
			grass.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.41,1.43)),floor_at(v.x,v.y)))
		f.batch(self,source.woods.herb,grass,source.woods.foliage,85)
	elif i>=4:
		for side in [-1,1]:
			Gems.vein(self,f,floor_at(2.84*side,-1.7),kind,1.76)
	if i in [3,6,9]:Gems.knot(self,f,Vector3(0,2.08,-.27),.74,metal)
	garden(i,local)
	var waxes=[]
	var flames=[]
	for j in 12:
		var a=j*TAU/12
		var foot=floor_at(4.1*sin(a),4.1*cos(a))
		if not local and j not in [10,11,0,1,2]:
			block(self,f,rng,foot,.56+rng.randf()*.36,1.4+rng.randf()*3.)
		elif local and j not in [10,11,0,1,2]:
			f.cyl(self,foot+Vector3.UP*.32,.19,.85,stone,true)
		if j==0:continue
		var wax=floor_at(3.04*sin(a),3.04*cos(a))
		for k in 3:
			var at=floor_at(wax.x+.18*k,wax.z+.1*k)
			var h=.19+.13*rng.randf()
			waxes.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.092,h*1.26,.092)),at+Vector3.UP*(h*.45)))
			flames.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.06,.155,.06)),at+Vector3.UP*(h+.114)))
	f.batch(self,f.unit_cyl,waxes,f.mat("bba377"),190. if local else 68.)
	f.batch(self,f.unit_ball,flames,tint,190. if local else 92.)
	var pivot=f.group(self,Vector3.UP*1.52+Vector3.BACK*.59)
	lights.append(pivot)
	for side in [-1,1]:
		f.show_mesh(pivot,f.unit_cone,Vector3.UP*.155*side,Vector3(.28,.31,.28),tint).rotation.x=0. if side==1 else PI
	f.ring(pivot,Vector3.ZERO,.495,.012,tint).rotation.x=PI/2
	lamps.append(f.light(self,Vector3(0,1.55,1.4),info[4],2.65,7.))
	var specks=[]
	for j in 104:
		var at=Vector3(rng.randf_range(.78,3.71),rng.randf_range(.1,2.94),0).rotated(Vector3.UP,rng.randf()*TAU)
		specks.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*rng.randf_range(.012,.049)),at))
	lights.append(f.batch(self,f.unit_ball,specks,tint,210. if local else 92.))

func _process(dt):
	var camera=get_viewport().get_camera_3d()
	if camera==null:return
	var near=camera.position.distance_squared_to(position)<(215. if village else 160.)**2
	visible=near
	if not near:return
	clock+=dt
	pulse=maxf(0,pulse-dt)
	lamps[0].light_energy=2.69+.38*sin(clock*2.25)+pulse*1.33
	lights[0].position.y=1.56+.11*sin(clock*1.63)+pulse*.29
	lights[0].rotation.y=clock*.56
	lights[1].rotation.y=clock*.09
	lights[1].position.y=sin(clock*.7)*.23
	for j in disks.size():disks[j].rotation.y=clock*(.49 if j==0 else -.72)
	if index in [5,7]:
		for j in shapes.size():shapes[j].rotation.z=sin(clock*2.3+j)*(.08+pulse*.11)
	if index==1:shapes[-1].scale.x=1.+sin(clock*1.3)*.29
	if index==8:
		for n in shapes:n.pose(n.position.direction_to(Vector3.BACK*2.),0.,"IDLE",dt)

func garden(i,local):
	# A flowering bank around the lit clearing. The western opening stays empty.
	var caps=[]
	var stems=[]
	var blades=[]
	var gravel=[]
	var petals=[]
	var far=203. if local else 96.
	var stone=Gems.stone(f)
	if local:
		for side in [-1,1]:
			var foot=floor_at(3.88*side,-3.53)
			block(self,f,rng,foot,1.08,3.8 if side==-1 else 2.45)
			Gems.knot(self,f,foot+Vector3(0,1.55,1.07),.56,tint)
			var stump=floor_at(side*2.7,-4.6)
			block(self,f,rng,stump,.88,1.73 if i!=8 else 4.1)
		if i in [8,4,9]:
			var altar=floor_at(0,-4.65)
			var ring=f.ring(self,altar+Vector3.UP*2.45,1.84,.12,stone)
			ring.rotation.x=PI/2.
			f.ring(self,altar+Vector3.UP*2.45,1.68,.016,tint).rotation.x=PI/2.
			Gems.knot(self,f,altar+Vector3.UP*2.45,1.43,tint)
			for side in [-1,1]:
				block(self,f,rng,floor_at(side*.97,-4.65),.37,1.01)
	for k in 195:
		var v=Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(3.06,5.9)
		if v.y>.2 and absf(v.x)<1.86:continue
		var at=floor_at(v.x,v.y)
		var r=rng.randf_range(.09,.32)
		if k%4==0:
			gravel.append(Transform3D(Basis.IDENTITY.scaled(Vector3(2.,1.4,1.7)*r),at))
		elif k%3==0:
			stems.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.023,r,.023)),at+Vector3.UP*.47*r))
			caps.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.72,.43,.72)*r),at+Vector3.UP*r))
		else:
			for j in 3:
				var tilt=Basis(Vector3.UP,rng.randf()*TAU)*Basis(Vector3.RIGHT,rng.randf_range(.15,1.28))
				var axis=tilt.y*r
				blades.append(Transform3D(tilt*Basis.from_scale(Vector3(.11,1.98*r,.045)),at+axis*.82))
				if j==1:petals.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.074,.119,.074)),at+axis*1.72))
	f.batch(self,f.unit_ball,blades,f.mat("39735d",.11),far)
	f.batch(self,f.unit_cyl,stems,f.mat("e9cfb0",.3),far)
	f.batch(self,f.unit_ball,caps,tint,far)
	f.batch(self,f.unit_ball,gravel,stone,far)
	f.batch(self,f.unit_ball,petals,f.mat("f3bb76" if i%2 else "84e5ce",.67),far)
