extends RefCounted

var f
var foliage=ShaderMaterial.new()
var types=[]
var litter
var plants=[]
var grass_density=1.
var detail=1
var herb
var silhouettes=[]
var bark=[]
var rng=RandomNumberGenerator.new()
var trunks=[]
var branches=[]
var colour
const SPECIES=["dub","smrk","borovice","bříza","buk","souš","prastarý dub","javor","lípa","modřín","vrba","olše","jabloň","hrušeň"]


func setup(factory):
	f=factory
	rng.seed=1234
	foliage.shader=preload("res://echo/foliage.gdshader")
	foliage.set_shader_parameter("veins",preload("res://wild/lichen.png"))
	# Two crowns per species. The first eight indices also belong to authored groves.
	for bright in [false,true]:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://veil/timber.gdshader")
		mat.set_shader_parameter("bark",f.pbr("bark").albedo_texture)
		mat.set_shader_parameter("birch",bright)
		bark.append(mat)
	for v in 2:
		for k in SPECIES.size():tree(k,v)
	var st=f.surface()
	for j in 12:
		var v=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
		var a=v*rng.randf_range(.04,.39)
		var c=Vector3(.0,rng.randf_range(.19,.62),.0)+a*1.46
		f.tri(st,a,a+v.cross(Vector3.UP)*.055,c,Color(.056,.136,.07).lightened(rng.randf()*.12))
	for j in 4:
		var v=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
		for i in 5:
			var a=v*.054*i+Vector3.UP*(.08+sin(i*.46)*.25)
			for side in [-1,1]:
				f.tri(st,a,a+v*.063,a+v.cross(Vector3.UP)*(.127-i*.012)*side+v*.09,Color(.06,.18,.095))
	for j in 3:
		var head=Vector3.RIGHT.rotated(Vector3.UP,2.4*j)*.22+Vector3.UP*(.46+.085*j)
		f.tri(st,head,Vector3.ZERO,Vector3.RIGHT*.033,Color(.11,.23,.055))
		for k in 5:
			var v=Vector3.RIGHT.rotated(Vector3.UP,k*TAU/5.)
			f.tri(st,head,head+v*.067+Vector3.UP*.096,head+v.rotated(Vector3.UP,.97)*.067+Vector3.UP*.096,Color(.92,.43,.075) if j==2 else Color(.45,.17,.82))
	herb=st.commit()
	# Clustered understory: broken twigs, litter, a coppice and two sizes of bolete.
	for k in 4:
		st=f.surface()
		for j in 7:
			var dir=Vector3.RIGHT.rotated(Vector3.UP,j*2.39)
			var q=dir*rng.randf_range(.04,.53)
			if k==0:
				f.tri(st,q,q+Vector3.UP*.028+dir*.22,q+dir.cross(Vector3.UP)*.084,Color("d4a266"))
				if j%2==0:limb(st,q,q-dir*.5+Vector3.UP*.07,.033,.014,Color("776052"))
			if k==1:crown(st,q+Vector3.UP*.18,.31,.52,Color("407446"),false)
			if k==2 and j<4:
				var top=q+Vector3.UP*rng.randf_range(.14,.28)
				limb(st,q,top,.046,.026,Color("ebceab"))
				crown(st,top,.12,.12,Color("f7a444") if j else Color("68cbbb"),true)
			if k==3 and j==0:
				limb(st,Vector3.DOWN*.06,Vector3.UP*.48,.26,.23,Color("594638"))
				crown(st,Vector3.UP*.485,.25,.086,Color("8da249"),false)
				limb(st,Vector3.RIGHT*.27,Vector3(1.48,.06,-.31),.13,.089,Color("73553c"))
		plants.append(st.commit())

func crown(st,center,r,height,base,needle):
	var around=9
	var prev=[]
	for j in 4:
		var row=[]
		for i in around:
			var theta=TAU*i/around
			var radius=r*rng.randf_range(.74,1.22)*([.27,1,.72,.01] if needle else [.09,.96,.78,.045])[j]
			var v=Vector3(cos(theta)*radius,height*([-.1,.02,.4,1.] if needle else [-.4,-.14,.28,.56])[j]+rng.randf_range(-.11,.1)*height,sin(theta)*radius)
			row.append(center+v)
		if j>0:
			for i in around:
				var col=base*Color.from_hsv(.0,0,rng.randf_range(.62,1.0)*(.55+.22*j))
				f.tri(st,prev[i-1],prev[i],row[i],col)
				f.tri(st,prev[i-1],row[i],row[i-1],col)
		prev=row

func tree(k,variant):
	var st=f.surface()
	var wood=f.surface()
	var stem=Vector3.ZERO
	var top=Vector3(0,7.8,0)
	var bend=(1.34 if k in [4,5,6] else .47)*(.76 if variant else 1.)
	for j in 4:
		var a=Vector3(rng.randf_range(-bend,bend),(2.+variant*.18)*(j+1),rng.randf_range(-bend,bend))
		if j==0:a.x*=.14;a.z*=.14
		var thick=1.24 if k in [0,6] else .63 if k==3 else 1.
		limb(wood,stem-Vector3.UP*.15,a,(.29-.057*j)*thick,(.23-.056*j)*thick)
		stem=a
		if j>=1:
			for side in (3 if variant else 2):
				var tip=stem+Vector3(1.99+.39*sin(k*2.+side+j),1.15+.45*cos(j+side+k*3.),0).rotated(Vector3.UP,j*1.87+side*TAU/(3 if variant else 2))
				limb(wood,stem-Vector3.UP*.3,tip,.11,.025)
				if k in [0,4,5,6,7,12,13] and side==0:
					var off=stem.lerp(tip,.64)
					limb(wood,off,off+Vector3(.58,.43+.17*j,-.47),.068,.011)
				if k==10:
					for leaf in 3:
						var tip2=tip+Vector3(.34*leaf,-1.8-.51*leaf,.4*leaf)
						limb(wood,tip,tip2,.047,.01)
						crown(st,tip2,.81,3.8,Color("487350").darkened(.35),false)
				if k not in [1,2,5,9]:
					var hue=[Color("315f39"),Color("164732"),Color("265840"),Color("adc65c"),Color("746a36"),Color.BLACK,Color("357e70"),Color("995835"),Color("4b6939"),Color.BLACK,Color("668a45"),Color("437041"),Color("78a440"),Color("78913e")][k]
					crown(st,tip,1.26 if k in [3,11,13] else 2.03,4.2 if k in [3,13] else 3.12,hue.darkened(.29+variant*.09),false)
		top=stem
	if k in [1,2,9]:
		for i in range(0 if k in [1,9] else 3,6):
			crown(st,Vector3(top.x*i/6.,1.8+i*1.11,top.z*i/6.),(2.16 if k==9 else 2.65)-.31*i,3.45,Color("525b27") if k==9 else Color(.025,.121,.092) if k==1 else Color(.039,.156,.118),true)
	elif k!=5:crown(st,top,2.4,4.,Color(.137,.25,.13),false)
	for j in 3:limb(wood,Vector3.UP*.8,Vector3(1.58,-.26,0).rotated(Vector3.UP,j*1.256),.28,.045)
	trunks.append(wood.commit())
	types.append(st.commit() if k!=5 else null)
	var proxy=f.surface()
	limb(proxy,Vector3.ZERO,Vector3.UP*7,.38,.07)
	if k!=5:
		for i in 7:
			var a=Vector3(2.94,5.,0).rotated(Vector3.UP,i*TAU/7)
			var b=a.rotated(Vector3.UP,TAU/7)
			f.tri(proxy,a,b,Vector3.UP*10.4,Color(.044,.144,.089))
			f.tri(proxy,b,a,Vector3.UP*2.7,Color(.025,.109,.089))
	silhouettes.append(proxy.commit())

func limb(st,a,b,r1,r2,tint=Color.WHITE):
	var v=(b-a).normalized()
	var ortho=v.cross(Vector3.FORWARD).normalized()
	for i in 7:
		var p=ortho.rotated(v,i*TAU/7)
		var q=ortho.rotated(v,(i+1)*TAU/7)
		f.tri(st,a+p*r1,b+p*r2,b+q*r2,tint)
		f.tri(st,a+p*r1,b+q*r2,a+q*r1,tint)

func plant(parent,geo,key,density,nearby):
	var batches=[]
	for i in types.size():batches.append([])
	var floor_batches=[[],[],[],[]]
	var scree=[]
	var mulch=[]
	var clearings=[]
	for s in preload("res://wild/index.gd").PLACES:
		if not s[2] and geo.tile(s[3])==key:clearings.append(s[3])
	var grass=[]
	var stems=StaticBody3D.new()
	parent.add_child(stems)
	rng.seed=geo.cfg.seed+key.x*101183+key.y*7237
	for i in 540:
		var x=key.x*96+rng.randf()*96
		var z=key.y*96+rng.randf()*96
		var uv=geo.pixel(x,z)
		if preload("res://pilgrimage/sites.gd").reserved(Vector2(x,z)):continue
		if geo.exclude.get_pixelv(uv).r>.1:continue
		if Vector2(x,z).distance_squared_to(Vector2(1341,-1257))<81.:continue
		var mask=geo.soil.get_pixelv(uv)
		if mask.r>.15 or mask.b>.72:continue
		var canopy=.5+.24*sin(.093*x+.051*z)+.26*cos(.077*z-.013*x)
		var prob=((.23+.36*canopy) if mask.g>.5 else (.007 if mask.b<.1 else .0003))*density
		var maze_wood=x< -66 and x> -435 and z> -370 and z< -55
		if maze_wood:prob=maxf(prob,(.145+.24*canopy)*density)
		var roll=rng.randf()
		var p=geo.ground(x,z)
		var roll_type=rng.randi()
		var high=p.y> -85. or mask.b>.31
		var k=[1,1,2,2,5,6,8,4,0,3][roll_type%10] if high else [0,0,7,3,7,8,4,2,3,1][roll_type%10]
		if maze_wood:k=[1,1,2,2,3,7,9,4][roll_type%8]
		elif mask.b>.22 and mask.b<.72:k=10+roll_type%2
		elif mask.g<.5 and mask.b<.1:k=12+roll_type%2
		elif high and roll_type%6==0:k=9
		if detail>0 and roll_type%7<3:k+=SPECIES.size()
		var s=rng.randf_range(.66,1.57)*(1.55 if k%SPECIES.size()==6 else .83 if k%SPECIES.size()==3 else 1.)
		if k%SPECIES.size() in [12,13]:s*=.57
		var basis=Basis(Vector3.UP,rng.randf()*TAU)
		if geo.maze and geo.maze.reserved(Vector2(x,z)):continue
		var t=Transform3D(basis.scaled(Vector3(s,s*(.84+.035*(roll_type%10)),s)),p-Vector3.UP*.14)
		var keep_clear=false
		for center in clearings:
			if Vector2(x,z).distance_squared_to(center)<36.:keep_clear=true;break
		if keep_clear:continue
		if roll<prob:
			# Age from the same spatial draw. Keep the collision radius and trunk foot stable.
			t.basis.y*=.9+.23*canopy
			batches[k].append(t)
			var col=CollisionShape3D.new()
			col.shape=CylinderShape3D.new()
			col.shape.radius=(.35 if k%SPECIES.size() in [0,6] else .21 if k%SPECIES.size()==3 else .29)*s
			col.shape.height=5.
			stems.add_child(col)
			col.position=p+Vector3.UP*2.
		elif roll<prob+.49*grass_density:
			t.origin.y+=.128
			grass.append(t)
			if detail>0 and (mask.g>.31 or maze_wood) and roll_type%5<=detail:
				var slope=absf(geo.altitude(x+.9,z)-p.y)
				var moist=mask.b>.18 or p.y< -98.
				var family=[0,0,1,1,1,2,2,3][(roll_type>>3)%8]
				if moist and family==2:family=1
				floor_batches[family].append(t)
				if slope>.22:scree.append(Transform3D(basis.scaled_local(Vector3(.84,.49,.78)),p))
				elif canopy>.32:
					for j in 4:
						var at=geo.ground(x+.41*sin(j),z+.53*cos(i+j))
						mulch.append(Transform3D(Basis(Vector3.UP,1.73*j).scaled_local(Vector3(.17,.032,.094)),at+Vector3.UP*.017))
	if detail>0:
		f.batch(parent,f.unit_ball,scree,f.pbr("stone"),29.)
		var leaves=f.batch(parent,f.unit_box,mulch,f.mat("996039"),22.)
		if leaves:leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var low=f.batch(parent,plants[i],floor_batches[i],foliage,21.+detail*13.)
		if low:low.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in types.size():
		f.batch(parent,trunks[k],batches[k],bark[int(k%SPECIES.size()==3)],82+detail*23)
		if types[k]!=null:
			var crown_batch=f.batch(parent,types[k],batches[k],foliage,82+detail*23)
			if crown_batch and detail<2:crown_batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var proxy=f.batch(parent,silhouettes[k],batches[k],foliage)
		if proxy:
			proxy.visibility_range_begin=81+detail*23
			proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var under=f.batch(parent,herb,grass,foliage,42+detail*17)
	if under:under.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
