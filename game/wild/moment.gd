extends Node3D
# One small, short-range apparition per glade. No collision or sound buses.
const COLORS={"leaf":"c3db78","bell":"f3b35c","ember":"ff913d","egg":"ffe7bf","rain":"86effa","mirror":"c2b9ff"}
var clock:=0.
var kind:String
var body:Node3D
var fixed:bool

func build(glade,model):
	kind=model
	fixed=glade.a.app.veil.reduced()
	var f=glade.f
	var tint=f.mat(COLORS[kind],.78)
	position=glade.floor_at(Vector3(-1.32,0,1.08))
	body=f.group(self)
	match kind:
		"leaf":
			for s in [-1,1]:
				f.ball(body,Vector3(.081*s,0,0),Vector3(.23,.05,.38),tint).rotation.y=-.43*s
			f.stem(body,Vector3.FORWARD*.16,Vector3.BACK*.32,.011,f.mat("905122"))
		"bell":
			f.show_mesh(body,f.unit_cone,Vector3.ZERO,Vector3(.45,.37,.45),tint)
			f.ring(body,Vector3.DOWN*.17,.21,.019,tint)
			f.ball(body,Vector3.DOWN*.215,Vector3.ONE*.10,tint)
			f.ring(body,Vector3.UP*.176,.05,.016,tint).rotation.x=PI*.5
		"egg":
			f.ball(body,Vector3.ZERO,Vector3(.34,.48,.34),tint)
			f.ring(body,Vector3.DOWN*.035,.17,.011,f.mat("d89255"))
		"mirror":
			for i in 2:
				f.ring(body,Vector3.ZERO,.32-.064*i,.018,tint).rotation.x=1.36+i*.51
			f.ball(body,Vector3.ZERO,Vector3(.19,.28,.19),tint)
		_:
			for j in 3:
				f.ball(body,Vector3.ZERO,Vector3(.067,.119,.067),tint)
	clock=glade.id*.83
	_process(0.)
	set_process(not fixed)

func _process(dt):
	clock+=dt
	var t=clock
	body.position.y=.66+.096*sin(2.*t)
	match kind:
		"bell":body.rotation.z=.51*sin(t*3.)
		"egg":
			body.position.y=.248
			body.rotation.z=.3*sin(t*6.)*pow(maxf(0.,cos(t)),4.)
		"leaf":
			body.position.x=.33*sin(t)
			body.rotation=Vector3(t*.6,t,.34)
		"mirror":body.rotation.y=t*.66
		_:
			for j in 3:
				var a=t+j*TAU/3.
				body.get_child(j).position=Vector3(.18*cos(a),fposmod(t*.4+j*.34,1.)-.35,.18*sin(a))
