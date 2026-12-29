extends Node3D
# A small reusable flock. No physics bodies or pathfinding.
var a
var w
var f
var flock=[]
var flecks
var t=0.
var alarm=0.
var anchor=Vector3.INF
var zone=""
var spark
var body
var wings
var veil
func setup(owner):
	a=owner
	w=a.w
	f=w.forge
	body=f.mat("232239")
	wings=f.mat("393453")
	spark=f.mat("ffd998",1.3)
	for i in 16:
		var root=f.group(self)
		var is_bird=i%3==0
		f.ball(root,Vector3.ZERO,Vector3(.144,.151,.32) if is_bird else Vector3(.026,.034,.14),body)
		if is_bird:
			f.ball(root,Vector3(0,.067,-.12),Vector3.ONE*.127,body)
			f.stem(root,Vector3(0,.052,-.14),Vector3(0,.046,-.25),.025,wings)
		var pair=[]
		for side in [-1,1]:
			var wing=f.group(root)
			var col=wings if is_bird else f.mat(["e98a4f","76d9d4","f5ce70"][i%3],.24)
			f.ball(wing,Vector3(side*.174,0,0) if is_bird else Vector3(.053*side,0,0),Vector3(.41,.042,.154) if is_bird else Vector3(.12,.018,.1),col)
			pair.append(wing)
		flock.append([root,pair])
	flecks=CPUParticles3D.new()
	flecks.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flecks.emission_box_extents=Vector3(9,1.9,9)
	flecks.lifetime=5.
	flecks.mesh=f.unit_ball.duplicate()
	flecks.mesh.material=spark
	flecks.scale_amount_min=.011
	flecks.scale_amount_max=.043
	flecks.initial_velocity_max=.21
	flecks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flecks)
func _process(dt):
	if w==null:return
	visible=not w.title and not w.rpg.inside() and not w.editing and w.options.fauna>0 and w.ui.section in ["play","rest"]
	if not visible or w.ui.section!="play":return
	dt*=a.scale_time()
	t+=dt
	var p=a.floor_at()
	if b_zone()!=zone or p.distance_squared_to(anchor)>41.*41.:
		anchor=p
		zone=b_zone()
		alarm=0.
	var shore=zone=="obec" and w.byti.here().distance_to(w.byti.point("pond.water"))<18.
	var perch=zone=="hrad" and w.byti.here().distance_to(w.ruins.SHRINE)<24.
	var hub=w.byti.sites.pos("rock.amethyst")+Vector3(.8,2.1,0) if perch else anchor+Vector3(-6,1,-7)
	var flush=a.crow>1.3 or p.distance_squared_to(hub)<20.
	alarm=clampf(alarm+dt*(1.9 if flush else -.17),0.,1.)
	flecks.visible=not a.reduced() and not w.wild.riding()
	flecks.position=p+Vector3.UP*2.
	flecks.gravity=Vector3(.081*a.wind,-.12,.02)
	if flecks.amount!=w.options.fauna*22:flecks.amount=w.options.fauna*22
	for i in flock.size():
		var root=flock[i][0]
		root.visible=i<1+w.options.fauna*5
		if not root.visible:continue
		var bird=i%3==0
		var orbit=t*(.28 if bird else .86)+i*2.39
		var base=hub if bird else (w.byti.sites.pos("pond.water") if shore else anchor)
		var radius=1.1+alarm*9. if bird and perch else (9.+alarm*6. if bird else 1.6 if shore else 2.+.57*i)
		var h=(.46 if perch else 6.+i*.24)+alarm*6.8 if bird else .91+.35*sin(t*1.6+i)
		root.position=base+Vector3(cos(orbit)*radius,h+.14*cos(orbit*5.2),sin(orbit)*radius)
		root.rotation.y=PI-orbit
		var flap=.34+.56*sin(t*(8.1 if bird else 20.)+i)
		if bird and perch and alarm<.05:flap=-.7
		for j in 2:
			flock[i][1][j].rotation.z=(j*2-1)*flap
			flock[i][1][j].scale.z=.3 if shore and not bird else 1.
func b_zone():return w.byti.zone()
