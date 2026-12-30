extends Node3D
const Gem=preload("res://pilgrimage/gems.gd")
const Rock=preload("res://pilgrimage/sites.gd")
var f
var a
var local
var rng=RandomNumberGenerator.new()
var clock=0.
var creatures=[]
var spirits=[]
var fires=[]
var star
var lamp
var petals
var kind
var id
var pulse=0.
var color
var event

func floor_at(p):
	var v=p+position
	return Vector3(p.x,(a.app.village.terrain.elevation(v) if local else a.app.ruins.surface(Vector2(v.x,v.z)))-position.y,p.z)

func build(field,i,meeting):
	a=field
	id=i
	event=meeting
	f=a.app.forge
	var def=a.PLACES[i]
	local=def[2]
	var p=def[3]
	position=Vector3(p.x,0,p.y)
	position.y=floor_at(Vector3.ZERO).y
	kind=def[4]
	rng.seed=41780+i
	color=["ffe69a","9adcf5","65ffd5","ffb769","ffbc89","e094fa","97c8ff","94ffd2"][kind]
	var gold=f.mat("e5a84e",.36)
	var light=f.mat(color,1.98)
	var rock=f.pbr("stone")
	var wood=f.pbr("bark")
	var base=Vector3.UP*.1
	var ring_radius=.83
	if i==28:
		for j in [-1,1]:
			for d in 4:
				Rock.block(self,f,rng,floor_at(Vector3(j*(2.5+d*1.52),0,-1.7+d*.23)),1.44,6.-d*1.1)
			Gem.vein(self,f,floor_at(Vector3(j*1.86,0,.06)),1,1.57)
		f.ball(self,Vector3(0,4.23,-1.67),Vector3(5,2.52,4),rock)
		f.ball(self,Vector3(0,.27,-1.44),Vector3(4.,6.,1.61),f.mat("090b1a"))
		f.box(self,Vector3(0,.7,-1.4),Vector3(3.9,3.,.95),f.mat("090b1a"),true)
		base=Vector3(0,1.76,-.38)
		f.ring(self,base,.75,.026,gold).rotation.x=PI*.5
	else:
		match kind:
			0:
				var top=Vector3(-.2,2.46,0)
				f.stem(self,-Vector3.UP*.22,top,.34,wood)
				f.solid(self,Vector3.UP,.64*Vector3(1,4,1),0,true)
				var leaves=[[],[],[]]
				for j in 12:
					var v=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
					var branch=top+v*rng.randf_range(1.,2.55)+Vector3.UP*rng.randf_range(.27,1.8)
					f.stem(self,top-Vector3.UP*rng.randf_range(.15,1.1),branch,.119,wood)
					f.stem(self,Vector3.UP*.4,floor_at(v*.94),.123,wood)
					for h in 25:
						var x=branch+Vector3(rng.randf_range(-.74,.74),rng.randf_range(-.32,.42),rng.randf_range(-.68,.68))
						leaves[h%3].append(Transform3D(Basis().scaled(Vector3(.81,.51,.71)),x))
					var end=branch-Vector3.UP*rng.randf_range(.83,1.47)
					f.stem(self,branch,end,.009,gold)
					f.ball(self,end,Vector3(.138,.18,.138),light)
				for k in 3:f.batch(self,f.unit_ball,leaves[k],f.mat((["963c51","ec8b72","ffd49c"] if id==0 else ["336c64","4a9472","a6bc62"])[k]))
				base=Vector3(-.11,1.48,.46)
			1:
				for j in 9:
					var lo=floor_at(Vector3((j-4)*.38,0,0))
					var tip=lo+Vector3.UP*(1.9+.15*j+.35*cos(j))
					f.cyl(self,lo+Vector3.UP*.28,.13,.86,rock,true)
					f.stem(self,lo+Vector3.UP*.55,tip,.02 if j in [0,8] else .009,light)
					f.ball(self,tip,Vector3.ONE*.15,gold)
					if j:f.stem(self,tip,tip+Vector3(-.38,-.15+.35*(cos(j-1)-cos(j)),0),.09,wood)
				base=Vector3(0,.86,.27)
			2:
				f.cyl(self,Vector3.DOWN*.06,1.14,.94,f.pbr("wall"),true)
				f.cyl(self,Vector3.UP*.42,1.,.045,f.mat("216a74",.23) if i==2 else f.mat("239893",.58))
				for j in 3:f.ring(self,Vector3.UP*.46,.21+j*.29,.011,light)
				base=Vector3.UP*1.18
			3:
				hearth()
				base=Vector3.UP*1.78
			4,7:
				var n=2 if kind==4 else 7
				for j in n:
					var b=PI*.5+j*PI if n==2 else .67+(TAU-1.34)*j/(n-1)
					var x=floor_at(Vector3.BACK.rotated(Vector3.UP,b)*(1.95 if n==2 else 4.64))
					Rock.block(self,f,rng,x,.64 if n==2 else .39,3.8 if n==2 else 1.33+rng.randf())
					f.ball(self,x+Vector3.UP*1.3-x.normalized()*.58,Vector3(.102,.24,.1),light)
				base=Vector3.UP*1.97
				f.ring(self,base,1.4,.064,gold).rotation.x=PI*.5
				f.ring(self,base,1.26,.014,light).rotation.x=PI*.5
				ring_radius=1.48
			5:
				for j in 14:
					var x=floor_at(Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*rng.randf_range(.32,1.87))
					var h=rng.randf_range(.52,1.67)
					f.cyl(self,x+Vector3.UP*(h*.41),.11,h*1.3,f.mat("b496bc"))
					f.ball(self,x+Vector3.UP*h,Vector3(h,.46,h),f.mat("824592",.46))
					f.ring(self,x+Vector3.UP*(h-.086),h*.464,.022,light)
				base=Vector3.UP*2.31
			6:
				f.cyl(self,Vector3.UP*.22,.71,.86,rock,true)
				base=Vector3.UP*1.96
				for j in 4:
					var r=f.ring(self,base,1.+.14*j,.026,gold)
					r.rotation=Vector3(j*.71,.81*j,.82)
					f.ball(r,Vector3.RIGHT*(1.+j*.14),Vector3.ONE*.17,light)
	star=Gem.knot(self,f,base,.38 if kind!=4 else .77,light)
	f.ring(self,Vector3.UP*.069,ring_radius,.015,light)
	lamp=f.light(self,Vector3(0,1.44,.65),color,2.,5.)
	garden(light)
	if meeting==1:
		if kind!=3:
			hearth()
		var fa=preload("res://fauna.gd").new()
		add_child(fa)
		for j in 6:
			var model=fa.model(["hare","roe_deer","stag","fox","boar","hare"][j])
			var x=floor_at(Vector3.BACK.rotated(Vector3.UP,.94+j*.87)*2.5)
			model.node.position=x
			model.node.rotation.y=atan2(x.x,x.z)
			creatures.append(model.head)
	elif meeting==2:
		for j in 5:
			var soul=preload("res://echo/spirit.gd").new()
			soul.profile={"id":"circle-%d-%d"%[i,j],"outfit":["315365","38264e","774652"][j%3]}
			add_child(soul)
			soul.position=floor_at(Vector3.BACK.rotated(Vector3.UP,.98+j*1.07)*2.92)+Vector3.UP*.96
			soul.pose(-soul.position,0.,"TALKING",1.)
			spirits.append(soul)
		f.ring(self,Vector3.UP*.14,2.9,.016,light)
	if a.state.found.has(str(i)):awaken()
	refresh()

var motif
func refresh():
	if id not in [0,2,19,24,27,29,30,31,32]:return
	if is_instance_valid(motif):motif.free()
	if id==32 and spirits:spirits[0].position=floor_at(Vector3.BACK.rotated(Vector3.UP,.98)*2.92)+Vector3.UP*.96
	motif=preload("res://wild/motif.gd").new()
	add_child(motif)
	motif.build(self)

func hearth():
	for j in 11:
		f.ball(self,Vector3.BACK.rotated(Vector3.UP,j*TAU/11)*.72,Vector3(.45,.46,.39),f.pbr("rock"))
	for j in 7:
		var t=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/7)*.32
		f.stem(self,t*1.66,Vector3.UP*.33-t,.097,f.pbr("bark"))
		fires.append(f.show_mesh(self,f.unit_cone,t+Vector3.UP*.53,Vector3(.31,1.,.32),f.mat("ff741d" if j%2 else "ffd36c",2.5)))
	f.light(self,Vector3.UP*1.1,"ff7531",4.,6.)

func garden(light):
	var grass=[[],[],[]]
	var sparks=[]
	for j in 112:
		var pos=Vector3.BACK.rotated(Vector3.UP,rng.randf_range(.44,5.84))*rng.randf_range(3.,7.6)
		for k in 9:
			var p=floor_at(pos+Vector3(rng.randf_range(-.55,.55),0,rng.randf_range(-.54,.54)))
			var y=rng.randf_range(.17,.51)
			var b=Basis(Vector3.UP,k*.75)*Basis(Vector3.RIGHT,rng.randf_range(.16,.88))*Basis().scaled(Vector3(.121,y,.086))
			grass[k%2].append(Transform3D(b,p+b.y*.43))
			if k in [1,3]:grass[2].append(Transform3D(Basis().scaled(Vector3(.097,.154,.098)),p+b.y*.9))
		sparks.append(Transform3D(Basis().scaled(Vector3.ONE*rng.randf_range(.019,.046)),pos+Vector3.UP*rng.randf_range(.24,2.73)))
	for i in 3:f.batch(self,f.unit_cone if i<2 else f.unit_ball,grass[i],f.mat(["477963","7e994c","c780bd" if id%2 else "f5bb6b"][i],.17))
	petals=f.batch(self,f.unit_ball,sparks,light)

func awaken():
	pulse=2.3
	star.material_override=f.mat("fff1a7",2.27)
	star.scale=Vector3.ONE*1.2

func _process(dt):
	clock+=dt
	pulse=maxf(0,pulse-dt)
	star.rotation.z=.14*sin(clock)+pulse*2.7
	petals.rotation.y=clock*.08
	petals.position.y=sin(clock)*.17
	lamp.light_energy=2.+pulse*2.+.41*sin(clock*4.)
	for j in fires.size():
		fires[j].scale.y=.87+.31*sin(clock*7.+j)+.22*sin(clock*13.+j*3.)
		fires[j].rotation.z=.22*sin(clock*4.+j)
	for j in creatures.size():creatures[j].rotation.x=-.31+.32*sin(clock*1.45+j*2.)
	for s in spirits:s.pose(-s.position,0.,"TALKING",dt)
	if id==32:motif.guide(dt)
