extends RefCounted

var f
var foliage=ShaderMaterial.new()
var types=[]
var herb
var silhouettes=[]
var bark=[]
var rng=RandomNumberGenerator.new()
var trunks=[]
var branches=[]
var colour

func setup(factory):
	f=factory
	rng.seed=1234
	foliage.shader=preload("res://echo/foliage.gdshader")
	foliage.set_shader_parameter("veins",preload("res://wild/lichen.png"))
	for k in 8:tree(k)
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

func crown(st,center,r,height,base,needle):
	var around=7
	var prev=[]
	for j in 4:
		var row=[]
		for i in around:
			var theta=TAU*i/around
			var radius=r*rng.randf_range(.74,1.22)*([.09,1,.62,.01] if needle else [.09,.96,.78,.045])[j]
			var v=Vector3(cos(theta)*radius,height*([-.1,.02,.4,1.] if needle else [-.4,-.14,.28,.56])[j]+rng.randf_range(-.11,.1)*height,sin(theta)*radius)
			row.append(center+v)
		if j>0:
			for i in around:
				var col=base*Color.from_hsv(.0,0,rng.randf_range(.62,1.0)*(.55+.22*j))
				f.tri(st,prev[i-1],prev[i],row[i],col)
				f.tri(st,prev[i-1],row[i],row[i-1],col)
		prev=row

func tree(k):
	var st=f.surface()
	var wood=f.surface()
	var stem=Vector3.ZERO
	var top=Vector3(0,7.8,0)
	var bend=1.6 if k in [4,5] else .36
	for j in 4:
		var a=Vector3(rng.randf_range(-bend,bend),2*(j+1),rng.randf_range(-bend,bend))
		limb(wood,stem-Vector3.UP*.15,a,.29-.057*j,.23-.056*j)
		stem=a
		if j>=1:
			for side in 2:
				var tip=stem+Vector3(2.15,1.36,0).rotated(Vector3.UP,j*1.87+side*PI)
				limb(wood,stem-Vector3.UP*.3,tip,.11,.025)
				if k not in [1,2,5]:
					crown(st,tip,1.9,3.8,Color(.067,.20,.108) if k!=3 else Color(.17,.28,.107),false)
		top=stem
	if k in [1,2]:
		for i in 5:
			crown(st,Vector3(0,1.8+i*1.23,0),2.65-.31*i,3.45,Color(.025,.121,.092) if k==1 else Color(.039,.156,.118),true)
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

func limb(st,a,b,r1,r2):
	var v=(b-a).normalized()
	var ortho=v.cross(Vector3.FORWARD).normalized()
	for i in 7:
		var p=ortho.rotated(v,i*TAU/7)
		var q=ortho.rotated(v,(i+1)*TAU/7)
		f.tri(st,a+p*r1,b+p*r2,b+q*r2)
		f.tri(st,a+p*r1,b+q*r2,a+q*r1)

func plant(parent,geo,key,density,nearby):
	var batches=[[],[],[],[],[],[],[],[]]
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
		var mask=geo.soil.get_pixelv(uv)
		var prob=(.38 if mask.g>.5 else (.007 if mask.b<.1 else .0003))*density
		var roll=rng.randf()
		var p=geo.ground(x,z)
		var k=rng.randi_range(0,7)
		var s=rng.randf_range(.66,1.57)*(1.55 if k==6 else .83 if k==3 else 1.)
		var t=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*s),p-Vector3.UP*.14)
		if roll<prob:
			batches[k].append(t)
			var col=CollisionShape3D.new()
			col.shape=CylinderShape3D.new()
			col.shape.radius=.29*s
			col.shape.height=5.
			stems.add_child(col)
			col.position=p+Vector3.UP*2.
		elif roll<prob+.48*density:grass.append(t)
	for k in 8:
		f.batch(parent,trunks[k],batches[k],f.pbr("bark") if k!=3 else f.mat("b8b2ae"),115)
		if types[k]!=null:f.batch(parent,types[k],batches[k],foliage,115)
		var proxy=f.batch(parent,silhouettes[k],batches[k],foliage)
		if proxy:
			proxy.visibility_range_begin=114
			proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var under=f.batch(parent,herb,grass,foliage,105)
	if under:under.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
