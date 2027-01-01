extends Node3D
# All models and audio belong to the streamed glade. No detached timers or physics.
const Score=preload("res://rpg/score.gd")
var g
var f
var field
var motif:String
var first:bool
var step:=-1
var time:=0.
var actor:Node3D
var wings=[]
var root:Node3D
var origin:Vector3
var lights=[]
var notes=[]
var beat=0
var next=0.
var voices=[]
var color
var focus

func build(glade,kind,a):
	g=glade
	f=g.f
	field=g.a
	motif=kind
	first=a
	focus=g.get_node("Zmena_"+kind)
	position=focus.position
	color=f.mat("ffca6c" if first else "76e8d1",.74)
	time=g.id*.69
	set_process(false)

func floor_point(x,z):
	return g.floor_at(position+Vector3(x,0,z))-position

func change(value):
	if step==value:return
	step=value
	if is_instance_valid(root):root.free()
	actor=null
	wings.clear()
	lights.clear()
	root=f.group(self)
	if motif in ["scale","wheel"]:
		focus.scale=Vector3.ONE*[.53,.81,1.,1.][step]
	if step==0:return
	var oak=f.pbr("bark")
	var green=f.mat("598456")
	var gold=f.mat("ffb747",.26)
	var pale=f.mat("fff1cb")
	match motif:
		"scale":
			for j in 3:
				var p=floor_point(.42+.15*j,.14)
				f.ball(root,p+Vector3.UP*.071,Vector3(.16,.15,.15),f.mat("c4542a"))
			if first and step>=2:bird(Vector3(.19,1.43,0),false)
			if not first:
				for i in 4:
					var v=Vector3(.28,.99,.04).rotated(Vector3.UP,i*2.4)
					f.stem(root,Vector3.UP*.49,v,.023,oak)
					f.ball(root,v,Vector3(.36,.22,.33),green)
					if step>=2:f.ball(root,v+Vector3.UP*.089,Vector3.ONE*.121,pale)
		"pipes":
			var v=Vector3(0,1.62,0)
			f.stem(root,Vector3.DOWN*.1,v,.036,oak)
			actor=f.group(root,v)
			for i in 4:
				var h=.42+.071*i
				f.cyl(actor,Vector3(.18*i-.27,-h*.5,0),.026,h,gold if i%2 else color)
			f.stem(actor,Vector3.LEFT*.35,Vector3.RIGHT*.35,.021,oak)
		"table":
			if first:
				for i in 5:f.ball(root,Vector3(.06*i,.89,.06*sin(i)),Vector3.ONE*.051,gold)
				if step>=2:mouse(Vector3(-.36,.91,.06))
			else:
				for i in 6:f.box(root,Vector3(-.51+.12*i,.38,.195),Vector3(.013,.062,.015),color)
				if step>=2:f.ball(root,Vector3(.17,.45,0),Vector3(.12,.046,.38),pale).rotation.y=.8
		"loop":
			for i in 5:
				var p=floor_point(.29+i*.19,.22+i*.124 if first else -.26)
				for k in [-1,1]:
					f.box(root,p+Vector3.UP*.018,Vector3(.033,.023,.118),gold,false,.4*k)
			if step>=2:bird(floor_point(.94,.49)+Vector3.UP*.23,true)
		"window":
			if first:
				for j in 3:f.ring(root,Vector3(0,1.49+.033*j,0),.21+.024*j,.034,oak)
				for i in [-1,0,1]:f.ball(root,Vector3(.12*i,1.58,0),Vector3(.106,.16,.11),pale)
			if step>=2:bird(Vector3(.48,1.64,0),false)
		"wheel":
			for j in 6:
				var p=floor_point(.26+j*.16,.16*sin(j*2.))
				var v=p+Vector3.UP*(.2+.085*(j%3))
				f.stem(root,p,v,.018,green)
				f.ball(root,v,Vector3(.19,.084,.19),gold if j%2 else pale)
			if step>=2:butterfly()
		"sun":
			for i in 9:
				f.box(root,Vector3(0,.019,.02*i),Vector3(.36,.026,.032),gold,false,sin(i))
			if step>=2:
				if first:bird(Vector3.UP*.24,true)
				else:mouse(Vector3.UP*.07,true)
	if actor:origin=actor.position
	for j in 7:
		var p=Vector3(.79,1.92,.0).rotated(Vector3.UP,j*TAU/7.)
		lights.append(f.ball(root,p,Vector3.ONE*.081,color))
		lights.back().visible=step==3 or (step==2 and j==0)
	set_process(step>=2)

func bird(pos,hen):
	actor=f.group(root,pos)
	var dark=f.mat("151e34")
	var coat=f.mat("f3ddb5") if hen else dark
	var gold=f.mat("ffb54d",.35)
	f.ball(actor,Vector3.ZERO,Vector3(.49,.32,.28),coat)
	f.ball(actor,Vector3(.19,.17,0),Vector3(.26,.26,.23),coat)
	for s in [-1,1]:
		f.ball(actor,Vector3(.227,.20,.108*s),Vector3.ONE*.041,dark if hen else gold)
		f.stem(actor,Vector3(.069*s,-.18,0),Vector3(.069*s,0,0),.016,gold)
		f.ball(actor,Vector3(-.04,.01,.111*s),Vector3(.37,.19,.102),f.mat("b48662" if hen else "334255"))
	f.show_mesh(actor,f.unit_cone,Vector3(.36,.165,0),Vector3(.081,.16,.076),gold).rotation.z=-PI*.5
	f.ball(actor,Vector3(-.254,.064,0),Vector3(.33,.081,.106),coat).rotation.z=-.42
	if hen:
		for i in 3:f.ball(actor,Vector3(.127+.06*i,.31,0),Vector3(.082,.124-.016*i,.072),f.mat("cb4936"))
	actor.rotation.y=2.86

func mouse(pos,squirrel=false):
	actor=f.group(root,pos)
	var fur=f.mat("bb602e" if squirrel else "a29582")
	f.ball(actor,Vector3.ZERO,Vector3(.26,.142,.144),fur)
	f.ball(actor,Vector3(.114,.042,0),Vector3(.151,.128,.116),fur)
	for s in [-1,1]:
		f.ball(actor,Vector3(.086,.124,.044*s),Vector3(.071,.077,.034),fur)
		f.ball(actor,Vector3(.144,.075,.05*s),Vector3.ONE*.021,f.mat("172337"))
	if squirrel:
		actor.scale=Vector3.ONE*1.52
		f.ball(actor,Vector3(-.15,.135,0),Vector3(.15,.38,.13),fur).rotation.z=.34
	else:f.stem(actor,Vector3.LEFT*.119,Vector3(-.32,.015,.084),.009,fur)

func butterfly():
	actor=f.group(root,Vector3(.39,.97,0))
	for s in [-1,1]:
		var joint=f.group(actor)
		wings.append(joint)
		for j in 2:
			var p=Vector3(.116*s,0,.1*j)
			f.ball(joint,p,Vector3(.243,.024,.165),f.mat("623629"))
			f.ball(joint,p+Vector3.UP*.012,Vector3(.192,.018,.126),f.mat("f49136",.24))
			f.ball(joint,p*1.41+Vector3.UP*.022,Vector3.ONE*.033,f.mat("fff1cd"))

func sing(sequence,concert):
	notes=sequence.duplicate()
	beat=0
	next=.12 if concert else .36
	for v in voices:v.stop()
	while voices.size()<notes.size():
		var v=AudioStreamPlayer3D.new()
		add_child(v)
		v.position=Vector3.UP*1.5
		v.max_distance=42.
		v.unit_size=13.
		voices.append(v)
	set_process(true)

func _process(dt):
	if field.app.ui.section!="play" or field.app.loading:return
	var moving=not field.app.veil.reduced()
	if beat<notes.size():
		next-=dt
		if next<=0.:
			if not field.quiet() and field.app.options.effects>0.:
				Score.tune(voices[beat],notes[beat],.46*field.app.options.effects)
			beat+=1
			next=.73 if beat==4 else .49
	if not moving or field.at().distance_squared_to(g.a.PLACES[g.id][3])>625.:return
	time+=dt
	if actor:
		match motif:
			"pipes":actor.rotation.z=.21*sin(time*2.1)
			"wheel":
				actor.position=origin+Vector3(.43*sin(time),.135*cos(time*2.),.35*cos(time))
				for i in 2:wings[i].rotation.z=(2*i-1)*(.51+.57*sin(time*17.))
			"table":actor.position.x=origin.x+.17*sin(time*2.)
			_:actor.rotation.z=.32*pow(maxf(0.,sin(time*2.3)),5.)
	for j in lights.size():
		var lamp=lights[j]
		if not lamp.visible:continue
		lamp.position.y=1.89+.083*sin(time*2.+j*.86)
		var pulse=maxf(0.,next) if j==beat-1 else 0.
		lamp.scale=Vector3.ONE*(.079+.202*pulse)
	if beat==notes.size():next=maxf(0.,next-dt)
