extends Node3D
# Local origin is the centre of the avatar. The feet rest 89 cm below it.
var f=preload("res://echo/forge.gd").new()
var legs=[]
var wings=[]
var plumage={}
func feather_paint(col):
	if not plumage.has(col):
		var m=ShaderMaterial.new()
		m.shader=preload("res://pilgrimage/plumage.gdshader")
		m.set_shader_parameter("pigment",Color(col))
		m.set_shader_parameter("iridescent",col in ["193342","155862","133742","317782"])
		plumage[col]=m
	return plumage[col]

var breast
var head
var halo
var tail
var clock=0.
var phase=0.
var air=false
var holy=false
var peck=0.
var spread=0.
var rest=0.
var eyes=[]
var jaw
var crow=0.
var scratch=0.
var listen=0.
var landing=0.
var wind=0.
var glide=false

func oval(parent,p,size,col,tilt=0.):
	var plumage_part=not holy and col in ["bc5025","fd9f37","802922","193342","155862","133742","317782"]
	var n=f.ball(parent,p,size,feather_paint(col) if plumage_part else f.mat(col))
	n.rotation.x=tilt
	return n

func _ready():
	var orange="fff1d2" if holy else "bc5025"
	var amber="fff9eb" if holy else "fd9f37"
	var bronze="e8b25e" if holy else "802922"
	var comb="edb137" if holy else "c72129"
	var feather=["e7c688","fff6d8","ffe7c0","fefbf3"] if holy else ["193342","155862","133742","317782"]
	var feet=f.group(self,Vector3.DOWN*.89)
	for side in [-1,1]:
		var leg=f.group(feet,Vector3(side*.095,.29,0))
		legs.append(leg)
		f.stem(leg,Vector3.ZERO,Vector3(0,-.256,0),.026,f.mat("ee9f39"))
		for dx in [-1,0,1]:
			f.stem(leg,Vector3(0,-.256,0),Vector3(.059*dx,-.27,-.124+.023*abs(dx)),.017,f.mat("ffbc50"))
	breast=f.group(feet,Vector3(0,.468,0))
	oval(breast,Vector3.ZERO,Vector3(.52,.56,.744),orange,.25)
	tail=f.group(breast,Vector3(0,.124,.23))
	for i in 8:
		var root=f.group(tail)
		root.rotation.z=(i-3.5)*.084
		var prev=Vector3.ZERO
		for j in 6:
			var u=(j+1.)/6.
			var tip=Vector3(0,(.59-i*.047)*sin(u*2.35)+.12*u,(.56-i*.025)*pow(u,1.55))
			var strand=oval(root,(prev+tip)*.5,Vector3(.086,.042+.076*sin(u*PI),prev.distance_to(tip)+.089),feather[i%4])
			strand.rotation.x=-atan2(tip.y-prev.y,tip.z-prev.z)
			prev=tip
	for side in [-1,1]:
		var wing=f.group(breast,Vector3(.19*side,.128,-.072))
		wings.append(wing)
		oval(wing,Vector3(.028*side,-.11,.12),Vector3(.166,.35,.55),bronze,.33)
		for j in 4:
			oval(wing,Vector3(.086*side,-.174+j*.043,.16+j*.05),Vector3(.06,.099,.411),orange if j<2 else amber,.33)
	oval(breast,Vector3(0,.199,-.214),Vector3(.39,.55,.418),amber,-.27)
	if not holy:
		oval(breast,Vector3(0,.226,-.229),Vector3(.455,.126,.461),"216254",.19)
		oval(breast,Vector3(.159,.196,-.382),Vector3(.111,.129,.114),"53965f")
		for side in [-1,1]:
			var pack=f.box(breast,Vector3(side*.315,-.087,.176),Vector3(.084,.212,.233),f.mat("713e27"))
			f.box(pack,Vector3(side*.47,.19,0),Vector3(.22,.37,1.03),f.mat("98623b"))
			f.box(pack,Vector3(side*.61,.03,0),Vector3(.28,.28,.21),f.mat("f3bb64",.25))
	head=f.group(breast,Vector3(0,.421,-.293))
	oval(head,Vector3.ZERO,Vector3(.33,.344,.365),orange)
	oval(head,Vector3(0,-.119,-.148),Vector3(.113,.184,.094),comb,-.37)
	var beak=f.show_mesh(head,f.unit_cone,Vector3(0,-.031,-.206),Vector3(.151,.181,.14),f.mat("ffb446"))
	beak.rotation.x=-PI/2
	jaw=oval(head,Vector3(0,-.061,-.19),Vector3(.126,.046,.183),"d88326")
	for side in [-1,1]:
		eyes.append(oval(head,Vector3(side*.127,.029,-.094),Vector3(.068,.063,.071),"28151d"))
		eyes.append(f.ball(head,Vector3(side*.146,.04,-.118),Vector3.ONE*.021,f.mat("fff1aa",1.3)))
	for j in 4:
		oval(head,Vector3(0,.164,-.109+.081*j),Vector3(.081,.18+.097*sin(j*.91),.113),comb,.31+j*.11)
	if holy:
		halo=f.group(head,Vector3(0,.066,.247))
		for r in [.334,.369]:f.ring(halo,Vector3.ZERO,r,.006,f.mat("f9ce63",2.)).rotation.x=PI*.5
		for j in 16:
			var a=TAU*j/16
			f.box(halo,Vector3(.406*cos(a),.406*sin(a),0),Vector3(.084 if j%4 else .18,.012,.012),f.mat("ffe7a2",1.7)).rotation.z=a

func animate(dir:Vector3,speed:float,dt:float):
	var walking=dir.length_squared()>.01
	if walking:
		rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),minf(1,dt*11))
		phase+=dt*clampf(speed*4.05,0.,28.)
	clock+=dt
	peck=maxf(0,peck-dt)
	var bend=sin(peck*PI/.6) if peck>0 else 0.
	var pace=smoothstep(.02,1.15,speed) if walking and not air else 0.
	var swing=sin(phase)*pace
	var preen=pow(maxf(0.,sin(clock*.66)),14.) if not walking and not air and rest+listen+crow+scratch+bend<.01 else 0.
	var call=sin(PI*clampf(crow/1.82,0.,1.))
	var rake=sin(PI*clampf(scratch/.96,0.,1.))
	var flutter=.5+.5*sin(clock*19.)
	var blink=clampf(absf(fmod(clock,4.27)-.16)*14.,.07,1.)
	for eye in eyes:eye.scale.y=blink
	jaw.rotation.x=-.48*call*(.66+.34*flutter)-.23*bend
	jaw.position.y=-.061-.035*call
	for i in 2:
		var side=1-2*i
		var stride=side*swing*.68+rest*.99
		if air:stride=.97
		elif scratch>0. and i==1:stride+=rake*sin(scratch*TAU*3.125)*1.13
		legs[i].rotation.x=lerpf(legs[i].rotation.x,stride,1.-exp(-dt*29.))
		var lift=maxf(0.,cos(phase)*side)*pace*.066
		legs[i].position.y=.29+lift-.247*(1.-cos(legs[i].rotation.x))*(1.-rest)
		var flap=(1.34+.42*flutter) if air and not glide else (1.52+.08*flutter if glide else .06+absf(swing)*.11+spread+call*1.35)
		wings[i].rotation.z=lerpf(wings[i].rotation.z,-side*flap,1.-exp(-dt*13.))
		wings[i].rotation.x=flap*.31+(.22*preen if i==1 else 0.)
	breast.position.y=.468+.010*sin(clock*3.1)+.042*absf(swing)-.187*rest-.07*landing+.051*call
	breast.rotation.x=-bend*1.04+call*.31-.34*rake-.12*float(air)
	head.position.z=-.293-.06*sin(2.*phase-.65)*pace-.054*rake+.094*preen
	head.rotation.x=.066*sin(clock*2.2)+swing*.14-bend*.38+call*.32-.22*rake-.63*preen
	head.rotation.z=.48*listen
	head.rotation.y=1.28*preen+.27*listen+.11*sin(clock*.96)*(1.-absf(swing))
	tail.rotation.z=.047*sin(clock*2.)+.057*wind*sin(clock*4.7)
	tail.rotation.x=.11*absf(swing)+.17*call+.15*rake
	landing=move_toward(landing,0.,dt*5.5)
