extends Node3D
var f
var geo
var rng=RandomNumberGenerator.new()
var witness=preload("res://echo/witness.gd").new()
var glow
var embers=[]
var candles=[]
var elapsed=0.
var courtyard
var magic
var shade
var paths=[]
const Gems=preload("res://pilgrimage/gems.gd")
const SHRINE=Vector2(-72,-98)

func setup(factory,land):
	f=factory
	geo=land
	rng.seed=48163828
	magic=f.mat("56d9c2",2.)
	shade=f.mat("d9a158",1.3)
	for name_key in ["Baba","Panna"]:
		var at=geo.data.marks[name_key]
		tower(Vector3(at[0],0,at[1]),name_key=="Panna")
	# Low northern wall with postern. Keep the crossing clear.
	for row in [[-24,-10,-14,-10,5],[-8,-10,6,-10,4.7],[6,-10,24,-10,4.0],[-24,-10,-31,10,6],[-31,10,-16,11,4],[-16,11,5,11,3.8],[5,11,22,10,4],[22,10,37,8,7.2],[37,8,47,19,7],[24,-10,37,8,6]]:
		wall(Vector2(row[0],row[1]),Vector2(row[2],row[3]),row[4])
	gate(Vector3(-11,0,-10))
	for i in 7:
		var pos=Vector3(-11,0,-8+i*.58)
		f.box(self,pos+Vector3.UP*.025,Vector3(3.2,.056,.55),f.pbr("stone"))
	# Stone steps and walkable lookout with a matching rise function.
	for i in 15:
		var h=(i+1)*.152
		f.box(self,Vector3(-19,h*.5,1.+i*.42),Vector3(3.1,h,.43),f.pbr("wall"))
	f.box(self,Vector3(-19,1.14,8.35),Vector3(5.,2.28,2.77),f.pbr("wall"))
	for x in [-20.72,-17.28]:
		f.box(self,Vector3(x,1.,4.35),Vector3(.31,2.22,7.3),f.pbr("stone"),true)
	# Secondary chancel, window slits and worn arch in view of the hearth
	gate(Vector3(15,0,-2),PI*.5)
	wall(Vector2(15,-9),Vector2(15,-5),6)
	wall(Vector2(15,1),Vector2(15,5),4)
	for row in [[7,6,3],[8,-6,4],[-6,8,3],[-8,-6,4],[20,-6,4],[13,7,3]]:
		pillar(Vector3(row[0],0,row[1]),row[2])
	for i in 85:
		var pos=Vector3(rng.randf_range(-18,20),0,rng.randf_range(-9,9))
		if absf(pos.z)<4. or absf(pos.x+11)<2:continue
		f.ball(self,pos,Vector3(1.1,.42,.9)*rng.randf_range(.28,1.),f.pbr("stone"))
	for i in 4:
		var p=Vector3(4.3*i+6.6,0,9.3)
		f.show_mesh(self,geo.woods.trunks[4],p,Vector3(.75,1.26,.75),f.pbr("bark"))
		f.show_mesh(self,geo.woods.types[4],p,Vector3(.75,1.26,.75),geo.woods.foliage)
		f.solid(self,p+Vector3.UP*2,Vector3(.45,4,.45),0,true)
	for j in 4:
		var p=[Vector3(-6,0,-8),Vector3(4,0,-8),Vector3(11,0,7),Vector3(-9,0,8)][j]
		Gems.vein(self,f,p,[2,1,2,0][j],4.6)
		var slab=f.group(self,p+Vector3(1.95,0,0))
		slab.rotation.y=PI if p.z>0 else 0
		f.box(slab,Vector3.UP*2.35,Vector3(2.06,5.5,.97),Gems.stone(f),true)
		Gems.knot(slab,f,Vector3(0,3.62,.65),.8,shade)
		for a in 3:
			f.box(slab,Vector3(0,2.19-a*.6,.5),Vector3(.24,.24,.046),magic).rotation.z=PI*.25
	sanctuary()
	grove()
	hearth()
	add_child(witness)
	witness.position=Vector3(1.02,0,2.1)
	witness.rotation.y=1.2
	witness.setup(f)
	var grass=[]
	for i in 640:
		var p=Vector3(rng.randf_range(-17.,18.),0,rng.randf_range(-9.,9.))
		if p.length()<2.45 or (p.x<0 and absf(p.z)<1.9) or absf(p.x+11)<1.6:continue
		grass.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.54,1.42)),p))
	f.batch(self,geo.woods.herb,grass,geo.woods.foliage,110)
	particles(self,Vector3(0,2,0),magic,80,.021,Vector3(21,3,14),Vector3(.05,.024,0),9.)
	
func surface(p):
	if absf(p.x+19)<1.56 and p.y>=.79 and p.y<6.99:return .152*clampf(floorf((p.y-.79)/.42)+1,1,15)
	if absf(p.x+19)<2.5 and p.y>=6.96 and p.y<=9.74:return 2.28
	return geo.altitude(p.x,p.y)

func pillar(p,h):
	f.box(self,p+Vector3.UP*h*.5,Vector3(.85,h,.85),f.pbr("wall"),true)
	for y in [.2,h-.18]:f.box(self,p+Vector3.UP*y,Vector3(1.14,.36,1.14),f.pbr("stone"))
	f.ring(self,p+Vector3.UP*(h+.17),.48,.018,shade).rotation.x=PI*.5
	f.ball(self,p+Vector3.UP*(h+.17),Vector3(.09,.27,.09),shade)
	candles.append(f.light(self,p+Vector3.UP*(h+.33),"edac61",1.3,5))

func wall(a,b,h):
	var d=b-a
	var yaw=-d.angle()
	var mid=(a+b)*.5
	var at=Vector3(mid.x,0,mid.y)
	f.box(self,at+Vector3.UP*(h*.5-5),Vector3(d.length()+.25,h+10,1.1),f.pbr("wall"),true,yaw)
	var n=ceili(d.length()/1.24)
	for i in n:
		var pt=a.lerp(b,(i+.5)/n)
		var height=rng.randf_range(.11,1.3)
		var block=Vector3(pt.x,h+height*.5-.05,pt.y)
		f.box(self,block,Vector3(d.length()/n+.04,height,1.02),f.pbr("wall"),false,yaw).rotation.z=rng.randf_range(-.076,.076)
		if i%3==0:
			for j in 5:
				f.ball(self,block+Vector3(.54*sin(yaw),-.31*j,.54*cos(yaw)),Vector3(.6,.64,.55)*(1.-j*.09),f.mat("38573e"))
	
func gate(pos,yaw=0.):
	var n=f.group(self,pos)
	n.rotation.y=yaw
	for s in [-1,1]:
		f.box(n,Vector3(2.42*s,1.8,0),Vector3(1.55,6.7,2.5),f.pbr("wall"),true)
		f.box(n,Vector3(2.42*s,2.8,0),Vector3(1.8,.31,2.74),f.pbr("stone"))
		f.ball(n,Vector3(2.42*s,2.32,1.33),Vector3(.14,.41,.14),shade)
		candles.append(f.light(n,Vector3(2.42*s,2.38,1.6),"ffc073",2.0,5))
	for i in 15:
		var a=PI*(i+.5)/15.
		f.box(n,Vector3(cos(a)*2.11,2.9+sin(a)*2.11,0),Vector3(1.,.55,2.42),f.pbr("stone")).rotation.z=a
	f.box(n,Vector3(0,5.57,0),Vector3(6.42,1.17,2.21),f.pbr("wall"))
	for s in [-1,1]:f.ring(n,Vector3(0,5.78,s*1.13),.44,.021,shade).rotation.x=PI/2
	for side in [-1,1]:
		f.box(n,Vector3(2.51*side,7.31,0),Vector3(1.,3.23,1.74),f.pbr("wall"))
		f.box(n,Vector3(2.51*side,8.85,0),Vector3(1.22,.3,1.92),f.pbr("stone"))
		Gems.vein(n,f,Vector3(2.51*side,8.95,0),1,1.73,false)
		Gems.knot(n,f,Vector3(0,7.91,side*.37),1.39,shade)
	f.ring(n,Vector3(0,7.91,0),1.58,.13,f.pbr("stone")).rotation.x=PI/2
	f.ring(n,Vector3(0,7.91,0),1.81,.033,magic).rotation.x=PI/2
	for i in 6:f.box(n,Vector3(i-2.5,6.31,0),Vector3(.78,rng.randf_range(.37,1.28),1.84),f.pbr("wall"))

func crag(p,r,h,m,lean=0.):
	var st=f.surface()
	var prev=[]
	var widths=[]
	for i in 17:widths.append(rng.randf_range(.81,1.12))
	for j in 10:
		var row=[]
		var w=[1.24,1.1,1.13,1.,.89,.96,.78,.74,.62,.01][j]
		for i in 17:
			var a=TAU*i/17
			var rr=r*w*widths[i]*rng.randf_range(.87,1.1)
			row.append(Vector3(cos(a)*rr+lean*j/9.,h*(j/9.+rng.randf_range(-.041,.039)),sin(a)*rr*.82))
		if j>0:
			for i in 17:
				f.tri(st,prev[i-1],prev[i],row[i],Color.WHITE)
				f.tri(st,prev[i-1],row[i],row[i-1],Color.WHITE)
		prev=row
	var rock=f.finish(self,st,m,true)
	rock.position=p
	var shape=rock.get_child(0).get_child(0).shape
	shape.backface_collision=true

func tower(p,tall):
	var peak=49. if tall else 36.
	crag(p-Vector3.UP*17,17 if tall else 20,peak+20.,f.pbr("rock"))
	for j in 17:
		var v=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/17)
		crag(p+v*rng.randf_range(9.,15.)-Vector3.UP*16,3.4,peak*rng.randf_range(.32,.92)+14.,f.pbr("rock"),-v.x*3.)
		if j%3==0:Gems.vein(self,f,p+v*13.+Vector3.UP*(peak*.23),1 if tall else 2,7.)
	var top=f.group(self,p+Vector3.UP*(peak-2.))
	top.rotation.y=.37 if tall else -.22
	var span=9. if tall else 13.
	var h=16. if tall else 11.
	var dark=f.mat("171626")
	f.box(top,Vector3(0,h*.5,0),Vector3(span,h,9.5),f.pbr("wall"),true)
	for s in [-1.,1.]:
		Gems.knot(top,f,Vector3(0,h-6.1,s*4.99),1.75,shade if tall else magic)
		for i in 3:
			var x=(i-1)*span*.29
			var pos=Vector3(x,h-2.65,s*4.77)
			f.box(top,pos,Vector3(1.1,2.04,.2),dark)
			f.box(top,pos+Vector3.UP*1.12,Vector3(1.45,.32,.38),f.pbr("stone"))
			f.box(top,Vector3(s*(span/2+.02),h-3.5,(i-1)*2.93),Vector3(.16,2.1,.83),dark)
		for j in 9:
			f.box(top,Vector3((j-4)*span/9.,h,s*4.15),Vector3(span/9.,rng.randf_range(.4,2.6),1.25),f.pbr("wall"))
	if not tall:
		f.box(top,Vector3(0,h,.1),Vector3(span+1,.43,10.6),f.pbr("bark"))
		for i in 20:f.box(top,Vector3(-6.+i*.63,h+.92,-5.1),Vector3(.08,1.84,.08),dark)
		f.box(top,Vector3(0,h+1.84,-5.1),Vector3(span,.09,.08),dark)

func sanctuary():
	for at in [[-58,-88,15],[-59,-102,12],[-82,-109,18],[-88,-95,15],[-83,-84,11],[-64,-114,22],[-54,-65,11],[-35,-58,10],[-24,-47,13]]:
		var loc=geo.ground(at[0],at[1])
		var lean=rng.randf_range(-2.,2.)
		crag(loc-Vector3.UP*5,4.7,at[2]+5,Gems.stone(f),lean)
		var summit=loc+Vector3(lean,at[2]-.96,0)
		if at[2]%2:
			for m in [[geo.woods.trunks[2],f.pbr("bark")],[geo.woods.types[2],geo.woods.foliage]]:
				f.show_mesh(self,m[0],summit,Vector3(.67,.54,.67),m[1]).rotation.z=lean*.12
		for i in 6:
			var start=summit+Vector3.RIGHT.rotated(Vector3.UP,i)*.28
			f.stem(self,start,start+Vector3(cos(i)*1.81,-2.36,sin(-i)*1.81),.072,f.pbr("bark"))
	var center=geo.ground(SHRINE.x,SHRINE.y)
	crag(geo.ground(-63,-94)-Vector3.UP*3,2.,10.,Gems.stone(f))
	crag(geo.ground(-63,-101)-Vector3.UP*3,2.,10.,Gems.stone(f))
	var lintel=geo.ground(-63,-97)+Vector3.UP*5.7
	for i in range(-2,3):
		var cap=lintel+Vector3(.19*sin(i),.34*cos(i),i*1.78)
		f.ball(self,cap,Vector3(3.92+.19*cos(i),2.82,3.8),Gems.stone(f))
		f.solid(self,cap,Vector3(3.1,2.42,2.31))
		f.ball(self,cap+Vector3.UP*1.24,Vector3(2.53,.39,2.65),f.mat("57714b"))
	for i in 9:
		var a=(i+.5)*TAU/9
		var p=geo.ground(SHRINE.x+5*cos(a),SHRINE.y+5*sin(a))
		crag(p-Vector3.UP*.49,.79,3,Gems.stone(f))
		f.ring(self,p+Vector3.UP*2.58,.263,.017,magic).rotation=Vector3(PI/2,-a,0)
		for j in 4:
			var q=geo.ground(p.x+rng.randf_range(.7,1.7),p.z+rng.randf_range(-1.,1.))
			f.cyl(self,q+Vector3.UP*.16,.049,.39,f.mat("a1be99"))
			f.ball(self,q+Vector3.UP*.33,Vector3(.34,.17,.34),magic)
	f.light(self,center+Vector3.UP*2,"48c9b0",1.24,10.)
	particles(self,center+Vector3.UP*2,magic,84,.05,Vector3(7,2,7),Vector3(.1,.04,.05),7.)

func hearth():
	var stone=f.pbr("stone")
	for i in 19:
		var a=TAU*i/19
		f.box(self,Vector3(.99*cos(a),.16,.99*sin(a)),Vector3(.46,rng.randf_range(.28,.48),.333),stone,false,-a).rotation.z=rng.randf_range(-.2,.2)
	f.solid(self,Vector3.UP*.34,Vector3(2.19,.7,2.19),0,true)
	for j in 13:
		var a=TAU*j/13
		f.stem(self,Vector3(.81*cos(a),.19,.81*sin(a)),Vector3(.24*cos(a+.8),.75,.24*sin(a+.8)),.092,f.pbr("bark"))
	for j in 40:
		var v=Vector3(rng.randf_range(.2,.8),.16,0).rotated(Vector3.UP,TAU*rng.randf())
		f.ball(self,v,Vector3(.24,.18,.24),f.mat("ff6026",rng.randi_range(1,4)))
	for j in 3:f.ring(self,Vector3.UP*.019,1.43+j*.095,.009,shade)
	var flames=ShaderMaterial.new()
	flames.shader=preload("res://echo/flame.gdshader")
	for i in 4:
		var q=QuadMesh.new()
		q.size=Vector2(2.1,2.22+i*.145)
		var n=f.show_mesh(self,q,Vector3(0,q.size.y*.5+.09,0),Vector3.ONE,flames)
		n.rotation.y=PI*i/4
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow=f.light(self,Vector3(0,1.3,0),"ff8b38",6.,11.)
	particles(self,Vector3.UP*.94,f.mat("ff9c36",3.9),145,.029,Vector3(.51,.21,.51),Vector3(.06,.68,.085),2.8)
	var smoke=f.mat("584d65")
	smoke.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke.albedo_color=Color(.31,.28,.36,.065)
	particles(self,Vector3.UP*2.,smoke,12,.54,Vector3(.18,.28,.14),Vector3(.065,.24,0),3.7)

func particles(parent,p,material,count,size,area,g,life):
	var fx=CPUParticles3D.new()
	fx.amount=maxi(1,int(count*geo.cfg.motes))
	fx.lifetime=life
	fx.preprocess=life
	fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	fx.emission_box_extents=area
	fx.initial_velocity_min=.19
	fx.initial_velocity_max=.67
	fx.gravity=g
	fx.direction=Vector3.UP
	fx.spread=35
	fx.scale_amount_min=.36
	fx.scale_amount_max=1.35
	var sphere=SphereMesh.new()
	sphere.radial_segments=5
	sphere.rings=2
	sphere.radius=size*.5
	sphere.height=size
	sphere.material=material
	fx.mesh=sphere
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(fx)
	fx.position=p
	fx.visibility_range_end=90
	embers.append(fx)

func tick(dt,eye):
	elapsed+=dt
	glow.light_energy=3.68+.47*sin(elapsed*17.)+.76*sin(elapsed*8.6)+.28*cos(elapsed*26.1)
	witness.tick(dt,eye)

func grove():
	var meadow=[]
	var moss=f.mat("45583c")
	var pools=f.mat("8fe7ca",2.5)
	var amber=f.mat("efa965",1.14)
	# Keep the northern footpath and the way back from the ring clear.
	var trees=[[-48,-90,1],[-45,-85,2],[-38,-89,0],[-34,-85,3],[-32,-84,1],[-29,-83,6],[-25,-79,1],[-42,-75,2],[-45,-73,0],[-38,-74,1],[-33,-73,4],[-28,-71,1],[-26,-68,7],[-46,-68,6],[-45,-63,3],[-50,-75,1],[-37,-97,2],[-26,-89,1],[-23,-84,4],[-31,-76,5]]
	for row in trees:
		var p=geo.ground(row[0],row[1])
		var k=row[2]
		var s=rng.randf_range(.85,1.34)
		var rot=rng.randf()*TAU
		f.show_mesh(self,geo.woods.trunks[k],p-Vector3.UP*.3,Vector3.ONE*s,geo.woods.bark[int(k==3)]).rotation.y=rot
		if geo.woods.types[k]:f.show_mesh(self,geo.woods.types[k],p-Vector3.UP*.3,Vector3.ONE*s,geo.woods.foliage).rotation.y=rot
		f.solid(self,p+Vector3.UP*2.,Vector3(.58*s,4.,.58*s),0.,true)
		for j in 3:
			var spot=geo.ground(p.x+rng.randf_range(-.8,.8),p.z+rng.randf_range(-.8,.8))
			f.ball(self,spot,Vector3(1.4,.51,1.38),moss if j==1 else f.pbr("stone"))
	var road=PackedVector2Array([Vector2(-63,-97),Vector2(-52,-94),ForestStart,Vector2(-21,-74),Vector2(-5.64,-56.08)])
	for i in 1680:
		var pt=Vector2(rng.randf_range(-52,-18),rng.randf_range(-94,-66))
		var near=INF
		for j in range(1,road.size()):
			near=minf(near,Geometry2D.get_closest_point_to_segment(pt,road[j-1],road[j]).distance_to(pt))
		if near<1.65 or geo.soil.get_pixelv(geo.pixel(pt.x,pt.y)).r>.3:continue
		var p=geo.ground(pt.x,pt.y)
		meadow.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.55,1.63)),p))
		if i%19==0:
			f.cyl(self,p+Vector3.UP*.173,.022,.34,moss)
			f.ball(self,p+Vector3.UP*.352,Vector3(.231,.099,.23),pools if i%3==0 else amber)
	f.batch(self,geo.woods.herb,meadow,geo.woods.foliage,107)
	var source=geo.ground(-40,-80)
	particles(self,source+Vector3.UP,magic,96,.046,Vector3(9,1,7),Vector3(0,.01,0),5.)
	candles.append(f.light(self,source+Vector3(-2,1.2,2),"48c9b0",1.55,6.))
	candles.append(f.light(self,geo.ground(-34,-83)+Vector3.UP*1.94,"dba571",2.,8.))
	f.stem(self,geo.ground(-44,-74)+Vector3.UP*.31,geo.ground(-40,-74)+Vector3.UP*.31,.34,f.pbr("bark"))
	f.solid(self,geo.ground(-42,-74)+Vector3.UP*.33,Vector3(4.,.69,.67))
	var light_mat=ShaderMaterial.new()
	light_mat.shader=preload("res://echo/ray.gdshader")
	for i in 4:
		var mesh=QuadMesh.new()
		mesh.size=Vector2(1.5+i*.48,17)
		var n=f.show_mesh(self,mesh,source+Vector3(i*2-4,5.4,i*.64),Vector3.ONE,light_mat)
		n.rotation=Vector3(.0,-.8,-.52)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		candles.append(n)
const ForestStart=Vector2(-39.85,-80.57)
