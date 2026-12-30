extends Node3D
# Centreline and height are shared between the passage, walking envelope and escort.
const Rock=preload("res://pilgrimage/sites.gd")
const Gem=preload("res://pilgrimage/gems.gd")
var r
var f
var hero
var hen
var ghost=[]
var chains=[]
var key
var lamp
var cam=Camera3D.new()
var clock=0.
var pt=Vector2(0,1.7)
var escort=36.
var face=.13
var steps=preload("res://echo/footfalls.gd").new()
var air=AudioStreamPlayer.new()
var mark
var veil=[]
var rng=RandomNumberGenerator.new()
func mid(t):
	return sin(t*.245)*2.*smoothstep(0,7,t)*(1.-smoothstep(24,32,t))
func at(t,x=0.):
	return Vector3(mid(t)+x,-.14*minf(32.,t),-t)
func width(t):
	return 2.24+smoothstep(25.,33.,t)*3.6+1.97*exp(-pow((t-13.)/4.,2.))
func snapshot():
	return {"x":pt.x,"depth":pt.y,"escort":escort,"yaw":face,"zoom":cam.size}
func build(owner_node,s):
	r=owner_node
	f=r.app.forge
	rng.seed=6662
	pt.y=clampf(float(s.get("depth",1.7)),.4,39.)
	pt.x=clampf(float(s.get("x",0.)),mid(pt.y)-width(pt.y),mid(pt.y)+width(pt.y))
	face=float(s.get("yaw",.13))
	escort=clampf(float(s.get("escort",36.)),1.,36.)
	var e=WorldEnvironment.new()
	e.environment=Environment.new()
	var env=e.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("090718")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("9d92c3")
	env.ambient_light_energy=.41
	env.glow_enabled=r.app.options.glow
	env.glow_intensity=.58
	env.fog_enabled=r.app.options.fog
	env.fog_density=.009
	env.fog_light_color=Color("342047")
	add_child(e)
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.current=true
	cam.size=clampf(float(s.get("zoom",10.4)),6.,14.)
	var brass=f.mat("e5a56a",.42)
	var gleam=f.mat("80ffd9",2.1)
	var dark=f.mat("2b1d30")
	var stone=f.pbr("wall")
	var iron=f.mat("9a7773")
	for i in range(-1,43):
		var here=at(i)
		f.box(self,here+Vector3.DOWN*.31,Vector3(width(i)*2+3,.6,1.19),f.pbr("rock")).rotation.x=-.139 if i<32 else 0.
		for j in [-1,1]:
			var p=at(i,j*(width(i)+1.55))
			if i%2==0:
				Rock.block(self,f,rng,p,1.32,2.1+rng.randf()*3.)
				if i%6==0:Gem.vein(self,f,p-Vector3.RIGHT*j*1.04,i%5%3,rng.randf_range(.8,2.),false)
			if i%4==0:
				var pos=at(i,j*(width(i)+.08))
				f.cyl(self,pos,.16,1.1,stone)
				f.ball(self,pos+Vector3.UP*.66,Vector3(.14,.29,.14),gleam if j<0 else brass)
				if i%8==0:f.light(self,pos+Vector3.UP*1.38,"7dcaff" if j<0 else "ffac6a",2.,6.)
		if i in [3,8,16,24,29,34]:
			for j in 17:
				var p=at(i,(j-8)*.21)
				f.ball(self,p+Vector3.UP*.013,Vector3(.12,.026,.13),brass)
	for i in 9:
		Rock.block(self,f,rng,at(42,1.63*(i-4)),1.44,6.+rng.randf())
	var center=at(36)
	for j in 3:
		f.ring(self,center+Vector3.UP*.045,1.55+j*.62,.017,brass if j!=1 else gleam)
	var halo=center+Vector3(0,2.63,-3.3)
	for j in 3:veil.append(f.ring(self,halo,1.88+j*.29,.031,brass if j!=1 else gleam))
	for circle in veil:circle.rotation.x=PI*.5
	for j in 28:
		var b=Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/28.)
		f.stem(self,halo+b*2.15,halo+b*(2.61 if j%2 else 3.06),.022,brass)
	Gem.knot(self,f,halo,1.62,gleam)
	for i in 4:
		var v=at([10.,14.,21.,33.][i],[-2.65,2.93,1.54,-4.][i])
		var bird=preload("res://pilgrimage/bird.gd").new()
		add_child(bird)
		bird.position=v+Vector3.UP*.86
		bird.rotation.y=signf(v.x-mid(-v.z))*1.28
		var m=f.mat("83dfde",.49).duplicate()
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color=Color("9cd6f097")
		for c in bird.find_children("*","MeshInstance3D",true,false):c.material_override=m
		ghost.append(bird)
		for j in 23:
			var q=v+Vector3(.046*j,.08+.006*j*j,.036*j)
			f.ring(self,q,.076,.017,iron).rotation.x=j%2*1.57
		# A second, enlarged silhouette facing each bird on the rear wall.
		var side=-1. if i%2==0 else 1.
		var panel=f.group(self,at(-v.z,side*(width(-v.z)+.49))+Vector3.UP*1.38)
		panel.rotation.y=-side*1.16
		for q in [[0.,0.,1.24,.98],[.4,.61,.66,.63],[.76,.64,.39,.14],[-.64,.42,.81,.24]]:
			f.ball(panel,Vector3(q[0],q[1],0),Vector3(q[2],q[3],.09),dark)
		f.box(panel,Vector3(0,0,-.17),Vector3(2.74,2.93,.19),stone)
		for j in 5:
			f.ball(panel,Vector3(-1.32+j*.67,1.38,-.2),Vector3(.88,.4,.59),f.pbr("rock"))
		chains.append(panel)
	f.light(self,center+Vector3(0,3.,1.5),"ffb972",6.,9.)
	f.light(self,center+Vector3(1.,3.,-2.),"55cffb",5.,8.)
	var sun=f.light(self,at(11)+Vector3(-.6,1.74,2.),"ffaf59",4.,8.)
	sun.shadow_enabled=r.app.options.shadows
	key=f.group(self,at(12)+Vector3.UP*1.)
	f.ring(key,Vector3.ZERO,.21,.046,brass).rotation.x=PI*.5
	f.stem(key,Vector3.DOWN*.16,Vector3.DOWN*.64,.049,brass)
	f.stem(key,Vector3.DOWN*.54,Vector3(.18,-.54,0),.046,brass)
	key.visible=false
	var sparks=[]
	for i in 290:
		var z=rng.randf_range(0.,39.)
		var p=at(z,rng.randf_range(-width(z),width(z)))+Vector3.UP*rng.randf_range(.04,3.8)
		sparks.append(Transform3D(Basis().scaled(Vector3.ONE*rng.randf_range(.012,.036)),p))
	f.batch(self,f.unit_ball,sparks,brass)
	for j in range(10):
		var x=Vector3.RIGHT.rotated(Vector3.UP,(j-4.5)*.24+PI*.5)
		var pos=center+x*4.86
		var h=rng.randf_range(.61,1.67)
		f.cyl(self,pos,.23,h*2.,stone)
		f.cyl(self,pos+Vector3.UP*h,.31,.16,brass)
		f.ball(self,pos+Vector3.UP*(h+.27),Vector3(.11,.37,.11),gleam)
	hero=preload("res://pilgrimage/bird.gd").new()
	add_child(hero)
	lamp=f.light(self,Vector3.ZERO,"ffc781",2.64,5.5)
	if not r.app.byti.s.has("outside"):
		hen=r.make_hen(self)
		mark=r.tag(hen,"?")
	add_child(steps)
	add_child(air)
	air.stream=preload("res://echo/sound/veil.wav")
	air.play()

	refresh(0.)

func move(dir,dt,run):
	var start=pt
	var v=r.app.veil.cave_motion(dir,dt,6.1 if run else 3.55)
	pt+=Vector2(v.x,-v.z)*dt
	pt.y=clampf(pt.y,.4,39.)
	pt.x=clampf(pt.x,mid(pt.y)-width(pt.y),mid(pt.y)+width(pt.y))
	var walk=pt.distance_to(start)
	hero.animate(dir if walk>.0001 else Vector3.ZERO,walk/maxf(dt,.001),dt)
	steps.advance(dt,walk,"rock",r.app.options.effects)
func refresh(dt):
	hero.position=at(pt.y,pt.x-mid(pt.y))+Vector3.UP*(.89+r.app.veil.cave_height)
	lamp.position=hero.position+Vector3.UP*.92+Vector3.BACK*.53
	cam.position=hero.position+Vector3(0,13,14).rotated(Vector3.UP,face)
	cam.look_at(hero.position+Vector3.FORWARD*.85)
	key.rotation.y+=dt
	air.volume_db=linear_to_db(maxf(.0001,.24*r.app.options.ambience*r.app.veil.spirit.duck))
	for j in ghost.size():
		ghost[j].animate(Vector3.ZERO,0.,dt)
		ghost[j].position.y=at(-ghost[j].position.z).y+.86+sin(clock+j)*.11
		chains[j].rotation.z=.018*sin(clock*1.3+j)
	if is_instance_valid(hen):
		var pace=0.
		if r.app.byti.s.has("proof") and not r.app.byti.s.has("stay") and pt.y<escort and r.app.ui.section=="play":
			var prev=escort
			escort=move_toward(escort,maxf(2.,pt.y+.35),dt*3.85)
			pace=3.85 if prev!=escort else 0.
		hen.position=at(escort,.68)+Vector3.UP*1.18
		hen.animate(Vector3.BACK if pace else Vector3.ZERO,pace,dt)
		mark.hide()
func _physics_process(dt):
	clock+=dt
	if r.app.ui.section=="play":
		var k=r.app.keys.held
		face+=float(int(k.call(KEY_RIGHT))-int(k.call(KEY_Q)))*dt
		var dir=Vector3(int(k.call(KEY_D))-int(k.call(KEY_A)),0,int(k.call(KEY_S))-int(k.call(KEY_W))).normalized().rotated(Vector3.UP,face)
		move(dir,dt,k.call(KEY_SHIFT))
	refresh(dt)

